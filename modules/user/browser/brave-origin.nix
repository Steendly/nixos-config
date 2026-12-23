{ inputs, config, lib, ... }:

let
  cfg = config.programs.brave-origin;

  configDir = "${config.xdg.configHome}/BraveSoftware/Brave-Origin";
  configLocalStateDir = "${configDir}/Local State";

  profilesPathList = lib.mapAttrsToList (name: profile: profile.path) cfg.profiles;
  webAppsPathList = lib.mapAttrsToList (name: webapp: webapp.path) cfg.webApps;

  defaultMandatorySettings = {
    preferences = {
      # Set Brave Search as default search engine
      default_search_provider_data.template_url_data = {
        id = "2";
        short_name = "Brave";
        keyword = ":br";
        prepopulate_id = 550;
        url = "https://search.brave.com/search?q={searchTerms}&source=desktop";
        suggestions_url = "https://search.brave.com/api/suggest?q={searchTerms}&rich=true&rich_verticals=true&source=desktop";
        favicon_url = "https://cdn.search.brave.com/serp/v3/_app/immutable/assets/favicon.CVXAaejQ.svg";
        input_encodings = [ "UTF-8" ];
        safe_for_autoreplace = true;
      };

      # Enable HTTPS only mode
      https_only_mode_enabled = true;

      # Disable JavaScript optimization
      profile.default_content_setting_values.javascript_optimizer = 2;

      # Disable non-proxied UDP IP Handling for WebRTC
      webrtc.ip_handling_policy = "disable_non_proxied_udp";

      # Disable Brave Translate
      translate.enabled = false;

      # Disable Password manager
      credentials_enable_service = false;
      credentials_enable_autosignin = false;
      profile.password_manager_leak_detection = false;

      # Disable Payments Autofill
      autofill.credit_card_enabled = false;
      autofill.payment_cvc_storage = false;
      payments.can_make_payment_enabled = false;

      # Disable Contact Info Autofill
      autofill.profile_enabled = false;

      # Disable Autofill in private windows
      brave.autofill_private_windows = false;

      # Hide Home Button
      browser.show_home_button = false;

      # Ask where to save downloaded files
      download.prompt_for_download = true;

      # Restore previous windows
      session.restore_on_startup = 1;

      # Languages and Spell checking
      intl.selected_languages = "en-US,en,fr-FR,fr";
      browser.enable_spellchecking = true;
      spellcheck.dictionaries = [ "en-US" "en" "fr-FR" "fr" ];
    };

    localState = {
      brave.shields = {
        # Disable Facebook logins and embedded posts
        fb_embed_default = false;

        # Disable X (previously Twitter) embedded tweets
        twitter_embed_default = false;
      };
    };
  };

  mergeWithMandatorySettings = settings: mandatorySettings:
    if cfg.mandatorySettings.enable then
      lib.recursiveUpdate settings mandatorySettings
    else
      settings;

  settings = {
    bravePreferences-Default-settings = {
      path = "${configDir}/Default/Preferences";
      options = mergeWithMandatorySettings cfg.settings.preferences cfg.mandatorySettings.preferences;
    };

    braveLocalState-settings = {
      path = configLocalStateDir;
      options = mergeWithMandatorySettings cfg.settings.localState cfg.mandatorySettings.localState;
    };
  };

  profilesSettings = lib.mapAttrs' (name: profile:
    lib.nameValuePair "bravePreferences-${name}-settings" {
      path = "${configDir}/${profile.path}/Preferences";
      options = mergeWithMandatorySettings profile.settings cfg.mandatorySettings.preferences;
    }
  ) cfg.profiles;

  profilesInformations = lib.mapAttrs' (name: profile:
    lib.nameValuePair "braveLocalState-${name}-informations" {
      path = configLocalStateDir;
      options = {
        profile.info_cache.${profile.path}.name = profile.displayName;
      };
    }
  ) cfg.profiles;

  webAppsSettings =
    if cfg.mandatorySettings.enable then
      lib.mapAttrs' (name: webapp:
        lib.nameValuePair "bravePreferences-WebApps-${name}" {
          path = "${configDir}/${webapp.path}/Preferences";
          options = cfg.mandatorySettings.preferences;
        }
      ) cfg.webApps
    else
      {};

  webAppsInformations = lib.mapAttrs' (name: webapp:
    lib.nameValuePair "braveLocalState-WebApps-${name}" {
      path = configLocalStateDir;
      options = {
        profile.info_cache.${webapp.path}.name = webapp.displayName;
      };
    }
  ) cfg.webApps;

  webAppsDesktopEntries = lib.mapAttrs' (name: webapp:
    lib.nameValuePair "brave-WebApps-${name}" {
      name = webapp.displayName;

      exec = lib.concatStringsSep " " [
        "${config.home.profileDirectory}/bin/brave-origin"
        "--profile-directory=${webapp.path}"
        "--start-maximized"
        "--app=${webapp.url}"
      ];

      icon = webapp.icon;

      terminal = false;
      type = "Application";
      categories = [ "Network" "WebBrowser" ];
    }
  ) cfg.webApps;
in
{
  imports = [
    inputs.nix-home-utils.homeModules.default
  ];

  options.programs.brave-origin = {
    settings = lib.mkOption {
      type = lib.types.submodule {
        options = {
          preferences = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            description = "Settings to apply to the default profile's Preferences file.";
            default = {};
          };

          localState = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            description = "Settings to apply to the Local State file.";
            default = {};
          };
        };
      };
    };

    mandatorySettings = lib.mkOption {
      type = lib.types.submodule {
        options = {
          enable = lib.mkEnableOption "defaultSettings";

          preferences = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            description = "Mandatory settings to apply to the Preferences file for all profiles.";
            default = defaultMandatorySettings.preferences;
          };

          localState = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            description = "Mandatory settings to apply to the Local State file.";
            default = defaultMandatorySettings.localState;
          };
        };
      };
    };

    profiles = lib.mkOption { 
      type = lib.types.attrsOf (lib.types.submodule ({name, ...}: { 
        options = { # https://nix.dev/tutorials/module-system/deep-dive.html#id31
          displayName = lib.mkOption {
            type = lib.types.str;
            description = "Display name of the profile.";
            default = name;
          };

          path = lib.mkOption {
            type = lib.types.str;
            description = "Relative path of the profile in the browser directory.";
            default = name;
          };

          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            description = "Settings to apply to the profile's Preferences file.";
            default = {};
          };
        };
      }));
    };

    webApps = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule ({name, ...}: {
        options = {
          url = lib.mkOption {
            type = lib.types.str;
            description = "Web app URL.";
          };

          displayName = lib.mkOption {
            type = lib.types.str;
            description = "Display name of the web app.";
            default = name;
          };

          path = lib.mkOption {
            type = lib.types.str;
            description = "Relative path of the web app in the browser directory.";
            default = name;
          };

          icon = lib.mkOption {
            type = lib.types.path;
            description = "Path to the web app icon file.";
          };
        };
      }));
    };
  };

  config = lib.mkIf cfg.enable {
    nix-home-utils.patches.json =
      settings //
      profilesSettings // 
      profilesInformations //
      webAppsSettings //
      webAppsInformations;
    
    xdg.desktopEntries = webAppsDesktopEntries;

    assertions = [
      {
        assertion = !(builtins.hasAttr "Default" cfg.profiles);
        message = "The profile name 'Default' is reserved!";
      }

      {
        assertion = builtins.all (name: builtins.match "^[a-zA-Z0-9_-]+$" name != null) (builtins.attrNames cfg.profiles);
        message = "The option 'profiles.<name>' must only contain alphanumeric characters, '_' or '-'!";
      }

      {
        assertion = builtins.all (name: builtins.match "^[a-zA-Z0-9_-]+$" name != null) (builtins.attrNames cfg.webApps);
        message = "The option 'webApps.<name>' must only contain alphanumeric characters, '_' or '-'!";
      }

      {
        assertion = !(builtins.elem "Default" profilesPathList);
        message = "The 'profiles.<name>.path' option cannot have 'Default' as its value!";
      }

      {
        assertion = !(builtins.elem "Default" webAppsPathList);
        message = "The 'webApps.<name>.path' option cannot have 'Default' as its value!";
      }

      {
        assertion = builtins.all (webapp: builtins.match "^[a-zA-Z0-9_-]+$" webapp != null) webAppsPathList;
        message = "The option 'webApps.<name>.path' must only contain alphanumeric characters, '_' or '-'!";
      }

      {
        assertion = builtins.all (profile: builtins.match "^[a-zA-Z0-9_-]+$" profile != null) profilesPathList;
        message = "The option 'profiles.<name>.path' must only contain alphanumeric characters, '_' or '-'!";
      }

      {
        assertion = lib.lists.allUnique profilesPathList;
        message = "Two profiles have the same value for the 'profiles.<name>.path' option!";
      }

      {
        assertion = lib.lists.allUnique webAppsPathList;
        message = "Two webApps have the same value for the 'webApps.<name>.path' option!";
      }

      {
        assertion = lib.lists.allUnique (profilesPathList ++ webAppsPathList);
        message = "A profile and a webApp share the same value for their options: 'profiles.<name>.path' and 'webApps.<name>.path'!";
      }
    ];
  };

  # nix eval --json .#nixosConfigurations.tester.config.home-manager.users.azcos.debugVar
  # options.debugVar = lib.mkOption {
  #  default = tester;
  # };
}
