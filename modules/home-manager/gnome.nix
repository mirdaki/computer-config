# Generated via dconf2nix: https://github.com/gvolpe/dconf2nix
# Cleaned out values I didn't manually set

# TODO: Gnome with just dconf doesn't configure apps to startup properly yet
# https://github.com/nix-community/home-manager/issues/3447

{ lib, config, ... }:

with lib.hm.gvariant;

let
  cfg = config.gnome;
in
{
  options = {
    gnome.enable = lib.mkEnableOption "enable gnome module";
  };

  config = lib.mkIf cfg.enable {

    dconf = {
      enable = true;
      settings = {
        "org/gnome/desktop/break-reminders" = {
          selected-breaks = [ "eyesight" ];
        };

        "org/gnome/desktop/break-reminders/eyesight" = {
          play-sound = true;
        };

        "org/gnome/desktop/break-reminders/movement" = {
          duration-seconds = mkUint32 300;
          interval-seconds = mkUint32 1800;
          play-sound = true;
        };

        "org/gnome/desktop/datetime" = {
          automatic-timezone = true;
        };

        "org/gnome/desktop/interface" = {
          accent-color = "orange";
          clock-format = "12h";
          color-scheme = "prefer-dark";
          show-battery-percentage = true;
        };

        "org/gnome/desktop/peripherals/mouse" = {
          natural-scroll = false;
        };

        "org/gnome/desktop/peripherals/touchpad" = {
          click-method = "fingers";
          tap-to-click = false;
          two-finger-scrolling-enabled = true;
        };

        "org/gnome/desktop/search-providers" = {
          enabled = [ "org.gnome.Weather.desktop" ];
          sort-order = [
            "org.gnome.Settings.desktop"
            "org.gnome.Contacts.desktop"
            "org.gnome.Nautilus.desktop"
          ];
        };

        "org/gnome/desktop/wm/keybindings" = {
          close = [ "<Super>w" ];
          switch-applications = [ ];
          switch-applications-backward = [ ];
          switch-to-workspace-left = [ "<Control><Super>Left" ];
          switch-to-workspace-right = [ "<Control><Super>Right" ];
          switch-windows = [ "<Alt>Tab" ];
          switch-windows-backward = [ "<Shift><Alt>Tab" ];
        };

        "org/gnome/desktop/wm/preferences" = {
          button-layout = "appmenu:minimize,close";
        };

        "org/gnome/mutter" = {
          dynamic-workspaces = true;
          edge-tiling = true;
          workspaces-only-on-primary = false;
        };

        "org/gnome/settings-daemon/plugins/color" = {
          night-light-enabled = true;
          night-light-schedule-automatic = true;
          night-light-temperature = mkUint32 3386;
        };

        "org/gnome/settings-daemon/plugins/media-keys" = {
          custom-keybindings = [
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
          ];
        };

        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
          binding = "<Super>t";
          command = "ghostty";
          name = "Terminal";
        };

        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
          binding = "<Shift><Control>Escape";
          command = "gnome-system-monitor";
          name = "System monitor";
        };

        "org/gnome/settings-daemon/plugins/power" = {
          ambient-enabled = false;
        };

        "org/gnome/shell" = {
          favorite-apps = [
            "org.gnome.Nautilus.desktop"
            "zen-beta.desktop"
            "dev.zed.Zed.desktop"
            "element-desktop.desktop"
            "discord.desktop"
          ];
        };

        "org/gnome/shell/app-switcher" = {
          current-workspace-only = true;
        };

        "org/gnome/shell/keybindings" = {
          show-screenshot-ui = [ "<Shift><Super>s" ];
        };

        "org/gnome/system/location" = {
          enabled = true;
        };

        "org/gtk/settings/file-chooser" = {
          clock-format = "12h";
        };
      };
    };
  };
}
