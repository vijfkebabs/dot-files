{ config, lib, pkgs, ... }:
let
  repo = "${config.home.homeDirectory}/Documents/dot-files";
  link = config.lib.file.mkOutOfStoreSymlink;

  xdgLinks = {
    btop = "btop";
    fastfetch = "fastfetch";
    fish = "fish";
    hypr = "hypr";
    mango = "mango";
    kitty = "kitty";
    nvim = "nvim";
    qutebrowser = "qutebrowser";
    rofi = "rofi";
    spicetify = "spicetify";
    swaync = "swaync";
    wallust = "wallust";
    waybar = "waybar";
    "quickshell/wallpaper-picker" = "quickshell/wallpaper-picker";
    waypaper = "waypaper";
    wezterm = "WezTerm";
    windhawk = "windhawk";
    yasb = "yasb";
    yazi = "yazi";
    "Vencord" = "Vencord";
  };
in
{
  home.packages = with pkgs; [
    awww
    btop
    fastfetch
    fish
    git
    kitty
    neovim
    pywalfox-native
    qutebrowser
    rofi
    spotify
    spicetify-cli
    swaynotificationcenter
    vscode
    waypaper
    wallust
    wezterm
    yazi
  ];

  fonts.fontconfig.enable = true;

  xdg.configFile = lib.mapAttrs (_name: source:
    {
      force = true;
      inherit source;
    }
  ) (lib.mapAttrs (_name: directory: link "${repo}/${directory}") xdgLinks);

  home.file."Pictures/wallpapers".source =
    link "${config.home.homeDirectory}/Documents/wallpapers";
  home.file.".config/Code/User/settings.json".source =
    link "${repo}/.vscode/settings.json";
  home.file.".local/bin/dotfile-switcher" = {
    source = link "${repo}/scripts/dotfile-switcher";
    executable = true;
  };
  home.file.".local/bin/toggle-power-menu" = {
    source = link "${repo}/scripts/toggle-power-menu";
    executable = true;
  };
  home.file.".local/bin/bluetooth-control" = {
    source = link "${repo}/scripts/bluetooth-control";
    executable = true;
  };
  home.file.".local/bin/toggle-bluetooth-menu" = {
    source = link "${repo}/scripts/toggle-bluetooth-menu";
    executable = true;
  };
  home.file.".local/bin/wifi-control" = {
    source = link "${repo}/scripts/wifi-control";
    executable = true;
  };
  home.file.".local/bin/toggle-wifi-menu" = {
    source = link "${repo}/scripts/toggle-wifi-menu";
    executable = true;
  };
  home.file.".local/bin/audio-control" = {
    source = link "${repo}/scripts/audio-control";
    executable = true;
  };
  home.file.".local/bin/toggle-audio-menu" = {
    source = link "${repo}/scripts/toggle-audio-menu";
    executable = true;
  };
  home.file.".local/bin/rename-wallpaper" = {
    source = link "${repo}/scripts/rename-wallpaper";
    executable = true;
  };
  home.activation.wallustTargets = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p ~/.cache/wallust ~/.cache/wal \
             ~/.config/waybar/wallust \
             ~/.config/btop/themes \
             ~/.config/Vencord/themes \
             ~/.config/spicetify/Themes/wallust
  '';
}
