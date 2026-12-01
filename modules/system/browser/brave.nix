{ ... }:

{
  programs.chromium = {
    enable = true;

    extraOpts = {
      # Masquer le bouton d’accueil.
      ShowHomeButton = false;

      # Demander où enregistrer chaque téléchargement.
      PromptForDownloadLocation = true;

      # Restaurer la session précédente au démarrage.
      RestoreOnStartup = 1;

      # Exemple d’extension installée obligatoirement :
      # ExtensionInstallForcelist = [
      #   "identifiant-extension;https://clients2.google.com/service/update2/crx"
      # ];
    };
  };
}