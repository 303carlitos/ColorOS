{ config, pkgs, inputs, lib, ... }:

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
    extras = {
      # odio la ia generativa que hace cosas de sistema desde el userspace
      tmpfiles.etc-nixos = true;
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
    KERNEL=="ntsync", MODE="0660"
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

  # ---------------------------------------------------------------------------
  # COLIBRI: servidor de modelos locales, accesible desde la red
  # ---------------------------------------------------------------------------
  # Expone dos puertos:
  #   - 8000  API compatible con OpenAI  (http://<ip>:8000/v1)
  #   - 8790  UI web                     (http://<ip>:8790)
  #
  # Seguridad: Colibri exige COLI_ALLOW_INSECURE_BIND=1 para bindear a
  # 0.0.0.0 sin COLI_API_KEY. La API queda SIN autenticación: cualquier
  # equipo de la LAN puede usar el modelo. Para protegerlo, define
  # COLI_API_KEY en el entorno del servicio y quita esta variable.

  networking.firewall.allowedTCPPorts = [
    8000 # API de Colibri (compatible OpenAI)
    8790 # UI web de Colibri
  ];

  systemd.services.colibri-web = {
    description = "Colibri AI - servidor de modelos locales (API + UI web)";
    documentation = ["https://github.com/JustVugg/colibri"];
    wantedBy = ["multi-user.target"];
    after = ["network-online.target"];
    wants = ["network-online.target"];

    environment = {
      COLI_ALLOW_INSECURE_BIND = "1";
      # COLI_API_KEY = "cambia-esto";
    };

    serviceConfig = {
      Type = "simple";
      User = "carlos";
      Group = "users";
      WorkingDirectory = "/home/carlos";
      ExecStart = lib.concatStringsSep " " [
        "${inputs.colibri.packages.x86_64-linux.colibri}/bin/coli"
        "web"
        "--model /home/carlos/colibri-models/qwen3-coder"
        "--host 0.0.0.0"
        "--port 8000"
        "--auto-tier"
        "--no-browser"
        "--allowed-host '*'"
      ];
      Restart = "on-failure";
      RestartSec = "10s";
      # El modelo tarda en cargar; no matar por arrancar lento
      TimeoutStartSec = "10min";
    };
  };
}
