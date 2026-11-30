{ lib, pkgs, ... }:

let
  # PCI vendor:device IDs
  # vfioPciIds = [ "15b3:1015" "15b3:6750" ];
  # vfioPciIds = [ "" ];
  vfioPciIds = [ "15b3:6750" ];
in
{
  environment.systemPackages = [ pkgs.sbctl ];

  console.earlySetup = true;

  security.protectKernelImage = true;

  boot = {
    loader.efi.canTouchEfiVariables = true;

    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      measuredBoot = {
        enable = true;
        pcrs = [
          0
          4
          7
        ];
        upstreamStaticMeasurements = lib.mkForce [
          "500-separator.pcrlock.d/300-0x00000000.pcrlock"
          "400-secureboot-separator.pcrlock.d/300-0x00000000.pcrlock"
        ];
      };
      # A loader update keeps two PCR 4 measurements. Each generation adds
      # both the normal UKI and the storage-provisioning UKI, so keep at most
      # two generations within systemd-pcrlock's eight-alternative limit.
      configurationLimit = 2;
    };

    kernel.sysctl = {
      "kernel.dmesg_restrict" = 1;
      # Block unprivileged BPF while allowing an administrator to restore it.
      "kernel.unprivileged_bpf_disabled" = 2;
      "kernel.yama.ptrace_scope" = 1;
      "net.ipv6.conf.br-lan.accept_ra" = 2;
      "net.ipv6.conf.br-lan.autoconf" = 1;
      "net.ipv4.ip_forward" = 1;
    };

    initrd = {
      luks.devices.cryptroot.crypttabExtraOpts = [ "tpm2-device=auto" ];
      availableKernelModules = [
        "xhci_pci"
        "nvme"
        "usb_storage"
        "usbhid"
        "sd_mod"
      ];
    };

    kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

    kernelModules = [
      "kvm-intel"
      "kvm-amd"
      "vfio_pci"
      "vfio_iommu_type1"
      "vfio"
    ];

    # Belongs to the Mellanox NICs passed through to opnsense. Loading either
    # driver on the host risks racing vfio-pci and leaves the card in a
    # half-initialized state that survives warm reboots.
    blacklistedKernelModules = [
      "mlx4_core"
      "mlx4_en"
      "mlx5_core"
      "mlx5_ib"
      "i2c_i801"
    ];

    # Some ConnectX-4 revisions never wake cleanly from PCI D3; disable it
    # so guests don't hang on `mlx5_core waiting for FW init`.
    extraModprobeConfig = ''
      options vfio-pci disable_idle_d3=1
    '';

    kernelParams = [
      "intel_iommu=on"
      "amd_iommu=on"
      "iommu=pt"
    ]
    ++ lib.optional (vfioPciIds != [ ]) ("vfio-pci.ids=" + lib.concatStringsSep "," vfioPciIds);
  };
}
