{
  lib,
  config,
  pkgs,
  ...
}:

let
  cfg = config.gnome-fingerprint;
in
{
  options = {
    gnome-fingerprint.enable = lib.mkEnableOption "enable gnome-fingerprint module";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      # This enables the fingerprint setting in Gnome to be visible
      fprintd
    ];

    # TODO Gnome Fingreprint settings doesn't work yet, so use fprintd-enroll
    services.fprintd = {
      enable = true;
      tod = {
        enable = true;
        driver = pkgs.libfprint-2-tod1-goodix;
      };
    };

    # For bitwarden fingerprint login
    security.polkit.enable = true;
    security.pam.services.polkit-1.fprintAuth = true;

    # This disables fingerprint login right after reboot, since the keyring requires a password to function. Creates a cleaner UX
    programs.dconf.enable = true;
    programs.dconf.profiles.gdm.databases = [
      {
        settings = {
          "org/gnome/login-screen" = {
            enable-fingerprint-authentication = false;
          };
        };
      }
    ];
  };
}
