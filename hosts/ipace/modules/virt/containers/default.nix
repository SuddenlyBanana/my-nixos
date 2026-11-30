{ ... }:

{
  imports = [ ./unifi.nix ];

  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
      # UniFi uses host networking.
      dns.openFirewall = false;
    };
    oci-containers.backend = "podman";
  };
}
