{
  config,
  pkgs,
  ...
}: let
  p = pkgs.tmuxPlugins;
in {
  home.packages = [pkgs.tmux];

  xdg.configFile."tmux/tmux.conf".source =
    config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/nixos/hosts/licht/modules/shell/tmux/config/tmux.conf";

  # Plugin paths: only Nix knows them, so Nix writes this small file
  xdg.configFile."tmux/plugins.conf".text = ''
    run-shell ${p.vim-tmux-navigator.rtp}
    run-shell ${p.tmux-thumbs.rtp}
    run-shell ${p.resurrect.rtp}
    run-shell ${p.continuum.rtp}
  '';
}
