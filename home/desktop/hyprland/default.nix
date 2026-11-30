{ config, lib, pkgs, ... }:

let
  hyprlock = lib.getExe pkgs.hyprlock;
  wofi = lib.getExe pkgs.wofi;
  cliphist = lib.getExe pkgs.cliphist;
  wlPaste = lib.getExe' pkgs.wl-clipboard "wl-paste";
  wlCopy = lib.getExe' pkgs.wl-clipboard "wl-copy";
  wayshot = lib.getExe pkgs.wayshot;
  hyprshutdown = lib.getExe pkgs.hyprshutdown;
  kitty = lib.getExe pkgs.kitty;
  dolphin = lib.getExe pkgs.kdePackages.dolphin;
  brightnessctl = lib.getExe pkgs.brightnessctl;
  playerctl = lib.getExe pkgs.playerctl;
  wpctl = lib.getExe' pkgs.wireplumber "wpctl";
  eject = lib.getExe' pkgs.util-linux "eject";
  uwsm = lib.getExe pkgs.uwsm;
  screenshotDirectory = "${config.home.homeDirectory}/Pictures/Screenshots";
in {
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    # UWSM starts and stops the graphical session.
    systemd.enable = false;

    settings = {
      monitor = [
        {
          output = "LVDS-1";
          mode = "1440x900@59.90";
          position = "0x0";
          scale = 1;
        }
        {
          output = "LVDS-2";
          disabled = true;
        }
      ];

      gesture = [
        {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        }
        {
          fingers = 4;
          direction = "horizontal";
          action = "workspace";
        }
      ];

      config.input = {
        # The Polish layout has no Macintosh variant.  Use a complete XKB
        # keymap to correct the two ISO positions on the built-in MBP keyboard.
        kb_file = "${config.xdg.configHome}/hypr/macbook-pl.xkb";

        touchpad = {
          natural_scroll = true;
          clickfinger_behavior = true;
          tap_and_drag = false;
        };
      };
    };

    extraConfig = ''
      require("functions")
    '';
  };

  xdg.configFile."hypr/functions.lua".source = ./hyprland.lua;
  xdg.configFile."hypr/macbook-pl.xkb".source = ./macbook-pl.xkb;

  # UWSM imports this before it starts Hyprland, making Intel the primary
  # Aquamarine renderer while retaining Nouveau for explicit DRI_PRIME use.
  xdg.configFile."uwsm/env-hyprland".source = ./env-hyprland;

  xdg.configFile."hypr/nix-paths.lua".text = ''
    return {
      wofi = "${wofi}",
      hyprlock = "${hyprlock}",
      cliphist = "${cliphist}",
      wl_paste = "${wlPaste}",
      wl_copy = "${wlCopy}",
      wayshot = "${wayshot}",
      hyprshutdown = "${hyprshutdown}",
      kitty = "${kitty}",
      dolphin = "${dolphin}",
      brightnessctl = "${brightnessctl}",
      playerctl = "${playerctl}",
      wpctl = "${wpctl}",
      eject = "${eject}",
      uwsm = "${uwsm}",
      screenshot_directory = "${screenshotDirectory}",
    }
  '';

  # Ensures Wayshot's output directory exists without imperative setup.
  home.file."Pictures/Screenshots/.keep".text = "";
}
