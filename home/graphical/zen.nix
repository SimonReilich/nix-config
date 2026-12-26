{
  config,
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  programs.zen-browser = {
    enable = true;
    languagePacks = [
      "en-GB"
      "de"
    ];
    profiles."simon" = {
      name = "simon";
      settings = {
        "browser.search.region" = "DE";
        "browser.search.isUS" = false;
        "browser.uidensity" = 2;
        "distribution.searchplugins.defaultLocale" = "de";
        "general.useragent.locale" = "de";
      };
      isDefault = true;
      extensions.packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
        ublock-origin
        proton-pass
        zotero-connector
      ];
      search = {
        force = true;
        default = "qwant";
        order = [
          "qwant"
          "nix-packages"
          "nixos-wiki"
        ];
        engines = {
          qwant = {
            name = "Qwant";
            urls = [ { template = "https://www.qwant.com/?q={searchTerms}"; } ];
            iconMapObj."16" = "https://www.qwant.com/favicon.ico";
            definedAliases = [ "@q" ];
          };

          nix-packages = {
            name = "Nix Packages";
            urls = [
              {
                template = "https://search.nixos.org/packages";
                params = [
                  {
                    name = "type";
                    value = "packages";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];

            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            definedAliases = [ "@np" ];
          };

          nixos-wiki = {
            name = "NixOS Wiki";
            urls = [ { template = "https://wiki.nixos.org/w/index.php?search={searchTerms}"; } ];
            iconMapObj."16" = "https://wiki.nixos.org/favicon.ico";
            definedAliases = [ "@nw" ];
          };

          translator-de-en = {
            name = "Google Translate DE -> EN";
            urls = [
              { template = "https://translate.google.com/?hl=de&sl=de&tl=en&text={searchTerms}&op=translate"; }
            ];
            definedAliases = [ "@de-en" ];
          };

          translator-en-de = {
            name = "Google Translate EN -> DE";
            urls = [
              { template = "https://translate.google.com/?hl=de&sl=en&tl=de&text={searchTerms}&op=translate"; }
            ];
            definedAliases = [ "@en-de" ];
          };

          google.metaData.alias = "@g";
        };
      };
      spacesForce = true;
      spaces = {
        "Main" = {
          icon = "🏠";
          position = 1000;
        };
        "Study" = {
          icon = "🎓";
          position = 2000;
        };
        "Social" = {
          icon = "📷";
          position = 3000;
        };
        "Dev" = {
          icon = "👾";
          position = 4000;
        };
        "Creative" = {
          icon = "🎨";
          position = 5000;
        };
      };
    };
    policies = {
      # Feature Disabling
      DisableFirefoxStudies = true;
      DisableFirefoxScreenshots = true;
      DisableForgetButton = true;
      DisableMasterPasswordCreation = true;
      DisableProfileImport = true;
      DisableProfileRefresh = true;
      DisableSetDesktopBackground = true;
      DisablePocket = true;
      DisableTelemetry = true;
      DisablePasswordReveal = true;
      DisableAppUpdate = true;
      DisableFeedbackCommands = true;
      DontCheckDefaultBrowser = true;
      NoDefaultBookmarks = true;
      OfferToSaveLogins = false;
      AutofillCreditCardEnabled = false;

      # Access Restrictions
      BlockAboutConfig = false;
      BlockAboutProfiles = true;
      BlockAboutSupport = true;

      # UI and Behavior
      AutofillAddressEnabled = true;
      DisableFirefoxAccounts = false;
      EnableTrackingProtection = {
        Value = true;
        Locked = true;
        Cryptomining = true;
        Fingerprinting = true;
      };
    };
  };

  stylix.targets.zen-browser.profileNames = [ "simon" ];
}
