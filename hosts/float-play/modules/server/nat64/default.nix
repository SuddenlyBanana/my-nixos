{
  config,
  lib,
  pkgs,
  secrets,
  ...
}:

let
  nat64 = import ../../../../../modules/server/nat64-topology.nix { inherit secrets; };
  loadJool = "${pkgs.bash}/bin/bash ${
    pkgs.replaceVars ./load-jool.sh {
      KERNEL = "${config.boot.kernelPackages.kernel}/${config.system.boot.loader.kernelFile}";
      MODULE_DIR = "${config.system.modulesTree}/lib/modules";
      MODPROBE = "${pkgs.kmod}/bin/modprobe";
    }
  }";
  firewall = pkgs.replaceVars ./firewall.sh {
    XTABLES_LIBDIR = "${
      pkgs.buildEnv {
        name = "jool-xtables";
        paths = [
          pkgs.iptables.lib
          pkgs.jool-cli
        ];
        pathsToLink = [ "/lib/xtables" ];
      }
    }/lib/xtables";
    IPV6_SOURCES = builtins.concatStringsSep " " nat64.clientPrefixes;
    PUBLIC_IPV4 = secrets.publicIps.float-play.v4;
    PREFIX = nat64.prefix;
  };
in
{
  assertions = [
    {
      assertion = !config.networking.nftables.enable;
      message = "The scoped Jool iptables target currently requires float-play's iptables firewall backend.";
    }
  ];
  networking.jool = {
    enable = true;
    # Explicit iptables matches constrain translation BEFORE Jool bypasses
    # FORWARD. Never attach an unrestricted translator to the public NIC.
    nat64.hadal = {
      framework = "iptables";
      global.pool6 = nat64.prefix;
      pool4 =
        map
          (protocol: {
            inherit protocol;
            prefix = "${secrets.publicIps.float-play.v4}/32";
            "port range" = "61001-65535";
          })
          [
            "TCP"
            "UDP"
            "ICMP"
          ];
    };
  };

  systemd.services.jool-nat64-hadal.serviceConfig = {
    BindReadOnlyPaths = [ "/run/booted-system/kernel" ];
    ExecStartPre = lib.mkForce loadJool;
  };

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = lib.mkDefault 1;
    "net.ipv6.conf.all.forwarding" = lib.mkDefault 1;
    # Jool and local sockets share this public IPv4 address.
    "net.ipv4.ip_local_reserved_ports" = "61001-65535";
  };

  # Jool's scoped rules use the NixOS iptables firewall hooks.
  networking.nftables.enable = lib.mkForce false;
  networking.firewall = {
    # Register the JOOL target before installing rules, including on reload.
    extraCommands = ''
      ${loadJool}
      ${pkgs.bash}/bin/bash ${firewall} start
    '';
    extraStopCommands = "${pkgs.bash}/bin/bash ${firewall} stop";
  };
}
