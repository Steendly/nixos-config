{ pkgs, ... }:

{
  imports = [
    ../../modules/user/dux
    ../../modules/user/browser/brave-origin.nix
  ];

  programs.brave-origin = {
    enable = true;

    mandatorySettings.enable = true;

    # webApps = {
    #  WhatsApp = {
    #    url = "https://web.whatsapp.com";
    #    icon = ../../assets/icons/whatsapp.png;
    #  };
    # };

    extensions = [
      { id = "oboonakemofpalcgghocfoadofidjkkk"; } # KeepassXC
    ];
  };

  home.packages = with pkgs; [

  ];
}