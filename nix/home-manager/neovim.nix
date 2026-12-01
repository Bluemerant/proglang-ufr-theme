{ config, lib, pkgs, ... }:
let
  cfg = config.proglang-ufr-theme.neovim;
  plugin = (import ../packages.nix pkgs).neovim;
  variants = builtins.attrNames (import ../theme-paths.nix).neovim;
in
{
  options.proglang-ufr-theme.neovim = {
    enable = lib.mkEnableOption "the ProgLang UFR plugin for Neovim";
    variant = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum variants);
      default = null;
      description = "Colourscheme to activate on startup.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.neovim.plugins = [
      {
        inherit plugin;
        type = "lua";
        config = lib.optionalString (cfg.variant != null) ''vim.cmd.colorscheme("${cfg.variant}")'';
      }
    ];
  };
}
