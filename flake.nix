{
  description = "NixOS configuration";

  nixConfig = {
    extra-substituters = [
      "https://nix-cache.duxlabs.dev"
      "https://nix-community.cachix.org"
    ];

    extra-trusted-public-keys = [
      "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dsearch = {
      url = "github:duxlabs-dev/dux-search";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dcalendar = {
      url = "github:duxlabs-dev/dux-calendar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dfiles = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    nix-home-utils = {
      url = "github:JakeHPark/nix-home-utils";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = {self, nixpkgs, ... }@inputs:
    let
      mkHost = hostname:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs hostname;
          };

          modules = [
            ./hosts/${hostname}
          ];
        };
    in
    {
      nixosConfigurations = {
        tester = mkHost "tester";
        rpi-installer = mkHost "rpi-installer";
      };

      # nix build -L --max-jobs auto --cores 0 .#images.rpi-installer
      # ls -lh result/sd-image/
      images.rpi-installer = self.nixosConfigurations.rpi-installer.config.system.build.sdImage;
    };
}