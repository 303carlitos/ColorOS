{ config, pkgs, ... }:

{
  imports = [
    ./modules/boot.nix
    ./modules/services.nix
    ./modules/packages.nix
    ./modules/overlays.nix
    ./modules/users.nix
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
    options = "--delete-older-than 7d";
  };
  nixpkgs.config.allowUnfree = true; # Spotify, Discord, VS Code, firmware...
  # OpenClaw: nixpkgs lo marca "inseguro" porque un agente IA con acceso total
  # al sistema es intrínsecamente vulnerable a prompt injection. Se permite
  # a sabiendas (solo se ejecuta como usuario, nunca como root).
  nixpkgs.config.permittedInsecurePackages = [ "openclaw-2026.10.5" ];
  nix.extraOptions = ''
    !include /etc/nix/tokens.conf
  '';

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
