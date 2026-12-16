{ config, lib, ... }:
let
  cfg = config.proglang-ufr-theme.zsh;
  paths = import ../theme-paths.nix;
  theme = if cfg.ghostty then paths.zshGhostty else paths.zsh;
in
{
  options.proglang-ufr-theme.zsh = {
    enable = lib.mkEnableOption "the ProgLang UFR prompt for Zsh";
    ghostty = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Use the explicit-colour Ghostty prompt variant instead of the ANSI prompt.";
    };
    initOrder = lib.mkOption {
      type = lib.types.int;
      default = 950;
      description = "Home Manager initContent ordering for sourcing the prompt.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.zsh.initContent = lib.mkOrder cfg.initOrder ''
      setopt prompt_subst
      source ${lib.escapeShellArg "${theme}"}
    '';
  };
}
