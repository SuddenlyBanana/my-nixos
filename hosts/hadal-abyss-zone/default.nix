{ ... }:

{
  imports = [
    ./boot.nix
    ./filesystem.nix
    ./storage.nix
    ./hardware.nix
    ./networking.nix
    ./power.nix
    ./deployment
    ./modules/server
    ./modules/virt
  ];

  networking.hostName = "hadal-abyss-zone";

  services.openssh = {
    openFirewall = false;
    settings = {
      AllowUsers = [ "workspace" ];
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  time.timeZone = "Etc/UTC";

  nix.buildLogRetention = "30d";

  system.stateVersion = "26.05";

  users.users.workspace.openssh.authorizedKeys.keys = [
    "restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPdKD64Xzosu+XBBo1ttm8uSpQtLyiLZWfhAn+S5pEe/ root@headspace"
  ];

}
