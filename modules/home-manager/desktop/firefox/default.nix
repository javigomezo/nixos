{self, ...}: {
  flake.modules.homeManager.firefox = {
    config,
    pkgs,
    ...
  }: {
    imports = [
      self.modules.homeManager.firefoxProfile
    ];
    #imports = [./zen];
    # home.file.".mozilla/firefox/javier/chrome/firefox-cascade-theme".source = inputs.firefox-cascade-theme;
    programs.chromium = {
      enable = true;
      extensions = [
        {id = "ghmbeldphafepmbegfdlkpapadhbakde";} # Protonpass
      ];
      package = pkgs.brave-origin;
    };
    programs.firefox = {
      enable = true;
      configPath = "${config.xdg.configHome}/mozilla/firefox";
      policies = {
        SecurityDevices = {
          "OpenSC PKCS11" = "/run/current-system/sw/lib/opensc-pkcs11.so";
        };

        # Debloat / telemetry
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        DisableAccounts = true;
        DisableFeedbackCommands = true;
        DontCheckDefaultBrowser = true;
        NoDefaultBookmarks = true;
        CaptivePortal = false;
        SearchSuggestEnabled = false;

        GenerativeAI = {
          Enabled = false;
          Locked = true;
        };

        UserMessaging = {
          ExtensionRecommendations = false;
          FeatureRecommendations = false;
          UrlbarInterventions = false;
          MoreFromMozilla = false;
          SkipOnboarding = true;
        };

        FirefoxHome = {
          Search = true;
          Pocket = false;
          Snippets = false;
          TopSites = false;
          Highlights = false;
        };

        Homepage = {
          URL = "http://nuc8i3beh:3333";
          StartPage = "homepage";
          Locked = false;
        };

        # Use password manager
        PasswordManagerEnabled = false;
        OfferToSaveLogins = false;
        AutofillCreditCardEnabled = false;

        # Hardening
        HttpsOnlyMode = "enabled";
        HttpAllowlist = ["http://nuc8i3beh:3333"];
        DNSOverHTTPS = {
          Enabled = false;
          Locked = true;
        };
        OverridePostUpdatePage = "";
      };
      package = pkgs.wrapFirefox pkgs.firefox-unwrapped {
        extraPolicies = {
          PasswordManagerEnabled = false;
          UserMessaging = {
            ExtensionRecommendations = false;
            SkipOnboarding = true;
          };
        };
      };
    };
  };
}
