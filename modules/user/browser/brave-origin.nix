{ inputs, config, lib, pkgs, ... }:

let
  cfg = config.programs.brave-origin;
  configDir = "${config.xdg.configHome}/BraveSoftware/Brave-Origin";

  settings = {
    bravePreferences-Default-settings = {
      path = "${configDir}/Default/Preferences";
      options = cfg.settings.preferences;
    };

    braveLocalState-settings = {
      path = "${configDir}/Local State";
      options = cfg.settings.localState;
    };
  };

  profilesSettings = lib.mapAttrs' (name: profile:
    lib.nameValuePair "bravePreferences-${name}-settings" {
      path = "${configDir}/${profile.path}/Preferences";
      options = profile.settings;
    }
  ) (
    lib.filterAttrs (name: profile: profile.path != "Default") 
    cfg.profiles
  );

  profilesInformations = lib.mapAttrs' (name: profile:
    lib.nameValuePair "braveLocalState-${name}-informations" {
      path = "${configDir}/Local State";
      options = {
        profile.info_cache.${profile.path}.name = profile.displayName;
      };
    }
  ) (
    lib.filterAttrs (name: profile: profile.path != "Default") 
    cfg.profiles
  );
in
{
  imports = [
    inputs.nix-home-utils.homeModules.default
  ];

  options.programs.brave-origin = {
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
  };

  config = lib.mkIf cfg.enable {
    nix-home-utils.patches.json = 
      profilesSettings // 
      profilesInformations //
      settings;
  };
}
