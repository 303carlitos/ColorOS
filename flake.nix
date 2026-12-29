{
  description = "SnowflakeOS: NixOS + Umbriel + Dux Modular Shell (Dell OptiPlex 3050 - Intel)";

  inputs = {
    umbriel.url = "github:noctalia-dev/umbriel/v1.1.0";

    dms = {
      url = "github:duxlabs-dev/dux-shell/v2.2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak/?ref=v0.8.0";
    };

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Perfiles de hardware.
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    # Que nixos-hardware use el mismo nixpkgs que el sistema
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    # Endurecimiento del sistema (nix-community/nix-mineral).
    # Usa el mismo nixpkgs (unstable) que el resto del sistema.
    nix-mineral = {
      url = "github:nix-community/nix-mineral";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Lanzaboote: arranque firmado para UEFI Secure Boot. Instala systemd-boot
    # pero arranca un stub UKI firmado que verifica el kernel/initrd de cada
    # generación, de modo que NO hay que re-firmar nada en cada rebuild.
    # Claves en /var/lib/sbctl (gestionadas con sbctl, ver modules/boot.nix).
    # Fijado a la release estable v1.2.0.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ umbriel, dms, nix-flatpak, self, nixpkgs, nixos-hardware, nix-mineral, lanzaboote, ... }: {
    nixosConfigurations.optiplex3050 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        umbriel.nixosModules.default
        dms.nixosModules.dank-material-shell
        nix-flatpak.nixosModules.nix-flatpak
        ./hardware-configuration.nix

        # Perfil genérico para CPU Intel; funciona con las generaciones del OptiPlex 3050.
        nixos-hardware.nixosModules.common-cpu-intel

        # Arranque firmado (Secure Boot) vía lanzaboote
        lanzaboote.nixosModules.lanzaboote

        ./configuration.nix
      ];
    };
  };
}
