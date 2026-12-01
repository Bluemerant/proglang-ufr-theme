{ config, lib, ... }:
let
  cfg = config.proglang-ufr-theme.opencode;
  themes = (import ../theme-paths.nix).opencode;
in
{
  options.proglang-ufr-theme.opencode = {
    enable = lib.mkEnableOption "the ProgLang UFR themes for OpenCode";
    variants = lib.mkOption {
      type = lib.types.listOf (lib.types.enum (builtins.attrNames themes));
      default = builtins.attrNames themes;
      description = "Themes to make available in OpenCode's theme picker.";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile = lib.genAttrs' cfg.variants (
      variant: lib.nameValuePair "opencode/themes/${variant}.json" { source = themes.${variant}; }
    );
  };
}
