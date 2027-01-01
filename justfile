nixcfg_dir := env('HOME') / 'nixcfg'
host := `hostname -s`
user := `whoami`
home_target := if host == "rage-nix" { user } else { user + "@" + host }

# Display available recipes
default:
    @just --list

# Ensure all files are formatted and tracked by git for Nix evaluation
[private]
stage:
    @nix fmt {{ nixcfg_dir }} >/dev/null 2>&1 || true
    @git -C {{ nixcfg_dir }} add -N . 2>/dev/null || true

# Format all Nix files in repository
fmt:
    nix fmt {{ nixcfg_dir }}

# Edit encrypted sops secrets file
secrets:
    @nix-shell -p sops --run "sops {{ nixcfg_dir }}/secrets/secrets.yaml"

# Rebuild & switch system and home (NixOS system first, then Home Manager)
switch host=host home_target=home_target: stage
    @echo "=== Activating NixOS System ({{ host }}) ==="
    nh os switch {{ nixcfg_dir }} -H {{ host }}
    @echo "=== Activating Home Manager ({{ home_target }}) ==="
    nh home switch {{ nixcfg_dir }} -c {{ home_target }}

# Rebuild & switch NixOS system
switch-host host=host: stage
    nh os switch {{ nixcfg_dir }} -H {{ host }}

# Rebuild & switch Home Manager
switch-home host=host home_target=home_target: stage
    nh home switch {{ nixcfg_dir }} -c {{ home_target }}

# Build system and home configurations without activating
build host=host home_target=home_target: stage
    @echo "Building Home Manager for {{ home_target }}..."
    home-manager build --no-out-link --flake {{ nixcfg_dir }}#{{ home_target }}
    @echo "Building NixOS System for {{ host }}..."
    nixos-rebuild build --no-link --flake {{ nixcfg_dir }}#{{ host }}
    @echo "Build successful!"

# Show package diff between current system/home and new build
diff host=host home_target=home_target: stage
    @echo "=== Home Manager Diff ({{ home_target }}) ==="
    nh home build {{ nixcfg_dir }} -c {{ home_target }}
    @echo ""
    @echo "=== NixOS System Diff ({{ host }}) ==="
    nh os build {{ nixcfg_dir }} -H {{ host }}

# Validate flake outputs and syntax
check: stage
    @cd {{ nixcfg_dir }} && \
      broken=$(grep -rhoP '\blink "\K[^"]+' modules | sort -u | while read -r p; do \
        test -e "$p" || echo "$p"; done); \
      if [ -n "$broken" ]; then echo "broken link targets:"; echo "$broken"; exit 1; fi
    @echo "link targets OK"
    nix flake check {{ nixcfg_dir }} --no-build

# Update flake inputs
update *args:
    nix flake update {{ args }} --flake {{ nixcfg_dir }}

# Update flake inputs and switch system + home
update-switch *args: (update args) switch

# List system & user generations
history:
    @echo "=== NixOS System Generations ==="
    @nixos-rebuild list-generations
    @echo ""
    @echo "=== Home Manager Generations ==="
    @home-manager generations

# Clean old generations of all profiles (keeps 10d + last 3, or pass e.g. '30d' / 'all')
# --no-gcroots leaves direnv project environments and other gcroots alone
gc scope="10d":
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ "{{ scope }}" == "all" ]]; then
        echo "Purging all previous generations..."
        nh clean all --no-gcroots
    else
        echo "Collecting garbage older than {{ scope }} (keeping at least 3)..."
        nh clean all --keep-since "{{ scope }}" --keep 3 --no-gcroots
    fi
    sudo /run/current-system/bin/switch-to-configuration boot

# Deduplicate store hard links
optimise:
    nix store optimise

# Search packages on search.nixos.org
search *query:
    xdg-open "https://search.nixos.org/packages?channel=unstable&query={{ query }}"

# Search NixOS options on search.nixos.org
search-options *query:
    xdg-open "https://search.nixos.org/options?channel=unstable&query={{ query }}"

# Deploy SSH public key to remote host
ssh-copy-id target *args:
    ssh-copy-id -i ~/.ssh/id_ed25519.pub {{ args }} {{ target }}
