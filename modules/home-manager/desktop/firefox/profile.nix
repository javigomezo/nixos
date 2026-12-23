{
  flake.modules.homeManager.firefoxProfile = {pkgs, ...}: {
    programs.firefox.profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;
      userChrome = ''
        .titlebar-spacer[type="pre-tabs"] {
          display: none !important;
        }
      '';
      search = {
        force = true;
        default = "Brave";
        engines = {
          "Brave" = {
            description = "Brave Search: private, independent, open";
            icon = "https://brave.com/static-assets/images/cropped-brave_appicon_release-32x32.png";
            updateInterval = 24 * 60 * 60 * 1000;
            urls = [
              {
                template = "https://search.brave.com/search?q={searchTerms}";
              }
            ];
          };
          "youtube" = {
            description = "Search videos in YouTube";
            icon = "https://www.youtube.com/s/desktop/fc8159e8/img/favicon_32x32.png";
            updateInterval = 24 * 60 * 60 * 1000;
            urls = [
              {
                template = "https://www.youtube.com/results?search_query={searchTerms}&page={startPage?}&utm_source=opensearch";
              }
            ];
          };
          "Amazon.es".metaData.hidden = true;
          "bing".metaData.hidden = true;
          "ebay".metaData.hidden = true;
          "ddg".metaData.hidden = true;
          "wikipedia".metaData.hidden = true;
        };
      };

      extensions = {
        packages = with pkgs.nur.repos.rycee.firefox-addons; [
          bitwarden
          ublock-origin
          enhanced-h264ify
          sponsorblock
          proton-pass
        ];
        force = true;
      };
      settings = {
        # UI
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        # UX
        "browser.warnOnQuit" = false;
        "browser.urlbar.trimURLs" = false;
        "browser.toolbars.bookmarks.visibility" = "never";
        "browser.tabs.firefox-view" = false;
        "browser.aboutConfig.showWarning" = false;
        "browser.disableResetPrompt" = true;
        "browser.eme.ui.enabled" = false; # hide DRM prompt
        "intl.accept_languages" = "es-ES, es, en-US, en";
        "general.autoScroll" = true;
        "general.smoothScroll" = true;
        "devtools.cache.disabled" = true;
        "browser.urlbar.groupLabels.enabled" = false;

        # New tab (things without a policy)
        "browser.newtabpage.activity-stream.feeds.telemetry" = false;
        "browser.newtabpage.activity-stream.telemetry" = false;

        # Privacy / hardening
        "browser.contentblocking.category" = "strict";
        "privacy.globalprivacycontrol.enabled" = true;
        "browser.cache.disk.enable" = false;
        "browser.safebrowsing.downloads.remote.enabled" = false; # only the Google download lookup
        "dom.private-attribution.submission.enabled" = false;
        "browser.tabs.crashReporting.sendReport" = false;
        "extensions.getAddons.showPane" = false;
        "extensions.autoDisableScopes" = 0;
        "extensions.getAddons.cache.enabled" = false;
        "browser.crashReports.unsubmittedCheck.enabled" = false;
        "browser.crashReports.unsubmittedCheck.autoSubmit2" = false;
      };
    };
  };
}
