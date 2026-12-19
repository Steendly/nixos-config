{ inputs, config, lib, pkgs, ... }:

let
  cfg = config.programs.brave-origin;

  configDir = "${config.xdg.configHome}/BraveSoftware/Brave-Origin";
  configPreferencesDir = "${configDir}/Default/Preferences";
  configLocalStateDir = "${configDir}/Local State";

  iconDir = ../../../assets/icons;

  profilesPathList = lib.mapAttrsToList (name: profile: profile.path) cfg.profiles;
  webAppsPathList = lib.mapAttrsToList (name: webapp: webapp.path) cfg.webApps;

  # For later use...
  fetchFavicon = name: url: sha256:
    let
      domain = builtins.elemAt (
        builtins.match
          "https://([[:alnum:]-]+\\.)*([[:alnum:]-]+\\.[[:alnum:]-]+)(/.*)?"
          url
      ) 1;
    in
    pkgs.fetchurl {
      url = "https://www.google.com/s2/favicons?domain=${domain}&sz=256";
      name = "${name}-favicon.png";
      inherit sha256;
    };

  settings = {
    bravePreferences-Default-settings = {
      path = configPreferencesDir;
      options = cfg.settings.preferences;
    };

    braveLocalState-settings = {
      path = configLocalStateDir;
      options = cfg.settings.localState;
    };
  };

  profilesSettings = lib.mapAttrs' (name: profile:
    lib.nameValuePair "bravePreferences-${name}-settings" {
      path = configPreferencesDir;
      options = profile.settings;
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
      exec = ''"${config.home.profileDirectory}/bin/brave-origin" --profile-directory=${webapp.path} --start-maximized --app="${webapp.url}"'';
      icon = "${iconDir}/${webapp.iconPath}";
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
            default = {};
          };

          localState = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = {};
          };
        };
      };
    };

    profiles = lib.mkOption { 
      type = lib.types.attrsOf (lib.types.submodule ({name, ...}: { 
        options = { # https://nix.dev/tutorials/module-system/deep-dive.html#id31
          displayName = lib.mkOption {
            type = lib.types.str;
            default = name;
          };

          path = lib.mkOption {
            type = lib.types.str;
            default = name;
          };

          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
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
            description = "Web application URL.";
          };

          displayName = lib.mkOption {
            type = lib.types.str;
            default = name;
          };

          path = lib.mkOption {
            type = lib.types.str;
            default = name;
          };

          iconPath = lib.mkOption {
            type = lib.types.str;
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
      webAppsInformations;
    
    xdg.desktopEntries = webAppsDesktopEntries;

    assertions = [
      {
        assertion = !(builtins.elem "Default" profilesPathList);
        message = "A profile cannot have 'Default' as the value for the option 'profiles.<name>.path'!";
      }

      {
        assertion = !(builtins.elem "Default" webAppsPathList);
        message = "A webApp cannot have 'Default' as the value for the option 'webApps.<name>.path'!";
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
  #  default = profilesPathList;
  # };
}
