{
  description = "NixOS + Hyprland + Dux Modular Shell (Framework 13 - Intel 13th gen)";

  inputs = {
    dms = {
      url = "github:duxlabs-dev/dux-shell/v2.2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.8.0";

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Perfiles de hardware (aquí, el de tu Framework)
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    # Endurecimiento del sistema (nix-community/nix-mineral).
    nix-mineral = {
      url = "github:nix-community/nix-mineral";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Lanzaboote: arranque firmado para UEFI Secure Boot.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ dms, nix-flatpak, nixpkgs, nixos-hardware, nix-mineral, lanzaboote, ... }: {
    nixosConfigurations.framework = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        dms.nixosModules.dank-material-shell
        nix-flatpak.nixosModules.nix-flatpak
        ./hardware-configuration.nix

        # Perfil oficial para Framework 13 con Intel Core de 13.ª gen (i5-1340P)
        nixos-hardware.nixosModules.framework-13th-gen-intel

        # Arranque firmado (Secure Boot) vía lanzaboote
        lanzaboote.nixosModules.lanzaboote

        ./configuration.nix
      ];
    };
  };
}
