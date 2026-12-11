{ config, pkgs, ... }:
let
  repo = "${config.home.homeDirectory}/dot-files";
in
{
  home.packages = [ pkgs.quickshell ];

  xdg.configFile."quickshell" = {
    force = true;
    source = config.lib.file.mkOutOfStoreSymlink "${repo}/quickshell";
  };
}
