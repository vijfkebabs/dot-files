{ pkgs, inputs, ... }:
let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [
    inputs.spicetify-nix.homeManagerModules.default
  ];

  programs.spicetify = {
    enable = true;
    theme = {
      name = "wallust";
      src = ./../spicetify/Themes/wallust;
      injectCss = true;
      injectThemeJs = true;
      replaceColors = true;
      sidebarConfig = false;
      homeConfig = true;
      overwriteAssets = false;
    };
    colorScheme = "wallust";
    enabledCustomApps = with spicePkgs.apps; [
      marketplace
    ];
  };
}