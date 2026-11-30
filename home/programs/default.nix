{ nix-flatpak, pkgs, pkgs-unstable, ... }:

{
  imports = [
    nix-flatpak.homeManagerModules.nix-flatpak

    ./fish
    ./ssh
    ./zoxide
    ./nnn
    ./btop
    ./fastfetch
    ./nix-your-shell
    ./starship

    ./git
    ./codex

    ./neovim
    ./helix
    ./kate
    ./vscodium

    ./kitty
    ./zen
    ./mpv
    ./vesktop

    ./flatpaks
  ];

  home.packages = with pkgs; [
    # Shell tools
    which
    tree
    file
    unzip
    wget
    ripgrep
    jq
    minicom
    picocom

    # System utils
    pciutils
    usbutils
    strace
    ltrace
    lsof
    iotop
    iftop
    nvtopPackages.intel
    intel-gpu-tools

    # Network tools
    dig
    iperf3
    netcat
    arping
    wireshark

    qemu
    python3
    openocd

    gptfdisk
    wimlib
    dmg2img
    apfsprogs

    pkgs-unstable.signal-desktop
    libreoffice
    onlyoffice-desktopeditors
    (heroic.override {
      extraPkgs = pkgs': with pkgs'; [
        gamemode
        gamescope
      ];
    })
    peazip
    unrar
    chromium

    (pkgs-unstable.kicad.override {
      addons = with pkgs-unstable.kicadAddons; [
        kikit
        kikit-library
      ];
    })
    pkgs-unstable.kikit
    freecad

    darktable
    kdePackages.kolourpaint
    krita
    inkscape
    blender
  ];
}
