# NixOS / Niri Configuration

![screenshot](screenshot.webp)

- Modular, reproducible NixOS Flake & Home Manager configuration (flat dendritic layout via `flake-parts` + `import-tree`)
- Declarative secret encryption and runtime provisioning via [sops-nix](https://github.com/Mic92/sops-nix) and [age](https://github.com/FiloSottile/age)
- GPU-accelerated Wayland desktop with [Niri](https://github.com/YaLTeR/niri) and [Noctalia Shell](https://github.com/noctalia-dev/noctalia)
- Headless streaming via Sunshine/Moonlight with custom EDID injection & RealtimeKit PipeWire priority
- Unified task management via [Just](https://github.com/casey/just) (`j` runner)

---

## Core Components

| Component | Software | Description |
| :--- | :--- | :--- |
| **OS** | [NixOS](https://nixos.org/) (Unstable Flake) | Declarative, reproducible system configuration with `nix-ld` FHS binary compatibility |
| **Compositor** | [Niri](https://github.com/YaLTeR/niri) | Scrollable-tiling Wayland compositor with custom active gradients & floating rules |
| **Shell & Bar** | [Noctalia](https://github.com/noctalia-dev/noctalia) | Status bar, audio visualizer, media widget, control center, weather, and launcher |
| **Terminal** | [WezTerm](https://wezfurlong.org/wezterm/) | Fast GPU terminal with tabs, dark theme, tiling (`Mod+T`), tabless scratchpad (`Mod+S`), and clickable `path:line:col` links that open in Zed |
| **Editor** | [Neovim](https://neovim.io/) / [Zed](https://zed.dev/) | Lua-based Lazy.nvim setup + Zed editor with `basedpyright`, `ruff`, `nil`, `lua-ls`, `tinymist`, and `nixd` |
| **Browser** | [Zen Browser](https://zen-browser.app/) | Privacy-focused Gecko browser |
| **File Manager** | [Nautilus](https://apps.gnome.org/Nautilus/) (GNOME Files) | GTK4/Adwaita file manager with Sushi QuickLook & "Open in WezTerm" integration |
| **Media Player** | [`spotify_player`](https://github.com/aome510/spotify-player) | Headless background daemon (`systemd.user.services.spotify-player`) with MPRIS & launcher bridge |
| **Secrets** | [sops-nix](https://github.com/Mic92/sops-nix) | Declarative secret decryption (`smb-credentials`, `ssh-hosts`) via Age keys |
| **Streaming** | [Sunshine](https://github.com/LizardByte/Sunshine) / Moonlight | Low-latency Wayland KMS capture with custom EDID injection & rtkit priority |
| **Remote Access** | [Tailscale](https://tailscale.com/) / [Proton VPN](https://protonvpn.com/) / [RustDesk](https://rustdesk.com/) | Tailscale mesh VPN daemon, Proton VPN desktop client, and RustDesk Flutter client |
| **Theming** | Catppuccin Mocha + Inter 9pt | Unified dark theme across GTK, WezTerm, Zed, Neovim, and Starship |

---

## Supported Hosts

| Host | Platform | Role | Documentation |
| :--- | :--- | :--- | :--- |
| **`rage-nix`** | KVM / Proxmox VE | Workstation Desktop | Primary GPU workstation with RTX 5080, Niri Wayland desktop, Noctalia shell, and Sunshine streaming. |
| **`voodoo-nix`** | WSL2 (Windows 11) | Headless Development | Integrated WSL2 environment with Windows interop, Docker, and Neovim. See [**`voodoo-nix/README.md`**](modules/hosts/voodoo-nix/README.md). |

---

## Repository Structure

```text
nixcfg/
├── flake.nix                         # Flake root with flake-parts & dendritic module imports
├── flake.lock                        # Pinned dependencies
├── .sops.yaml                        # SOPS encryption keys and recipient rules
├── justfile                          # Global system runner with dynamic host/user & auto-staging
├── secrets/
│   └── secrets.yaml                  # Encrypted sops secrets (smb-credentials, ssh-hosts)
├── modules/
│   ├── flake-options.nix             # Top-level flake-parts options & tree formatter
│   ├── lib.nix                       # Cross-host helpers (rage.repoPath & link out-of-store helper)
│   ├── features/
│   │   ├── core.nix                  # Systemd-boot, zram, nix-ld, nix settings, baseline services
│   │   ├── hardware.nix              # Base audio (PipeWire), Bluetooth, OpenGL graphics drivers
│   │   ├── secrets/                  # Sops-nix declarative secret decryption module
│   │   ├── desktop/                  # Workstation GUI modules
│   │   │   ├── appearance/           # GTK theme, cursor, font scaling, icon packages
│   │   │   ├── apps/                 # Graphical user packages (Zen Browser, SolidCraft, AppImage support, etc.)
│   │   │   ├── wezterm/              # WezTerm terminal config (package ships Nautilus "Open in WezTerm")
│   │   │   ├── nautilus/             # Nautilus file manager, sushi preview, dconf settings
│   │   │   ├── niri/                 # Niri compositor, greetd auto-login, config.kdl
│   │   │   ├── noctalia/             # Noctalia shell, settings.toml, plugins/spotify, wallpapers
│   │   │   ├── remote/               # Remote access (Tailscale mesh VPN, Proton VPN & RustDesk client)
│   │   │   └── sunshine/             # Sunshine game streaming server, KMS capture, uinput
│   │   ├── development/              # Developer toolchains & IDEs
│   │   │   ├── default.nix           # Dev aggregator + antigravity-cli, claude-code & python3
│   │   │   ├── ardupilot/            # ArduPilot completion hook, dev environment & MAVLink UDP 14550 firewall rule
│   │   │   ├── direnv/               # Direnv & nix-direnv caching
│   │   │   ├── docker/               # Container virtualization, weekly autoPrune, docker-compose
│   │   │   ├── git/                  # Git configuration, productivity aliases & GitHub CLI (gh)
│   │   │   ├── language-servers/     # LSP binaries (basedpyright, ruff, nil, nixd, etc.)
│   │   │   ├── nixcfg-tooling/       # Just runner integration, complete-j.sh, 'j' wrapper
│   │   │   ├── proxmox-remote/       # Remote Proxmox VE admin utilities (pve-update-lxcs)
│   │   │   ├── rust/                 # Rust toolchain (rustc, cargo, clippy, rustfmt, rust-analyzer)
│   │   │   ├── typst/                # Typst compiler, tinymist LSP, and typstyle formatter
│   │   │   └── zed/                  # Zed editor settings, filetype mappings, LSP configs
│   │   ├── media/                    # Media stack & storage
│   │   │   ├── makemkv/              # Optical disc ripping & video transcoding (ffmpeg, mkvtoolnix)
│   │   │   ├── media-apps/           # Media playback & download utilities (mpv, qbittorrent, yt-dlp)
│   │   │   ├── scripts/              # Custom import-movie and import-tv Python CLIs & packages
│   │   │   ├── spotify-player/       # Terminal Spotify client daemon & MPRIS bridge
│   │   │   └── storage/              # Configurable NFS/SMB automounts & XDG directory bindings
│   │   └── shell/                    # Interactive terminal environment
│   │       ├── bash/                 # Bash shell configuration & init-extra.sh hooks
│   │       ├── bat/                  # Syntax-highlighting cat clone (bat) & 'cat' alias
│   │       ├── btop/                 # System resource monitor with custom themes
│   │       ├── fastfetch/            # System fetch tool with Starman art & Pkgs snapshot age
│   │       ├── nvim/                 # Neovim configuration (Lazy, Basedpyright, Ruff, Snacks)
│   │       ├── qalc/                 # libqalculate CLI calculator & daily exchange rate timer
│   │       ├── ssh/                  # Declarative SSH client with sops host inventory
│   │       └── starship/             # Cross-shell prompt configuration
│   └── hosts/
│       ├── rage-nix/                 # Host composition for rage-nix
│       │   ├── default.nix           # Flake output instances (nixosConfigurations, homeConfigurations)
│       │   ├── configuration.nix     # User accounts, storage mounts, secrets, and module imports
│       │   └── hardware.nix          # Hardware drivers, kernel modules, QEMU agent, filesystems
│       └── voodoo-nix/               # Host composition for voodoo-nix (WSL2)
│           ├── default.nix           # Flake output instances (nixosConfigurations, homeConfigurations)
│           ├── configuration.nix     # WSL options, user setup, and module imports
│           └── README.md             # Detailed WSL2 host documentation
└── README.md                         # Architecture documentation
```

---

## System Management (`just` / `j`)

All system operations are unified under **`just`** with a global alias **`j`** and full Bash tab autocompletion:

| Command | Shorthand | Description |
| :--- | :--- | :--- |
| `just switch` | `j switch` | Build and activate both Home Manager and NixOS system configurations |
| `just switch-host` | `j switch-host` | Rebuild and activate NixOS system only (`nh os switch`) |
| `just switch-home` | `j switch-home` | Rebuild and activate Home Manager only (`nh home switch`) |
| `just diff` | `j diff` | Show package & closure differences against current system and home |
| `just fmt` | `j fmt` | Format all Nix files using official `nixfmt-tree` standard |
| `just history` | `j history` | List active and past NixOS system and Home Manager generations |
| `just build` | `j build` | Build both configurations without activating |
| `just check` | `j check` | Run `nix flake check` validation |
| `just update` | `j update` | Update all flake inputs (or specific input: `j update zen-browser`) |
| `just update-switch` | `j update-switch` | Update inputs and immediately switch system and home in one command |
| `just gc [scope]` | `j gc` / `j gc all` | Collect garbage (keeps 10d and at least 3 generations by default; pass `all` to purge all past generations) |
| `just optimise` | `j optimise` | Deduplicate Nix store hardlinks (`nix store optimise`) |
| `just search <pkg>` | `j search niri` | Search packages on search.nixos.org in browser |
| `just search-options <opt>` | `j search-options niri` | Search NixOS options on search.nixos.org in browser |
| `just secrets` | `j secrets` | Edit encrypted `secrets/secrets.yaml` via SOPS |
| `just ssh-copy-id <target>` | `j ssh-copy-id user@host` | Deploy Ed25519 public key to remote host |

---

## Secrets Management

Secrets (`smb-credentials`, `ssh-hosts`, `docker-config`) are encrypted at rest in [`secrets/secrets.yaml`](./secrets/secrets.yaml) using [sops-nix](https://github.com/Mic92/sops-nix) with recipient policies defined in [`.sops.yaml`](./.sops.yaml).

### Dual-Key Architecture

* **Host SSH Keys (`/etc/ssh/ssh_host_ed25519_key`)**: Used by `sops-nix` for unattended machine-level decryption at boot and during `nixos-rebuild switch`. Recipient keys in `.sops.yaml` are derived via `ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub`.
* **User Age Key (`~/.config/sops/age/keys.txt`)**: Identity key (`user_yuri`) used to decrypt, view, and edit secrets interactively via `j secrets` (`sops`).

> [!IMPORTANT]
> When provisioning or reinstalling any host, its matching private SSH key **must** be placed at `/etc/ssh/ssh_host_ed25519_key` (mode `0600`) **before** running the initial `sudo nixos-rebuild switch`. If missing, `sops-nix` activation will fail to decrypt secrets.

### Onboarding a New Host

To authorize a new host to decrypt repository secrets:
```bash
# 1. Derive the Age recipient from the new machine's SSH host key:
ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub

# 2. Add the host key and recipient alias to .sops.yaml

# 3. Re-encrypt secrets for all recipients (from a machine with the user Age key):
sops updatekeys secrets/secrets.yaml
```

---

## Hotkeys & Shortcuts

### Niri Window Manager
* `Mod + T`: Open standard tiling WezTerm terminal with tabs (`wezterm start`)
* `Mod + Shift + T`: Open standalone WezTerm terminal (`wezterm start --always-new-process`)
* `Mod + S`: Open centered 830×570 floating scratchpad terminal without tabs
* `Mod + B`: Open Zen Browser
* `Mod + E`: Open Nautilus file manager
* `Mod + F12`: Open floating `qalc` calculator (`libqalculate`)
* `Mod + M`: Open floating `spotify_player` TUI window without tabs
* `Mod + P`: **Toggle Spotify Play / Pause** (`spotify_player playback play-pause`)
* `Mod + D`: Open Noctalia application launcher
* `Mod + O`: Toggle workspace overview
* `Mod + Q`: Close focused window
* `Mod + H / J / K / L` or `Arrows`: Focus navigation across columns/windows
* `Mod + Ctrl + H / J / K / L`: Move column/window position
* `Mod + Scroll` / `Mod + Ctrl + Scroll`: Focus / move columns left & right
* `Mod + Shift + Scroll`: Switch workspace up / down
* `Mod + Numpad 1–9`: Set column width presets (1 = 1/6, 2 = 1/4, 3 = 1/3, 4 = 1/2, 5 = 2/3, 6 = 3/4, 7 = 5/6, 8 = 100%)

### Noctalia Launcher Providers
* **`/spot <query>`**: Real-time search across Spotify tracks, albums, and playlists. Press `Enter` to play immediately.
* **`/playlist`**: Browse your saved library and playlists with real-time fuzzy filtering (`/playlist rush`).
* **`/radio`**: Generate instant dynamic radio based on what is currently playing, or search any artist/song (`/radio queen`).

### Nautilus (File Manager)
* `Space`: **GNOME Sushi QuickLook** preview (images, videos, audio, code, PDFs)
* `Right-Click`: **Open in WezTerm** terminal action
* `Ctrl + L`: Open direct editable path entry bar

---

## Media Ingest Tools

* `import-movie <file>`: Interactive Jellyfin movie importer with live progress, metadata fetching, and automatic NFS organization. Refuses to replace existing files unless given `--overwrite`. `--force` skips prompts, but stops if no result matches the title and year.
* `import-tv [options] <files...>`: TV show and season batch organizer with TVDB metadata renaming. Same `--overwrite` and `--force` rules.
