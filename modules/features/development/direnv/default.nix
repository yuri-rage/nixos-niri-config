# direnv Nix flake
#
#  per-directory environment integration with nix-direnv caching
#
# provides:
#   - user:   programs.direnv + nix-direnv integration + direnv.toml symlink
#
# required artifacts:
#   - direnv.toml

{ self, ... }:
{
  flake.homeModules.direnv =
    { link, ... }:
    {
      imports = [ self.homeModules.common ];

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      xdg.configFile."direnv/direnv.toml".source = link "modules/features/development/direnv/direnv.toml";
    };
}
