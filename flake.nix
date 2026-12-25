{
  description = "lukger-home server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    disko = {
      url = "github:nix-community/disko/v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, disko, ... }: {
    nixosConfigurations.lukger-home = nixpkgs.lib.nixosSystem {
      modules = [
        disko.nixosModules.disko
        ./configuration.nix
        ./disk.nix
        ./hardware-configuration.nix
        ./modules/local-services.nix
        ./services/jellyfin.nix
        ./services/prowlarr.nix
        ./services/radarr.nix
        ./services/sabnzbd.nix
        ./services/seerr.nix
        ./services/sonarr.nix
      ];
    };
  };
}
