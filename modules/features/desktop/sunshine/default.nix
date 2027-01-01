# sunshine Nix flake
#
#  low-latency game streaming server and KMS display capture
#
# provides:
#   - system: sunshine service (KMS capture + firewall) + uinput virtual input subsystem + CUDA binary cache
#
# required artifacts:
#   - (none)

{ ... }:
{
  flake.nixosModules.sunshine =
    { pkgs, lib, ... }:
    {
      # virtual input device subsystem for Sunshine mouse, keyboard & gamepad emulation
      hardware.uinput.enable = true;

      # Grant cap_sys_admin (KMS capture) and cap_sys_nice (real-time EGL scheduling priority)
      security.wrappers.sunshine.capabilities = lib.mkForce "cap_sys_admin,cap_sys_nice+p";

      # cache.nixos.org doesn't carry the CUDA build of Sunshine; fetch it here instead of compiling
      nix.settings = {
        extra-substituters = [ "https://cache.nixos-cuda.org" ];
        extra-trusted-public-keys = [
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        ];
      };

      services.sunshine = {
        enable = true;
        autoStart = true;
        package = pkgs.sunshine.override { cudaSupport = true; };
        # capSysAdmin is required for direct KMS/DRM framebuffer capture on Wayland without running as root
        capSysAdmin = true;
        openFirewall = true;
      };

      # High-performance UDP socket buffers for high-bitrate streaming
      boot.kernel.sysctl = {
        "net.core.rmem_max" = 16777216; # 16 MB
        "net.core.wmem_max" = 16777216; # 16 MB
      };
    };
}
