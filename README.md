# Arch-Setup

Personal Arch Linux machine, reproducible from a blog-free set of small scripts.
Everything here is a **snapshot of one machine** (user `muhammad`, host `zarch`),
not a generic installer — see [Portability](#portability) before reusing it.

```
.
├── post-install.sh        # dispatcher: runs scripts/NN-*.sh in order
├── lib/common.sh          # logging + helpers shared by every module
├── scripts/               # one file per step, all idempotent
├── native-packages.txt    # official-repo packages (base, drivers, apps)
├── aur-packages.txt       # AUR packages
├── npm-packages.txt       # global npm packages
├── root/                  # overlay copied onto / (configs, units, boot entries)
├── templates/             # reference files, never auto-installed (fstab)
└── MANUAL-CHECKLIST.md    # the steps that stay manual (secrets, disks, bootloader)
```

## Usage

```sh
git clone https://github.com/Muhammad95959/Arch-Backup.git ~/Arch-Setup
cd ~/Arch-Setup
./post-install.sh              # everything, in order
./post-install.sh --list       # what exists
./post-install.sh --dry-run    # show the plan without running it
./post-install.sh --from 65    # resume from a given step
./post-install.sh --only 85,92 # run specific steps only
```

Do **not** run it with `sudo`; modules call `sudo` themselves and use the
invoking user's `$HOME`.

## Modules

| # | Module | What it does |
|---|--------|--------------|
| 05 | `preflight` | Sanity checks (not root, sudo, btrfs, `/boot/loader`, fstab) |
| 10 | `pacman` | `Color`, `ParallelDownloads = 10` |
| 15 | `update` | `pacman -Syu` |
| 20 | `paru` | Build the AUR helper from source if missing |
| 25 | `native-packages` | Install `native-packages.txt` |
| 30 | `aur-packages` | Install `aur-packages.txt` |
| 35 | `root-files` | Copy `root/` to `/`, render root UUIDs, build booster, `bootctl update` |
| 40 | `shell` | `chsh` to zsh, verify `sh → dash` (owned by `dashbinsh`) |
| 45 | `system-tweaks` | Stop timeout, UPower critical action, locale |
| 50 | `snapper` | Cleanup timer, `snapper-systemd-boot` path unit |
| 55 | `virtualization` | `libvirt`/`flutter` groups |
| 60 | `samba` | `sambauser` group + smb password (service stays manual) |
| 65 | `services` | Disable boot-time services, enable the delayed starter + `paccache.timer` |
| 70 | `waydroid` | Stage local images, `waydroid init`, load binder |
| 75 | `npm` | Global npm packages under `~/.local/share/npm` |
| 80 | `flatpak` | Add flathub, install apps |
| 85 | `dotfiles` | Clone + `stow` DotFiles into `$HOME` |
| 90 | `root-symlinks` | Point root's config at `$HOME` (see trade-offs) |
| 92 | `kanata` | Start `kanata.service` **after** its config link exists |
| 95 | `desktop` | GTK dark theme + Flatpak theme access **after** DotFiles |
| 99 | `verify` | Report: packages, failed units, enabled units, snapshots, boot entries |

## Design rules

- One step per file, numbered so `ls scripts/` is the execution order.
- Re-running is safe: every step checks before it acts.
- Package lists are read from the repo, never from `$PWD`.
- No secrets, no binaries built elsewhere that pacman could provide.

## Known trade-offs

- **Root config is symlinked to the user's** (`90-root-symlinks.sh`). Anything in
  `~/.config/{zsh,nvim,yazi}` becomes root-executable (`sudo zsh`, `sudo nvim`).
  Kept on purpose; drop the module's `zsh`/`nvim` links if you don't want that.
- **Samba is manual**: `smb`/`nmb` are not started at boot and the share is
  `@sambauser`-only — `sudo systemctl start smb nmb` when needed.
- **`cups-browsed` is installed but never started** (CVE-2024-47176); use direct
  printer setup instead.
- **Boot menu is visible for 3 s** and `editor 0`: the snapper entries must be
  reachable, and the kernel cmdline must not be editable without a password.
- **Four binaries are committed** (`bilal`, `confet`, `auto-ytdlp`,
  `hyprland-minimizer`). They have no source here and no checksums; prefer the
  AUR packages (`bilal`, `hyprminimizer-git`) when they match.

## Portability

`muhammad`, `/home/muhammad`, `zarch` and `/mnt/Disk_D/...` appear in
`root/etc/*` and `root/usr/local/bin/*`. If you reuse this repo, change them all
(`grep -rn muhammad`) — the scripts themselves use `$TARGET_USER`/`$TARGET_HOME`.

## After the script

Group changes need a re-login. Secrets, disks, printer setup and the snapshot
backlog are in `MANUAL-CHECKLIST.md`.
