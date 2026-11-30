{ pkgs-unstable, ... }:

{
  imports = [
    ./boot.nix
    ./filesystem.nix
    ./hardware.nix
    ./graphics.nix
    ./modules/desktop

    # fuck you broadcom
    ./broadcom-proprietary.nix

    # broken / requires linux 6.6 LTS or earlier
    # ./nvidia-proprietary.nix
  ];

  networking.hostName = "headspace";

  # mbpfan 2.5 supports the applesmc hwmon interface introduced in Linux 7.3.
  services.mbpfan.package = pkgs-unstable.mbpfan;

  time.timeZone = "Europe/Warsaw";

  i18n = {
    defaultLocale = "pl_PL.UTF-8";
    extraLocaleSettings = {
      LANGUAGE = "en_US:en:C:pl";
      LC_CTYPE = "en_US.UTF-8";
      LC_MESSAGES = "en_US.UTF-8";
    };
  };

  system.stateVersion = "25.11";

  nix = {
    distributedBuilds = true;
    settings.builders-use-substitutes = true;

    buildMachines = [
      {
        hostName = "hadal-abyss-zone.infra.windows.moe";
        protocol = "ssh-ng";
        sshUser = "workspace";
        sshKey = "/root/.ssh/hadal-builder";
        system = "x86_64-linux";
        maxJobs = 6;
        supportedFeatures = [ "big-parallel" ];
      }
    ];
  };
}
