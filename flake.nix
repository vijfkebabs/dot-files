{
  description = "dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-system.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs-system";
    };
    areofyl-fetch.url = "github:areofyl/fetch";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    discord-phoenix.url = "github:Deathedit/discord-phoenix-flake";
    omen-space = {
      url = "github:yunusemreyl/omen-space";
      inputs.nixpkgs.follows = "nixpkgs-system";
    };
  };

  outputs = inputs@{ self, nixpkgs, nixpkgs-system, home-manager, areofyl-fetch, mangowm, spicetify-nix, discord-phoenix, omen-space, ... }:
    let
      system = "x86_64-linux";
      username = builtins.getEnv "USER";
      homeDirectory = builtins.getEnv "HOME";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;   # vscode, discord, spotify
        overlays = [ discord-phoenix.overlays.default ];
      };
    in {
      nixosConfigurations.nixowo = nixpkgs-system.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          ./nixos/configuration.nix
          mangowm.nixosModules.mango
          omen-space.nixosModules.default
        ];
      };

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
        spicetify = import ./modules/spicetify.nix;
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
            self.homeManagerModules.spicetify
          ];
        };
      };

      homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs; };
        modules = [
          self.homeManagerModules.default
          areofyl-fetch.homeManagerModules.default
          {
            home.username = username;
            home.homeDirectory = homeDirectory;
            home.stateVersion = "25.11";
            programs.home-manager.enable = true;
            programs.fetch.enable = true;
          }
        ];
      };
    };
}