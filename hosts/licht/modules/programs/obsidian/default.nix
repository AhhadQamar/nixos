{
  config,
  lib,
  pkgs,
  ...
}: let
  vault = "Documents/Vault"; # relative to $HOME, which is what home.file wants
  repo = "${config.home.homeDirectory}/nixos/hosts/licht/modules/programs/obsidian";
in {
  home.packages = [pkgs.obsidian];

  # 1. My own theme: a link to the file in the repo, so edits show up
  #    in Obsidian with no rebuild (same idea as the mpv module).
  home.file."${vault}/.obsidian/snippets/vault.css".source =
    config.lib.file.mkOutOfStoreSymlink "${repo}/config/vault.css";

  # 2. The wallpaper colours: matugen writes ~/.cache/matugen/obsidian-matugen.css,
  #    this links it into the vault. Enable the "obsidian-matugen" snippet once
  #    in Obsidian (Settings > Appearance > CSS snippets).
  home.activation.linkObsidianMatugen = lib.hm.dag.entryAfter ["linkGeneration"] ''
    mkdir -p "$HOME/.cache/matugen"
    [ -e "$HOME/.cache/matugen/obsidian-matugen.css" ] || touch "$HOME/.cache/matugen/obsidian-matugen.css"
    ln -sfn "$HOME/.cache/matugen/obsidian-matugen.css" \
      "$HOME/${vault}/.obsidian/snippets/obsidian-matugen.css"
  '';
}
