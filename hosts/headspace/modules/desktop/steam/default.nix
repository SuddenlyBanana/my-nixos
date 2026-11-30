{
  lib,
  nix-gaming-edge,
  pkgs,
  ...
}:

let
  steamGpuPstate = pkgs.writeShellApplication {
    name = "steam-gpu-pstate";
    runtimeInputs = [ pkgs.coreutils ];
    text = builtins.readFile ./steam-gpu-pstate;
  };
  steamGamemodeRun = pkgs.writeShellApplication {
    name = "steam-gamemode-run";
    runtimeInputs = [ pkgs.gamemode ];
    text =
      lib.replaceStrings
        [ "@gamemodeLib64@" "@gamemodeLib32@" "@systemctl@" ]
        [
          "${pkgs.gamemode.lib}/lib"
          "${pkgs.pkgsi686Linux.gamemode.lib}/lib"
          "${pkgs.systemd}/bin/systemctl"
        ]
        (builtins.readFile ./steam-gamemode-run);
  };
in
{
  systemd.services.steam-gpu-pstate = {
    description = "Set the Nouveau GT 650M performance state for Steam";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${steamGpuPstate}/bin/steam-gpu-pstate 0e";
    };
  };

  systemd.services.steam-gpu-pstate-low = {
    description = "Return the Nouveau GT 650M to its low-power state";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${steamGpuPstate}/bin/steam-gpu-pstate 07";
    };
  };

  security.polkit = {
    enable = true;
    extraConfig = builtins.readFile ./steam-gpu-pstate.rules;
  };

  programs = {
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      extraCompatPackages = [
        nix-gaming-edge.packages.${pkgs.stdenv.hostPlatform.system}.proton-cachyos
      ];
      gamescopeSession.enable = true;
      package = pkgs.steam.override {
        extraPkgs =
          pkgs': with pkgs'; [
            gamemode
            gamemode.lib
            steamGamemodeRun
          ];
      };
    };
    gamemode.enable = true;
    gamescope = {
      enable = true;
      # Steam's pressure-vessel sandbox cannot inherit this file capability.
      # Gamescope works without it, but has no real-time scheduling privilege.
      capSysNice = false;
    };
  };

  hardware = {
    xpadneo.enable = true;
    steam-hardware.enable = true;
  };

  nix.settings = {
    substituters = [ "https://nix-cache.tokidoki.dev/tokidoki" ];
    trusted-public-keys = [ "tokidoki:MD4VWt3kK8Fmz3jkiGoNRJIW31/QAm7l1Dcgz2Xa4hk=" ];
  };
}
