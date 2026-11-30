{ secrets, ... }:

{
  networking.useDHCP = false;
  systemd.network.networks."10-lan" = {
    matchConfig.Name = "end0 eth0 en*";
    address = [
      "${secrets.privateIps.ipace.v6}/64"
      "${secrets.privateIps.ipace.v4}/24"
    ];
    networkConfig = {
      # Keep the existing DHCP addresses and routes during the static address rollout.
      DHCP = "yes";
      IPv6AcceptRA = true;
      MulticastDNS = true;
    };
    linkConfig.RequiredForOnline = "routable";
  };
}
