{ config, pkgs, inputs, ... }:

{
  # Import de nix-mineral
  imports = [ inputs.nix-mineral.nixosModules.nix-mineral ];
  # ---------------------------------------------------------------------------
  # SERVICIOS DE SISTEMA
  # ---------------------------------------------------------------------------
  services.fwupd = {
    enable = true;
    extraRemotes = [ "lvfs-testing" ];
  };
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

  # -------------------------------------------------------------------------- 
  # Nix mineral: HARDENING (En alfa)
  # --------------------------------------------------------------------------
  nix-mineral = {
    enable = true;

    # Preset orientado a escritorio (ver detalle arriba).
    preset = [ "compatibility" ];

    settings = {
      # nix-mineral aleatoriza la MAC por conexión por defecto. Se desactiva
      # para mantener el comportamiento actual de NetworkManager (MAC estable,
      # misma identidad ante routers/redes corporativas y con filtro MAC).
      network.random-mac = false;
    };
  };

  # Arreglo para errores de shutdown ("Failed to Unmount /var/log, /var/lib").
  # Causa: journald corre hasta el final del apagado y no tiene dependencia
  # sobre var-log.mount (systemd#867), y /var/lib la sostienen procesos con
  # archivos abiertos mientras PID1 ya intenta el umount -> EBUSY visible.
  # Solución: LazyUnmount=yes en los propios mount units (drop-in) -> su
  # umount usa -l (detach), el job de parada termina con éxito y no se
  # imprime ningún error. Los datos están a salvo: son subvolúmenes del
  # mismo btrfs que /, que systemd-shutdown sincroniza y remonta read-only
  # antes del poweroff; el mount detached se libera solo cuando muere el
  # último proceso que lo usa.
  systemd.units = {
    "var-log.mount" = {
      overrideStrategy = "asDropin";
      text = ''
        [Mount]
        LazyUnmount=yes
      '';
    };
    "var-lib.mount" = {
      overrideStrategy = "asDropin";
      text = ''
        [Mount]
        LazyUnmount=yes
      '';
    };
    "var-tmp.mount" = {
      overrideStrategy = "asDropin";
      text = ''
        [Mount]
        LazyUnmount=yes
      '';
    };
  };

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
