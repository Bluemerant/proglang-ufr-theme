{ config, lib, ... }:
let
  cfg = config.proglang-ufr-theme.zsh;
  theme = (import ../theme-paths.nix).zsh;
in
{
  options.proglang-ufr-theme.zsh = {
    enable = lib.mkEnableOption "the ProgLang UFR prompt for Zsh";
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
