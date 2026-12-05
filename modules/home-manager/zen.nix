{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.zen;
in
{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  options = {
    zen.enable = lib.mkEnableOption "enable zen module";
  };

  config = lib.mkIf cfg.enable {

    programs = {
      # Instructions on setting up https://github.com/0xc000022070/zen-browser-flake
      zen-browser = {
        enable = true;
        setAsDefaultBrowser = true;

        profiles.default.presets.betterfox.enable = true;
        profiles.default.presets.arkenfox.enable = true;

        profiles.default.settings = {
          "browser.search.suggest.enabled" = true;
          "browser.search.suggest.enabled.private" = true;
          "browser.search.separatePrivateDefault" = false;
          "extensions.formautofill.creditCards.enabled" = false;
          "extensions.formautofill.addresses.enabled" = false;
          "browser.ctrlTab.sortByRecentlyUsed" = true;
          "browser.startup.homepage" = "https://start.internal.codecaptured.com";

          # Disabling suggested common akrenfox issues
          # https://github.com/arkenfox/user.js/wiki/3.2-Overrides-[Common]
          # Keep Safe Browsing download protection
          "browser.safebrowsing.downloads.remote.enabled" = true;
          # Restore tabs/windows after restarting Zen
          "browser.startup.page" = 3;
          # Remember search/form entries
          "browser.formfill.enable" = true;
          # Keep logins/cookies between Zen sessions
          "privacy.sanitize.sanitizeOnShutdown" = false;
        };

        # See below link for kinds of options
        # https://github.com/0xc000022070/zen-browser-flake/blob/main/examples/19-extension-buttons.nix
        profiles.default.extensionButtons = {
          "zen-sidebar-top-buttons" = [
            "{446900e4-71c2-419f-a6a7-df9c091e268b}"
          ];
        };

        profiles.default.mods = [
          # "ad97bb70-0066-4e42-9b5f-173a5e42c6fc" # SuperPins
          "3ff55ba7-4690-4f74-96a8-9e4416685e4e" # Colored container tab
          "72f8f48d-86b9-4487-acea-eb4977b18f21" # Better CtrlTab Panel
          "a6335949-4465-4b71-926c-4a52d34bc9c0" # Better Find Bar
          # "d8b79d4a-6cba-4495-9ff6-d6d30b0e94fe" # Better Active Tab
        ];

        # Search engine configuration with custom shortcuts
        # Reference: https://github.com/nix-community/home-manager/blob/master/modules/programs/firefox/profiles/search.nix
        profiles.default.search = {
          force = true;
          default = "ddg";
        };

        profiles.default = {
          containersForce = true; # Delete containers not declared here
          containers = {
            Facebook = {
              color = "blue";
              icon = "fence";
              id = 1;
            };
            Google = {
              color = "green";
              icon = "circle";
              id = 2;
            };
            Other = {
              color = "purple";
              icon = "chill";
              id = 3;
            };
          };
        };

        policies =
          let
            mkExtensionSettings = builtins.mapAttrs (
              _: pluginId: {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/${pluginId}/latest.xpi";
                installation_mode = "force_installed";
              }
            );
          in
          {
            # Extension instructions https://github.com/0xc000022070/zen-browser-flake/tree/b6b1e625e4aa049b59930611fc20790c0ccbc840?tab=readme-ov-file#extensions
            ExtensionSettings = mkExtensionSettings {
              "{446900e4-71c2-419f-a6a7-df9c091e268b}" = "bitwarden-password-manager";
              "@testpilot-containers" = "multi-account-containers";
            };

            "3rdparty".Extensions."uBlock0@raymondhill.net".toOverwrite = {
              # Entries matching `scheme://` are also subscribed as external lists.
              filterLists = [
                "user-filters"
                "ublock-filters"
                "ublock-badware"
                "ublock-privacy"
                "ublock-unbreak"
                "adguard-spyware-url"

                # Arkenfox recommendation https://github.com/arkenfox/user.js/wiki/4.1-Extensions#-recommended
                "https://raw.githubusercontent.com/DandelionSprout/adfilt/master/LegitimateURLShortener.txt"
              ];
              filters = [ "||ads.example.org^" ]; # dashboard: My filters
              trustedSiteDirectives = [ "example.org" ]; # dashboard: Trusted sites
            };
          };
      };
    };

  };
}
