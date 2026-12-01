{ pkgs, ... }:

{
  programs.chromium = {
    enable = true;
    package = pkgs.brave-origin;

    commandLineArgs = [
      "--force-dark-mode"
    ];

    extensions = [
      { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; }
    ];
  };
}