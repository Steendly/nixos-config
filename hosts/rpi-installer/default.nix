{ inputs, modulesPath, lib, ... }:

{
  imports = [
    # modulesPath fourni automatiquement le path des modules de NixOS
    "${modulesPath}/installer/sd-card/sd-image-aarch64.nix"
    
    inputs.nixos-hardware.nixosModules.raspberry-pi-4
  ];

  nixpkgs.hostPlatform = "aarch64-linux";

  networking.hostName = "nixos-pi";

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      (lib.strings.trim (builtins.readFile ./py.pub))
    ];
  };

  security.sudo.wheelNeedsPassword = false;
  system.stateVersion = "26.11";
}
