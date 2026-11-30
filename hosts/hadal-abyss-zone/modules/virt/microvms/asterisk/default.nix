{
  config,
  lib,
  pkgs,
  secrets,
  ...
}:

let
  cfg = config.hadal.microvms.asterisk;
  topology = import ../topology.nix { inherit secrets; };
  inherit (topology.infrastructure) asteriskAddress hostAddress;
  tapId = "vm-db-05";
  mtu = 9000;
in
{
  options.hadal.microvms.asterisk = {
    enable = lib.mkEnableOption "the Asterisk PBX MicroVM";
    autostart = lib.mkEnableOption "starting the Asterisk PBX MicroVM at boot";
  };

  config = lib.mkIf cfg.enable {
    systemd.services."microvm-tap-interfaces@asterisk".serviceConfig.ExecStartPost =
      "${pkgs.iproute2}/bin/ip link set dev ${tapId} mtu ${toString mtu}";

    microvm.vms.asterisk = {
      inherit (cfg) autostart;
      config = {
        imports = [
          (import ../guest-base.nix {
            hostName = "asterisk";
            address = asteriskAddress;
            inherit hostAddress tapId mtu;
            macAddress = "02:00:00:02:00:22";
            vsockCid = 23;
            mem = 512;
            vcpu = 1;
            bootstrapShare = true;
          })
        ];

        services.asterisk = {
          enable = true;
          confFiles = {
            "pjsip.conf" = builtins.readFile ./pjsip.conf;
            "extensions.conf" = builtins.readFile ./extensions.conf;
          };
        };

        systemd.services.asterisk = {
          unitConfig.RequiresMountsFor = [ "/run/hadal-bootstrap" ];
          serviceConfig.RuntimeDirectory = "asterisk";
          preStart = lib.mkAfter ''
            install -d -m 0750 -o asterisk -g asterisk /run/asterisk
            install -m 0400 -o asterisk -g asterisk /run/hadal-bootstrap/pjsip-auth.conf /run/asterisk/pjsip-auth.conf
          '';
        };

        networking.firewall.extraInputRules = ''
          ip6 saddr ${hostAddress}/128 tcp dport 22 accept
        '';
      };
    };
  };
}
