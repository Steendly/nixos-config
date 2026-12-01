{ inputs, pkgs, config, ... }:

{
  imports = [
    inputs.nix-home-utils.homeModules.default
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

  nix-home-utils.patches.json.bravePreferences = {
    path = "${config.xdg.configHome}/BraveSoftware/Brave-Origin/Default/Preferences";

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
      browser.enable_spellchecking = true;
      spellcheck.dictionaries = [ "en-US" "en" "fr-FR" "fr"];

      # Enable Shields Aggressive option
      profile.content_settings.exceptions = {
        shieldsAds."*,*".setting = 2;
        trackers."*,*".setting = 2;

        cosmeticFilteringV2."*,*".setting = {
          cosmeticFilteringV2 = 1;
        };
      };
    };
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