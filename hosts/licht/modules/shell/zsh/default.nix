{
  config,
  pkgs,
  ...
}: {
  programs.zsh = {
    enable = true;
    enableCompletion = false; #  zshrc runs compinit itself

    initContent = ''
      # Nix knows where the plugins live in the store; hand the paths to the zshrc
      ZSH_PLUGIN_FZF_TAB="${pkgs.zsh-fzf-tab}/share/fzf-tab"
      ZSH_PLUGIN_AUTOSUGGEST="${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions"
      ZSH_PLUGIN_HIGHLIGHT="${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting"
      ZSH_COMPLETIONS="${pkgs.zsh-completions}/share/zsh/site-functions"

      source "${config.home.homeDirectory}/nixos/hosts/licht/modules/shell/zsh/config/zshrc"
    '';
  };
}
