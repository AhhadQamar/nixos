{
  config,
  pkgs,
  ...
}: {
  home.packages = [pkgs.starship];

  xdg.configFile."starship.toml".source =
    config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/nixos/hosts/licht/modules/shell/starship/config/starship.toml";
}
