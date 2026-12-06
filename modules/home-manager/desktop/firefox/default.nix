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

        # GenerativeAI = {
        #   Enabled = false;
        #   Locked = true;
        # };
        AIControls = {
          Default = {
            Value = "blocked";
            Locked = true;
          };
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
          TopSites = false;
          SponsoredTopSites = false;
          Highlights = false;
          Stories = false;
          SponsoredStories = false;
        };

        FirefoxSuggest = {
          WebSuggestions = false;
          SponsoredSuggestions = false;
          ImproveSuggest = false;
          Locked = true;
        };

        Homepage = {
          URL = "http://nuc8i3beh:3333";
          StartPage = "homepage";
        };

        # Use password manager
        PasswordManagerEnabled = false;
        # OfferToSaveLogins = false;
        AutofillCreditCardEnabled = false;

        # Hardening
        HttpsOnlyMode = "enabled";
        HttpAllowlist = ["http://nuc8i3beh:3333"];
        DNSOverHTTPS = {
          Enabled = false;
          Locked = true;
        };
        OverridePostUpdatePage = "";

        SkipTermsOfUse = true;
        IPProtectionAvailable = false;
        VisualSearchEnabled = false;
        AutofillAddressEnabled = false;
        NetworkPrediction = false;
        OverrideFirstRunPage = "";
      };
    };
  };
}
