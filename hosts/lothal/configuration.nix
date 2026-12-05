{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  ...
}:

let
  hostName = "lothal";
  primaryUser = "matthew";
  baseDomainName = "codecaptured.com";
  filesPath = "/mnt/files";
  mediaPath = "/mnt/media";
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/common.nix
  ];

  # Standard system settings

  # TODO: Can't write in subdirectories,
  fileSystems.${filesPath} = {
    device = "192.168.0.205:/mnt/data/files";
    fsType = "nfs";
    # Wait till access to mount
    options = [
      "x-systemd.automount"
      "noauto"
    ];
  };

  fileSystems.${mediaPath} = {
    device = "192.168.0.205:/mnt/data/media";
    fsType = "nfs";
    # Wait till access to mount
    options = [
      "x-systemd.automount"
      "noauto"
    ];
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs-unstable.linuxPackages_latest;

  # For Thunderbolt GPU
  services.hardware.bolt.enable = true;

  boot.kernelParams = [
    "iommu=pt"
    "pcie_ports=native"
    "pci=assign-busses,hpbussize=0x33,realloc,hpmmiosize=128M,hpmmioprefsize=16G"
    "pcie_port_pm=off"
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # VA-API (iHD) userspace
      vpl-gpu-rt # oneVPL (QSV) runtime
      intel-compute-runtime # OpenCL (NEO) + Level Zero for Arc/Xe
    ];
  };
  hardware.enableRedistributableFirmware = true;

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD"; # Prefer the modern iHD backend
  };

  services.xserver.videoDrivers = [ "modesetting" ];

  boot.kernelModules = [ "xe" ];

  # Desktop
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  gnome-fingerprint.enable = true;

  # Yubikey
  services.udev.packages = [ pkgs.yubikey-personalization ];
  services.pcscd.enable = true;
  programs.yubikey-touch-detector = {
    enable = true;
  };

  # Custom modules

  common-config = {
    enable = true;
    hostName = hostName;
  };
  common-workstation-config.enable = true;

  user = {
    enable = true;
    name = primaryUser;
    shell = pkgs.bash;
  };

  plymouth.enable = true;

  flatpak = {
    enable = true;
    flatpakStore = pkgs.gnome-software;
  };

  # This allows setting nushell as the default shell, while avoiding issues with it not being POSIX compliant
  # https://www.nushell.sh/book/default_shell.html#setting-nu-as-login-shell-linux-bsd-macos
  # TODO: See if I can make this specific to my user and/or if I can implment the workaround described in the above link well
  programs.bash.interactiveShellInit = ''
    # Avoid spawning nu in non-interactive sessions or dumb terminals (like Emacs/Tramp)
    if ! [ "$TERM" = "dumb" ] && [ -z "$BASH_EXECUTION_STRING" ] && [ -z "$IN_NIX_SHELL" ]; then
      exec nu
    fi
  '';

  # Specific package settings

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  environment.systemPackages = with pkgs; [
    android-tools
    # Bitwarden can't be installed with home manger for fingerprint auth to work
    bitwarden-desktop
    distrobox
  ];

  programs.steam.enable = true;

  services = {
    tailscale = {
      enable = true;
      extraUpFlags = [ "--login-server=https://net.${baseDomainName}" ];
      # Allows the systray to funciton
      extraSetFlags = [ "--operator=${primaryUser}" ];
    };
  };

  # Orignal install version
  system.stateVersion = "26.05";
}
