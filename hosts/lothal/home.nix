{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

{
  imports = [
    ../../modules/home-manager/common.nix
    inputs.zen-browser.homeModules.beta
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  home.username = "matthew";
  home.homeDirectory = "/home/matthew";

  # Packages
  home.packages = with pkgs; [
    baobab
    blender
    darktable
    discord
    element-desktop
    fresh-editor
    ghostty
    gimp
    gnome-disk-utility
    gnome-screenshot
    gnupg
    harper
    hunspell
    hunspellDicts.en-us
    inkscape
    libreoffice
    lm_sensors
    localsend
    loupe
    mission-center
    nixfmt
    nixos-option
    papers
    proton-vpn
    prusa-slicer
    showtime
    ungoogled-chromium
    vaults
    vlc
    vscode.fhs
    yubikey-manager
  ];

  programs = {
    zed-editor = {
      enable = true;
      userSettings = {
        # Enable debugging on NixOS
        dap = {
          CodeLLDB = {
            binary = lib.getExe' pkgs.lldb "lldb-dap";
          };
        };
      };
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableNushellIntegration = true;
    };
  };

  services = {
    tailscale-systray.enable = true;

    nextcloud-client = {
      enable = true;
    };
  };

  # Workaround for nextcloud not starting up properly with startInBackground
  # https://discourse.nixos.org/t/nextcloud-client-does-not-auto-start-in-gnome3/46492/7
  systemd.user.services.nextcloud-client = {
    Unit = {
      After = pkgs.lib.mkForce "graphical-session.target";
    };
  };

  xdg.autostart = {
    enable = true;
    entries = [
      (pkgs.writeText "protonvpn.desktop" ''
        [Desktop Entry]
        Type=Application
        Name=ProtonVPN
        Exec=${pkgs.proton-vpn}/bin/protonvpn-app
        X-GNOME-Autostart-enabled=true
      '')
      (pkgs.writeText "element.desktop" ''
        [Desktop Entry]
        Type=Application
        Name=Element
        Exec=${pkgs.element-desktop}/bin/element-desktop
      '')
      (pkgs.writeText "discord.desktop" ''
        [Desktop Entry]
        Type=Application
        Name=Discord
        Exec=${pkgs.discord}/bin/discord
      '')
    ];
  };

  # Custom modules

  gnome.enable = true;
  gnome-extensions.enable = true;

  git = {
    enable = true;
    gpgKeyId = "6D73CF87592E8307";
  };
  cli-tools.enable = true;
  gpg.enable = true;
  zed.enable = true;

  # Orignal install version
  home.stateVersion = "26.05";
}
