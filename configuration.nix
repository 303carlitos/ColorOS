{ config, pkgs, ... }:

{
  imports = [
    ./modules/boot.nix
    ./modules/packages.nix
    ./modules/overlays.nix
    ./modules/users.nix
    ./modules/services/desktop.nix
    ./modules/services/firmware.nix
    ./modules/services/flatpak.nix
    ./modules/services/mineral.nix
    ./modules/services/wine.nix
    ./modules/services/tailscale.nix
  ];

  # ---------------------------------------------------------------------------
  # NIX (Gestor de Paquetes)
  # ---------------------------------------------------------------------------
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;
  nix.settings.sandbox = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 8d";
  };
  nixpkgs.config.allowUnfree = true; # Spotify, Discord, VS Code, firmware...

  # ---------------------------------------------------------------------------
  # RED, IDIOMA, HORA Y TECLADO
  # ---------------------------------------------------------------------------
  networking.hostName = "framework";
  networking.networkmanager.enable = true;
  networking.nftables.enable = true;
  networking.networkmanager.wifi.powersave = true;
  time.timeZone = "America/Bogota";
  i18n.defaultLocale = "es_ES.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_ES.UTF-8";
    LC_IDENTIFICATION = "es_ES.UTF-8";
    LC_MEASUREMENT = "es_ES.UTF-8";
    LC_MONETARY = "es_ES.UTF-8";
    LC_NAME = "es_ES.UTF-8";
    LC_NUMERIC = "es_ES.UTF-8";
    LC_PAPER = "es_ES.UTF-8";
    LC_TELEPHONE = "es_ES.UTF-8";
    LC_TIME = "es_ES.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "altgr-intl";
  };
  console.useXkbConfig = true;

  system.stateVersion = "27.05";

}
