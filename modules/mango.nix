{ config, ... }:
let
  repo = "${config.home.homeDirectory}/dot-files";
in
{
  xdg.configFile."mango" = {
    force = true;
    source = config.lib.file.mkOutOfStoreSymlink "${repo}/mango";
  };
}
