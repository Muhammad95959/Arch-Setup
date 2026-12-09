# Manual checklist — fresh Arch install

Companion to `post-install.sh` (see `README.md` for the module list).
Principle: **no secrets in git**. Everything secret below is restored by hand
and never committed to `Arch-Setup/` or `DotFiles/`.

## 0. Pre-requirements (live USB)

- Boot Arch ISO, connect network, partition + format:
  - ESP (vfat, `/boot`), swap, btrfs `ROOT`, ext4 `HOME`.
- Create btrfs subvolumes `@`, `@log`, `@pkg`, `@/.snapshots`.
- See `templates/fstab.example` — fill in real UUIDs from `blkid`, then
  `cp templates/fstab.example /etc/fstab` (adjust mountpoints).
- `pacstrap` base system, `genfstab -U /mnt >> /mnt/etc/fstab`
  (verify against the example: `nofail` on `/mnt/Disk_*` so boot never hangs).
- `arch-chroot`, create user `muhammad` **and add it to `wheel`** (sudo needs it),
  then continue below.

## 1. Bootloader (manual, once per disk)

- `bootctl install` (the script only runs `bootctl update --graceful`).
- `35-root-files.sh` renders `root=UUID=…` into **both**
  `/boot/loader/entries/arch.conf` (booster) and `arch-fallback.conf`
  (mkinitcpio), so a broken booster image still leaves a bootable entry.
- Verify: `cat /boot/loader/entries/arch*.conf`.
- `snapper-systemd-boot.sh` auto-detects the UUID at runtime (the hardcoded
  value inside is a fallback/reference only).

## 2. Run the script

```sh
git clone https://github.com/Muhammad95959/Arch-Backup.git ~/Arch-Setup
cd ~/Arch-Setup
./post-install.sh --dry-run   # plan first
./post-install.sh             # then for real
```

- Steps are individually re-runnable: `./post-install.sh --only 85` etc.
- `85-dotfiles.sh` clones `DotFiles` over HTTPS and `stow`s it to `$HOME`.
  Afterwards you may `git remote set-url origin git@github.com:Muhammad95959/DotFiles.git`
  once SSH keys exist (see §3).
- `90-root-symlinks.sh` requires §85 (links point at `$HOME/.config/*`).
- `92-kanata.sh` runs last because it needs root's kanata config link.
- Re-login/reboot for `libvirt`, `flutter`, `sambauser` groups.

## 3. Secrets — restore by hand, never commit

- **SSH**: copy `~/.ssh/{id_ed25519,id_ed25519.pub,known_hosts}` from backup,
  `chmod 700 ~/.ssh; chmod 600 ~/.ssh/id_ed25519`.
- **GPG**: `~/.gnupg/` from backup; verify with `gpg --list-secret-keys`.
- **Passwords**: `~/.password-store/` from backup (`pass`).
- **Samba**: `sudo smbpasswd -a muhammad` (interactive; the script detects an
  existing entry via `pdbedit -L` and skips). The share is `@sambauser`-only and
  **not started at boot**: `sudo systemctl start smb nmb`.
- **Wifi**: `sudo cp <backup>/*.nmconnection /etc/NetworkManager/system-connections/`,
  `sudo chmod 600` them. Live names: `Black Pearl`, `Mi 9T`, `Saif al-Islam`.
- **Browsers**: sign in to Brave/Firefox sync (profiles under
  `~/.config/BraveSoftware`, `~/.mozilla` are not in `DotFiles`).
- **Hosts/disks**: `/mnt/Disk_C`, `/mnt/Disk_D` need their real UUIDs
  in `/etc/fstab` (see `fstab.example` placeholders).

## 4. Heavy data — re-download / re-import, not backed up

- **Waydroid**: `70-waydroid.sh` stages local images from
  `/mnt/Disk_D/Muhammad/Waydroid-Images` when present, otherwise `waydroid init
  -s GAPPS` downloads ~1–2 GB. `/var/lib/waydroid` is not backed up.
- **VMs/containers**: re-import `/var/lib/libvirt/images`, re-pull
  `docker`/`distrobox` images, re-init `postgres`/`mongo`/`valkey` data
  (`postgresql` needs `initdb` before its first start).
- **Printers**: re-add CUPS printers (`cups.socket`/`cups.path` are
  socket-activated; `start-services.service` starts `cups.service`).
  `cups-browsed` is installed but **never started** — set printers up directly.
- **Phone/tools**: re-auth `flutter`/`dart`/`gh`, JetBrains Toolbox login,
  `plocate-updatedb`, `reflector` mirrorlist refresh.
- **User data**: `~/Backgrounds`, `~/Projects`, `~/Scripts`, `~/Downloads`,
  `~/Android/Sdk`, `~/.var` (flatpak data) from external backup.

## 5. Verify

```sh
./post-install.sh --only 99        # packages, units, snapshots, boot entries
```

Manual equivalents:

```sh
# every listed package is installed (empty output = OK)
comm -23 <(sort native-packages.txt aur-packages.txt | sort -u) <(pacman -Qqe | sort)

# staged root/ files match the repo (arch*.conf differ by the rendered UUID)
sudo rsync -nci --out-format='%n' "$PWD/root/" / | grep -v '/$'

# enabled units
systemctl is-enabled greetd kanata.service systemd-timesyncd \
  switch-to-tty1-shutdown.service start-services.service \
  snapper-cleanup.timer snapper-systemd-boot.path paccache.timer

gsettings get org.gnome.desktop.interface gtk-theme   # Tokyonight-Dark
```

Reboot, then confirm `snapper-systemd-boot.sh` generated
`/boot/loader/entries/snapper-*.conf` and that the menu shows them.

## 6. Snapshot hygiene (do this after the first reboot)

Snapshots taken **without** a cleanup algorithm are never pruned by
`NUMBER_LIMIT=10` — they accumulate forever (this machine had 64 of them and
`/` at 85%). Check:

```sh
sudo snapper -c root list | awk -F'│' '{gsub(/ /,"",$6); if ($6=="" && $1+0>0) print $1}'
```

Fix future snapshots at the source (whatever created them should pass
`--cleanup-algorithm number`), then adopt the backlog:

```sh
for id in $(sudo snapper -c root list | awk -F'│' '{gsub(/ /,"",$6); if ($6=="" && $1+0>0) print $1+0}'); do
  sudo snapper -c root modify -c number "$id"
done
sudo systemctl start snapper-cleanup.service
```

`snap-pac` now creates pre/post snapshots around every `pacman` transaction.
Bootable snapshot entries come from `snapper-systemd-boot.path`; the menu is
visible for 3 s (`loader.conf timeout 3`).

## 7. Service policy

- Disabled at boot on purpose: `NetworkManager`, `bluetooth`, `avahi-daemon`,
  `upower`, `vnstat`, `sshd`, `cups`, `libvirtd`, `waydroid-container`.
- `start-services.service` starts the non-essential ones **after** the graphical
  target (i.e. after login). No login ⇒ no network.
- Samba (`smb`/`nmb`) is never started automatically.
- `cups-browsed` is not started (CUPS browsing RCE, CVE-2024-47176).
