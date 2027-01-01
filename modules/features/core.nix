# core Nix flake
#
#  foundational system services, bootloader defaults, localization, and nix settings
#
# provides:
#   - system: systemd-boot, zramSwap, nix flakes, nh (rebuilds + gc), journald size cap, printing (+ Brother IPP queue), avahi mDNS, and core packages
#
# required artifacts:
#   - (none)

{ ... }:
{
  flake.nixosModules.core =
    { ... }:
    {
      # Bootloader
      boot.loader.systemd-boot = {
        enable = true;
        configurationLimit = 15;
      };
      boot.loader.efi.canTouchEfiVariables = true;
      boot.loader.timeout = 10;

      # Localization & Timezone
      time.timeZone = "America/Chicago";
      i18n.defaultLocale = "en_US.UTF-8";

      # Memory & Zram
      zramSwap.enable = true;
      zramSwap.memoryPercent = 50;

      # Nix Package Manager & Store Optimization
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      nix.settings.auto-optimise-store = false;
      nix.optimise.automatic = true;
      # nh: rebuild/diff/clean helper (used by the justfile). Its clean timer
      # replaces nix.gc and also covers per-user (Home Manager) profiles.
      # --no-gcroots keeps direnv project environments and other gcroots.
      programs.nh = {
        enable = true;
        flake = "/home/yuri/nixcfg";
        clean = {
          enable = true;
          dates = "weekly";
          extraArgs = "--keep-since 10d --keep 3 --no-gcroots";
        };
      };
      nixpkgs.config.allowUnfree = true;

      # Skip installing /share/doc outputs (man pages stay enabled; avoids upstream Sphinx doc build failures like python3-doc)
      documentation.doc.enable = false;

      # Dynamic Linker stub for precompiled Linux binaries (Zed language servers, Mason, etc.)
      programs.nix-ld.enable = true;

      # Essential System Services
      # Cap the persistent journal (default is 10% of the filesystem)
      services.journald.settings.Journal.SystemMaxUse = "1G";
      services.printing = {
        enable = true;
        browsedConf = ''
          BrowseRemoteProtocols dnssd cups
          BrowseProtocols dnssd cups
          CreateIPPPrinterQueues All
        '';
      };
      # Brother laser on the IoT VLAN (fixed DHCP reservation in UniFi). Direct
      # driverless IPP queue: mDNS discovery across VLANs is unreliable, so don't
      # depend on the auto-created cups-browsed queue.
      hardware.printers = {
        ensurePrinters = [
          {
            name = "Brother_HL_L3280CDW";
            description = "Brother HL-L3280CDW (10.69.20.188)";
            location = "IoT network";
            deviceUri = "ipp://10.69.20.188/ipp/print";
            model = "everywhere";
          }
        ];
        ensureDefaultPrinter = "Brother_HL_L3280CDW";
      };
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };
      services.openssh = {
        enable = true;
        settings = {
          PermitRootLogin = "no";
          # keys only: wheel has passwordless sudo, so a guessed password would mean root
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
        };
      };

      # Networking
      networking.networkmanager.enable = true;

      # System-wide Editor & Environment
      environment.variables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };

      programs.git.enable = true;
    };
}
