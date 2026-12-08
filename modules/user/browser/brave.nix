{ inputs, pkgs, config, lib, ... }:

let
  mkBraveProfileSettings = profile: {
    nix-home-utils.patches.json."bravePreferences-${profile}" = {
      path = "${config.xdg.configHome}/BraveSoftware/Brave-Origin/${profile}/Preferences";

      options = {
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
        browser.enable_spellchecking = false;
        spellcheck.dictionaries = [ "en-US" "en" "fr-FR" "fr" ];

        #  FIXME: impossible d'activer cette option, à corriger !
        #  Enable Shields Aggressive option
        #  profile.content_settings.exceptions = {
        #    shieldsAds."*,*".setting = 2;
        #    trackers."*,*".setting = 2;
        #    cosmeticFilteringV2."*,*".setting = {
        #      cosmeticFilteringV2 = 1;
        #    };
        #  };
      };
    };
  };

  mkBraveProfileInformations = profile: {
    nix-home-utils.patches.json."braveLocalState-${profile}" = {
      path = "${config.xdg.configHome}/BraveSoftware/Brave-Origin/Local State";

      options = {
        profile.info_cache.${profile}.name = "${profile}";
      };
    };
  };

  mkBraveProfile = profile: {
    imports = [
      (mkBraveProfileSettings profile)
      (mkBraveProfileInformations profile)
    ];

    home.packages = lib.optional (profile != "Default") (
      pkgs.writeShellScriptBin "brave-origin-${profile}" ''
        exec ${config.programs.brave-origin.finalPackage}/bin/brave-origin --profile-directory=${lib.escapeShellArg profile} "$@"
      ''
    );
  };

  fetchFavicon = { name, url, sha256 }:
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

  mkWebApp = { name, url, sha256 ? "", iconPath ? ""}:
    let
      sanitized = builtins.replaceStrings [ " " ] [ "-" ] name;

    icon =
      if iconPath != "" then
        iconPath
      else
        fetchFavicon {
          name = sanitized;
          inherit url sha256;
        };
    in
    {
      imports = [
        (mkBraveProfile sanitized)
      ];

      xdg.desktopEntries."brave-webapp-${sanitized}" = {
        inherit name;

        # RAJOUTER LE BON PROFIL !!!
        exec = ''"${config.home.profileDirectory}/bin/brave-origin-${sanitized}" --start-maximized --app="${url}"'';

        icon = "${icon}";
        terminal = false;
        type = "Application";
        categories = [ "Network" "WebBrowser" ];
      };
    };
in
{
  imports = [
    inputs.nix-home-utils.homeModules.default

    (mkBraveProfile "Default")

    (mkWebApp {
      name = "WhatsApp";
      url = "https://web.whatsapp.com";
      iconPath = ../../../assets/icons/whatsapp.png;
    })
  ];

  programs.brave-origin = {
    enable = true;

    commandLineArgs = [
      "--force-dark-mode"
    ];

    extensions = [
      { id = "oboonakemofpalcgghocfoadofidjkkk"; } # KeepassXC
    ];
  };

  nix-home-utils.patches.json.braveLocalState = {
    path = "${config.xdg.configHome}/BraveSoftware/Brave-Origin/Local State";

    options.brave.shields = {
      # Disable Facebook logins and embedded posts
      fb_embed_default = false;

      # Disable X (previously Twitter) embedded tweets
      twitter_embed_default = false;
    };
  };
}