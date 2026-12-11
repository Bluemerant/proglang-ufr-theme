{ config, lib, ... }:
let
  cfg = config.proglang-ufr-theme.tmux;
  themes = (import ../theme-paths.nix).tmux;
in
{
  options.proglang-ufr-theme.tmux = {
    enable = lib.mkEnableOption "the ProgLang UFR themes for tmux";
    variant = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrNames themes));
      default = "unidark";
      description = "Theme to source in Home Manager's tmux config. Use null to manage the source-file line yourself.";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile = lib.mapAttrs' (
      variant: source: lib.nameValuePair "tmux/proglang/${variant}.conf" { inherit source; }
    ) themes;
    programs.tmux.extraConfig = lib.mkIf (cfg.variant != null) (
      lib.mkBefore "source-file ${config.xdg.configHome}/tmux/proglang/${cfg.variant}.conf"
    );
  };
}
