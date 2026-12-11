{
  description = "SnowflakeOS: NixOS + Hyprland + DankMaterialShell (Framework 13 - Intel 13th gen)";

  inputs = {
    # DMS y su greeter vienen como módulos nativos de nixpkgs (solo en unstable),
    # así que no hace falta ningún input extra.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Perfiles de hardware (aquí, el de tu Framework)
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    # Que nixos-hardware use el mismo nixpkgs que el sistema
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    # Google Antigravity
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Endurecimiento del sistema (nix-community/nix-mineral).
    # Usa el mismo nixpkgs (unstable) que el resto del sistema.
    nix-mineral = {
      url = "github:nix-community/nix-mineral";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, nixos-hardware, antigravity-nix, nix-mineral, ... }: {
    nixosConfigurations.framework = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./hardware-configuration.nix

        # Perfil oficial para Framework 13 con Intel Core de 13.ª gen (i5-1340P)
        nixos-hardware.nixosModules.framework-13th-gen-intel

        ./configuration.nix
      ];
    };
  };
}
