{
  description = "dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    areofyl-fetch.url = "github:areofyl/fetch";
  };

  outputs = { self, nixpkgs, home-manager, areofyl-fetch, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;   # vscode, discord, spotify
      };
    in {
      homeManagerModules = {
        dotfiles = import ./modules/dotfiles.nix;
        hypr = import ./modules/hypr.nix;
        mango = import ./modules/mango.nix;
        kitty = import ./modules/kitty.nix;
        rofi = import ./modules/rofi.nix;
        quickshell = import ./modules/quickshell.nix;
        waybar = import ./modules/waybar.nix;
        waypaper = import ./modules/waypaper.nix;
        wallust = import ./modules/wallust.nix;
        apps = import ./modules/apps.nix;
        default = {
          imports = [
            self.homeManagerModules.dotfiles
            self.homeManagerModules.hypr
            self.homeManagerModules.mango
            self.homeManagerModules.kitty
            self.homeManagerModules.rofi
            self.homeManagerModules.quickshell
            self.homeManagerModules.waybar
            self.homeManagerModules.waypaper
            self.homeManagerModules.wallust
            self.homeManagerModules.apps
          ];
        };
      };

      homeConfigurations.vijfkebabs = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          self.homeManagerModules.default
          areofyl-fetch.homeManagerModules.default
          {
            home.username = "vijfkebabs";
            home.homeDirectory = "/home/vijfkebabs";
            home.stateVersion = "25.11"; # set to your NixOS release
            programs.home-manager.enable = true;
            programs.fetch.enable = true;
          }
        ];
      };
    };
}