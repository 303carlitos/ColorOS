{ config, pkgs, ... }:

{
  # ---------------------------------------------------------------------------
  # SERVICIOS DE SISTEMA
  # ---------------------------------------------------------------------------
  services.fwupd.enable = true;
  services.fprintd.enable = true;
  services.hardware.bolt.enable = true;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # power-profiles-daemon: el gestor recomendado para Intel 12ª/13ª gen.
  # NO activar TLP ni auto-cpufreq a la vez: se pisan.
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;

  services.fstrim.enable = true;
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };
  services.journald.settings.Journal.SystemMaxUse = "500M";

  # ---------------------------------------------------------------------------
  # ESCRITORIO: HYPRLAND + DANKMATERIALSHELL (DMS)
  # ---------------------------------------------------------------------------
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  programs.dux-shell.enable = true;

  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "hyprland";
    configHome = "/home/carlos";
  };
  services.displayManager.defaultSession = "hyprland";

  programs.dux-search.enable = true;

  # Desbloqueo del llavero desde el greeter + agente de polkit de DMS
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;

  qt = {
    enable = true;
  };

  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  programs.dconf.enable = true;
  services.gvfs.enable = true;

  # Grabación estilo ShadowPlay
  programs.gpu-screen-recorder = {
    enable = true;
    ui.enable = true;
  };
  
  # Shell de fish
  programs.fish.enable = true;

  # Ollama y Hermes
  services.ollama.enable = true;

  # ---------------------------------------------------------------------------
  # WINE: UDEV (ntsync), GAMEMODE Y BINFMT
  # ---------------------------------------------------------------------------
  services.udev.extraRules = ''
    KERNEL=="ntsync", MODE="0666"
  '';

  programs.gamemode = {
    enable = true;
    enableRenice = true;
  };

  # Ejecutar .exe directamente con Wine Staging
  boot.binfmt.registrations.wine = {
    recognitionType = "magic";
    magicOrExtension = "MZ";
    interpreter = "${pkgs.wineWow64Packages.stagingFull}/bin/wine";
  };
}
