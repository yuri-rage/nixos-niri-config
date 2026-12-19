# media-apps Nix flake
#
#  video playback and streaming download utilities
#
# provides:
#   - system: mpv, qbittorrent, yt-dlp
#   - user:   mpv.conf, mpv as the default application for video files
#
# required artifacts:
#   - mpv.conf

{ self, ... }:
{
  flake.nixosModules.media-apps =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        mpv
        qbittorrent
        yt-dlp
      ];
    };

  flake.homeModules.media-apps =
    { link, lib, ... }:
    {
      imports = [ self.homeModules.common ];
      xdg.configFile."mpv/mpv.conf".source = link "modules/features/media/media-apps/mpv.conf";

      # without an explicit default, video files fall through to kdenlive (first in mimeinfo.cache)
      xdg.mimeApps = {
        enable = true;
        defaultApplications = lib.genAttrs [
          "video/mp4"
          "video/x-m4v"
          "video/mp4v-es"
          "video/x-matroska"
          "video/webm"
          "video/quicktime"
          "video/x-msvideo"
          "video/avi"
          "video/x-avi"
          "video/x-flv"
          "video/mpeg"
          "video/mp2t"
          "video/ogg"
          "video/x-ogm+ogg"
          "video/x-theora+ogg"
          "video/x-ms-wmv"
          "video/x-ms-asf"
          "video/3gpp"
          "video/3gpp2"
          "video/dv"
        ] (_: [ "mpv.desktop" ]);
      };
    };
}
