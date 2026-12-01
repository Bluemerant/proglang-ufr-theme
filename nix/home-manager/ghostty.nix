{ config, lib, ... }:
let
  cfg = config.proglang-ufr-theme.ghostty;
  themes = (import ../theme-paths.nix).ghostty;
in
{
  options.proglang-ufr-theme.ghostty = {
    enable = lib.mkEnableOption "the ProgLang UFR themes for Ghostty";
    variant = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrNames themes));
      default = "unidark";
      description = "Theme to select in Home Manager's Ghostty settings. Use null to leave selection to your own config.";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile = lib.mapAttrs' (
      variant: source: lib.nameValuePair "ghostty/themes/${variant}" { inherit source; }
    ) themes;
    programs.ghostty.settings.theme = lib.mkIf (cfg.variant != null) (lib.mkDefault cfg.variant);
  };
}
