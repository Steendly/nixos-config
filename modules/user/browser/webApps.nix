{ pkgs, config, ... }:
let
  fetchFavicon = {
    name,
    url,
    sha256,
  }:
  let
    sanitized = builtins.replaceStrings [" "] ["-"] name;
    domain = builtins.head (builtins.match "https://([^/]+).*" url);
    rawIcon = pkgs.fetchurl {
      url = "https://www.google.com/s2/favicons?domain=${domain}&sz=256";
      name = "${sanitized}-favicon.png";
      inherit sha256;
    };
  in
    rawIcon;

    mkWebApp = {
      name,
      url,
      sha256,
    }: 
    let
      iconPath = fetchFavicon {inherit name url sha256;};
    in 
    {
      inherit name;
      exec = "${config.programs.brave-origin.finalPackage}/bin/brave-origin --start-maximized --app=${url}";
      icon = "${iconPath}";
      terminal = false;
      type = "Application";
      categories = ["Network" "WebBrowser"];
    };

    webApps = [
      {
        name = "Github";
        url = "https://www.github.com";
        sha256 = "sha256-GoH7+/Co7+CoqaFvCVHmedu9oTH+AUoVAXYFYZmWjgY=";
      }
      
      {
        name = "Reddit";
        url = "https://www.reddit.com/";
        sha256 = "sha256-ZMVgcFjUBfyB0GaM9hxLDKNCaamBmZMjKBhqICBHKuU=";
      }
    ];
in
{
  xdg.desktopEntries = builtins.listToAttrs (map (app: {
      name = app.name;
      value = mkWebApp app;
    })
    webApps
  );
}