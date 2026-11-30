{ ... }:

{
  programs.kitty = {
    enable = true;
    shellIntegration.enableFishIntegration = true;
    themeFile = "Catppuccin-Mocha";
    settings = {
      font_family = "JetBrainsMono Nerd Font Mono";
      # Kitty also restores the maximized state when it remembers window size.
      remember_window_size = "no";

      # Lets nnn's preview-tui open an unfocused preview split and use Kitty's
      # graphics protocol for image and video previews.
      allow_remote_control = "yes";
      listen_on = "unix:/tmp/kitty";
      enabled_layouts = "splits,*";
    };
  };
}
