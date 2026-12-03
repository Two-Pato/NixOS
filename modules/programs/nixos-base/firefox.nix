{
  flake.homeModules.nixos-base = { config, lib, osConfig, ... }: {
    programs.firefox = {
      enable = true;

      configPath = "${config.xdg.configHome}/mozilla/firefox";

      policies = {
        AIControls.Default = {
          Locked = true;
          Value = "blocked";
        };
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;
        DisableFirefoxAccounts = true;
        DisableFirefoxStudies = true;
        DisableTelemetry = true;
        DontCheckDefaultBrowser = true;
        PasswordManagerEnabled = false;

        ExtensionSettings = lib.mkMerge [
          {
            "uBlock0@raymondhill.net" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
              installation_mode = "force_installed";
            };
            "{f558e0b7-ded4-4803-a06f-3dcc5a8cc37e}" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/easy-speed-dial/latest.xpi";
              installation_mode = "force_installed";
            };
          }
          (lib.optionalAttrs (osConfig.networking.hostName == "mihari") {
            "78272b6fa58f4a1abaac99321d503a20@proton.me" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi";
              installation_mode = "force_installed";
            };
            "jid1-xUfzOsOFlzSOXg@jetpack" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/reddit-enhancement-suite/latest.xpi";
              installation_mode = "force_installed";
            };
            "{f8e12521-acde-4a17-9f1f-c10a32d053e2}" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/file/3423739/save_all_tab_urls-0.1.4.xpi";
              installation_mode = "force_installed";
            };
          })
        ];
      };

      profiles.default = {
        id = 0;
        isDefault = true;
        name = "default";

        bookmarks.force = true;
        bookmarks.settings =
          [
            {
              name = "Google";
              url = "https://www.google.com/";
            }
            {
              name = "YouTube";
              url = "https://www.youtube.com/";
            }
          ]
          ++ lib.optionals (osConfig.networking.hostName == "mihari") [
            {
              name = "Claude";
              url = "https://claude.ai/";
            }
            {
              name = "GitHub";
              url = "https://github.com/";
            }
            {
              name = "Convert Case";
              url = "https://convertcase.net/";
            }
            {
              name = "Kavita";
              url = "https://kavita.nexuinque.de/home/";
            }
            {
              name = "Proxmox";
              url = "https://proxmox.nexuinque.de/";
            }
            {
              name = "Reddit";
              url = "https://www.reddit.com/";
            }
            {
              name = "Jellyfin";
              url = "https://jellyfin.nexuinque.de/";
            }
            {
              name = "ComfyUI";
              url = "https://comfyui.nexuinque.de/";
            }
            {
              name = "Stirling PDF";
              url = "https://stirling.nexuinque.de/";
            }
            {
              name = "MyNixOS";
              url = "https://mynixos.com/";
            }
            {
              name = "Proton Mail";
              url = "https://account.proton.me/mail/";
            }
            {
              name = "SimpleLogin";
              url = "https://app.simplelogin.io/dashboard/";
            }
            {
              name = "Media";
              bookmarks = [
                {
                  name = "The Movie Database";
                  url = "https://www.themoviedb.org/";
                }
                {
                  name = "Civitai";
                  url = "https://civitai.red/";
                }
                {
                  name = "JLearn";
                  url = "https://jlearn.net/";
                }
              ];
            }
          ]
          ++ lib.optionals (osConfig.networking.hostName == "mahiro") [
            {
              name = "ProtonDB";
              url = "https://www.protondb.com/";
            }
            {
              name = "SteamGridDB";
              url = "https://www.steamgriddb.com/";
            }
            {
              name = "Visual Novel Database";
              url = "https://vndb.org/";
            }
          ];

        settings = {
          # Fonts and zoom
          "font.default.x-western" = "serif";
          "font.name.serif.x-western" = "Noto Serif";
          "toolkit.zoomManager.zoomValues" = ".25,.5,.75,1,1.25,1.5,1.75,2";

          # Startup and tabs
          "browser.startup.page" = 3;
          "browser.tabs.closeWindowWithLastTab" = false;
          "browser.toolbars.bookmarks.visibility" = "never";

          # Suggestions and recommendations
          "browser.search.suggest.enabled" = false;
          "browser.urlbar.suggest.engines" = false;
          "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
          "browser.urlbar.suggest.quicksuggest.sponsored" = false;
          "extensions.htmlaboutaddons.discover.enabled" = false;
          "extensions.htmlaboutaddons.recommendations.enabled" = false;

          # Translations
          "browser.translations.automaticallyPopup" = false;
          "browser.translations.enable" = false;

          # Machine learning
          "browser.ml.chat.enabled" = false;
          "browser.ml.enabled" = false;
          "browser.ml.linkPreview.enabled" = false;

          # Annoyances
          "browser.aboutConfig.showWarning" = false;
          "browser.newtabpage.activity-stream.showSponsored" = false;
          "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
          "browser.uitour.enabled" = false;

          # Toolbar layout
          "browser.uiCustomization.state" = ''{
            "placements": {
              "widget-overflow-fixed-list": [],
              "unified-extensions-area": [
                "_f8e12521-acde-4a17-9f1f-c10a32d053e2_-browser-action"
              ],
              "nav-bar": [
                "back-button",
                "forward-button",
                "stop-reload-button",
                "home-button",
                "vertical-spacer",
                "customizableui-special-spring1",
                "urlbar-container",
                "customizableui-special-spring2",
                "bookmarks-menu-button",
                "history-panelmenu",
                "downloads-button",
                "unified-extensions-button",
                "ublock0_raymondhill_net-browser-action"
                ${lib.strings.optionalString (osConfig.networking.hostName == "mihari") ", \"78272b6fa58f4a1abaac99321d503a20_proton_me-browser-action\""}
              ],
              "toolbar-menubar": [
                "menubar-items"
              ],
              "TabsToolbar": [
                "firefox-view-button",
                "tabbrowser-tabs",
                "new-tab-button",
                "alltabs-button"
              ],
              "vertical-tabs": [],
              "PersonalToolbar": [
                "import-button",
                "personal-bookmarks"
              ]
            },
            "seen": [
              "developer-button",
              "ublock0_raymondhill_net-browser-action",
              "_f8e12521-acde-4a17-9f1f-c10a32d053e2_-browser-action",
              ${lib.strings.optionalString (osConfig.networking.hostName == "mihari") "\"78272b6fa58f4a1abaac99321d503a20_proton_me-browser-action\","}
              "screenshot-button"
            ],
            "dirtyAreaCache": [
              "nav-bar",
              "vertical-tabs",
              "PersonalToolbar",
              "toolbar-menubar",
              "TabsToolbar",
              "unified-extensions-area"
            ],
            "currentVersion": 22,
            "newElementCount": 3
          }'';
        };
      };
    };
  };
}
