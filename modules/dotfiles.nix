{ config, lib, pkgs, ... }:
let
  repo = "${config.home.homeDirectory}/dot-files";
  link = config.lib.file.mkOutOfStoreSymlink;

  xdgLinks = {
    btop = "btop";
    fastfetch = "fastfetch";
    fish = "fish";
    "gtk-3.0" = "gtk-3.0";
    "gtk-4.0" = "gtk-4.0";
    hypr = "hypr";
    kitty = "kitty";
    nvim = "nvim";
    qutebrowser = "qutebrowser";
    rofi = "rofi";
    scripts = "scripts";
    swaync = "swaync";
    wallust = "wallust";
    waybar = "waybar";
    waypaper = "waypaper";
    wezterm = "WezTerm";
    yazi = "yazi";
    "Vencord" = "Vencord";
  };
in
{
  home.packages = with pkgs; [
    awww
    btop
    librewolf
    ripgrep
    (python3.withPackages (ps: [ ps.opencv4 ]))
    qt6.qtshadertools
    lm_sensors
    playerctl
    nerd-fonts.gohufont
    nerd-fonts.jetbrains-mono
    nerd-fonts.departure-mono
    fastfetch
    pfetch
    cpufetch
    (gpufetch.override {
      cudaSupport = true;
      cudaPackages = cudaPackages_12;
    })
    git
    kitty
    neovim
    pywalfox-native
    qutebrowser
    rofi
    swaynotificationcenter
    libnotify
    vscode
    waypaper
    wallust
    yazi
    grim
    slurp
    wl-clipboard
    cliphist
    imagemagick
    satty
    gcc
    pulseaudio
    adwaita-icon-theme
    steam
    (discord.override { withVencord = true; })
    brotli
    bat
    fd
  ];

  fonts.fontconfig.enable = true;

  programs.bash = {
    enable = true;
    initExtra = ''
      fastfetch
    '';
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = false;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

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
  home.file.".local/bin/dotfile-switcher".source =
    link "${repo}/scripts/dotfile-switcher";
  home.file.".local/bin/toggle-power-menu".source =
    link "${repo}/scripts/toggle-power-menu";
  home.file.".local/bin/bluetooth-control".source =
    link "${repo}/scripts/bluetooth-control";
  home.file.".local/bin/toggle-bluetooth-menu".source =
    link "${repo}/scripts/toggle-bluetooth-menu";
  home.file.".local/bin/wifi-control".source =
    link "${repo}/scripts/wifi-control";
  home.file.".local/bin/toggle-wifi-menu".source =
    link "${repo}/scripts/toggle-wifi-menu";
  home.file.".local/bin/audio-control".source =
    link "${repo}/scripts/audio-control";
  home.file.".local/bin/toggle-audio-menu".source =
    link "${repo}/scripts/toggle-audio-menu";
  home.file.".local/bin/rename-wallpaper".source =
    link "${repo}/scripts/rename-wallpaper";
  home.file.".local/bin/list-wallpapers".source = 
    link "${repo}/scripts/list-wallpapers";
  home.file.".local/bin/clipboard-control".source =
    link "${repo}/scripts/clipboard-control";

  home.activation.wallustTargets = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p ${config.home.homeDirectory}/.cache/wallust ${config.home.homeDirectory}/.cache/wal \
             ${config.home.homeDirectory}/.config/waybar/wallust \
             ${config.home.homeDirectory}/.config/btop/themes \
             ${config.home.homeDirectory}/.config/Vencord/themes \
             ${config.home.homeDirectory}/.config/spicetify/Themes/wallust
  '';
}