{ config, lib, ... }:
let
  cfg = config.proglang-ufr-theme.kitty;
  themes = (import ../theme-paths.nix).kitty;
in
{
  options.proglang-ufr-theme.kitty = {
    enable = lib.mkEnableOption "the ProgLang UFR themes for Kitty";
    variant = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrNames themes));
      default = "unidark";
      description = "Theme to include in Home Manager's Kitty config. Use null to manage the include yourself.";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile = lib.mapAttrs' (
      variant: source: lib.nameValuePair "kitty/proglang/${variant}.conf" { inherit source; }
    ) themes;
    programs.kitty.extraConfig = lib.mkIf (cfg.variant != null) (
      lib.mkBefore "include proglang/${cfg.variant}.conf"
    );
  };
}
