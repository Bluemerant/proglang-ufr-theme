let
  variants = [
    "unidark"
    "unilight"
    "univerydark"
    "univerylight"
  ];
  themeFiles = dir: extension: builtins.listToAttrs (
    map (variant: {
      name = variant;
      value = dir + "/${variant}.${extension}";
    }) variants
  );
in
{
  ghostty = themeFiles ../terminals/ghostty "conf";
  kitty = themeFiles ../terminals/kitty "conf";
  neovim = themeFiles ../colors "lua";
  opencode = themeFiles ../opencode/themes "json";
  omp = themeFiles ../omp/themes "json";
  tmux = themeFiles ../tmux "conf";
  zsh = ../terminals/oh-my-zsh/proglang.zsh-theme;
  zshGhostty = ../terminals/oh-my-zsh/proglang-ghostty.zsh-theme;
}
