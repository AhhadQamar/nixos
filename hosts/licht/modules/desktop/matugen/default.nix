{
  lib,
  pkgs,
  ...
}: {
  home.packages = [pkgs.matugen];

  # Config and templates live in this folder; Home Manager links them into
  # ~/.config/matugen. Generated files go to ~/.cache/matugen (see config.toml).
  xdg.configFile."matugen/config.toml".source = ./config.toml;
  xdg.configFile."matugen/templates" = {
    source = ./templates;
    recursive = true;
  };

  # Make sure the output folder exists before the first run.
  home.activation.ensureMatugenCache = lib.hm.dag.entryAfter ["writeBoundary"] ''
    mkdir -p "$HOME/.cache/matugen"
  '';
}
