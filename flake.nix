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

    # Endurecimiento del sistema (nix-community/nix-mineral).
    # Usa el mismo nixpkgs (unstable) que el resto del sistema.
    nix-mineral = {
      url = "github:nix-community/nix-mineral";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Colibri: servidor de modelos locales (GLM/Qwen) con API OpenAI + UI web.
    # Fijado a la etiqueta v2.4.0 (la versión instalada). Usa su propio
    # nixpkgs (26.05) fijado en su flake.lock: NO sigue al unstable del
    # sistema para que la compilación de los motores siga siendo reproducible.
    colibri.url = "github:JustVugg/colibri/v2.4.0";

    # Lanzaboote: arranque firmado para UEFI Secure Boot. Instala systemd-boot
    # pero arranca un stub UKI firmado que verifica el kernel/initrd de cada
    # generación, de modo que NO hay que re-firmar nada en cada rebuild.
    # Claves en /var/lib/sbctl (gestionadas con sbctl). Fijado a la release
    # estable v1.2.0.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, nixos-hardware, nix-mineral, lanzaboote, ... }: {
    nixosConfigurations.framework = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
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
