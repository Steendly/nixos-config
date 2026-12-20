{ pkgs, ... }:

{
  imports = [
    ../../modules/user/dux
    ../../modules/user/browser/brave-origin.nix
  ];

  programs.brave-origin = {
    enable = false;

    mandatorySettings.enable = true;

    webApps = {
      WhatsApp = {
        url = "https://web.whatsapp.com";
        icon = "whatsapp.png";
      };
    };

    extensions = [
      { id = "oboonakemofpalcgghocfoadofidjkkk"; } # KeepassXC
    ];
  };

  home.packages = with pkgs; [

  ];
}