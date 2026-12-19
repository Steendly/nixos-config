{ ... }:

{
  imports = [
    ../../modules/user/dux
    ../../modules/user/browser/brave-origin.nix
  ];

  programs.brave-origin = {
    enable = true;

    settings = {
      preferences = {
        # Disable translate
        translate.enabled = false;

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

    webApps = {
      WhatsApp = {
        url = "https://web.whatsapp.com";
        iconPath = "whatsapp.png";
      };
    };

    extensions = [
      { id = "oboonakemofpalcgghocfoadofidjkkk"; } # KeepassXC
    ];
  };
}