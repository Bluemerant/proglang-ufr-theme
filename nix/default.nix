{ nixpkgs }:
let
  lib = nixpkgs.lib;
  packagesFor = import ./packages.nix;
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "x86_64-darwin"
    "aarch64-darwin"
  ];
in
{
  packages = lib.genAttrs systems (system: packagesFor nixpkgs.legacyPackages.${system});

  overlays.default = final: _prev: {
    proglang-ufr-theme = packagesFor final;
  };

  themePaths = import ./theme-paths.nix;

  homeManagerModules = {
    default = ./home-manager;
    ghostty = ./home-manager/ghostty.nix;
    kitty = ./home-manager/kitty.nix;
    zsh = ./home-manager/zsh.nix;
    opencode = ./home-manager/opencode.nix;
    neovim = ./home-manager/neovim.nix;
    tmux = ./home-manager/tmux.nix;
  };
}
