{inputs, ...}: {
  imports = [inputs.luciole.homeModules.default];

  # The module installs the package. config.toml is the declarative base;
  # changes made in Luciole's Settings go to settings.toml and win over it.
  programs.luciole = {
    enable = true;
    settings.browser.terminal_command = "kitty";
  };

  # Installing Luciole does not make it the default, so folders open in it.
  xdg.mimeApps.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";

  # Its colours are ~/.config/luciole/colors.toml, which matugen writes on every
  # wallpaper change (see desktop/matugen); Luciole reloads them live.
}
