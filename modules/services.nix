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

  # ---------------------------------------------------------------------------
  # SECURE BOOT: SBCTL
  # ---------------------------------------------------------------------------
  # Gestor de claves y firma para UEFI Secure Boot (reemplaza a sbsigntool a mano).
  # Primer uso, UNA sola vez (desde el sistema instalado, con Secure Boot en Setup Mode):
  #   sudo sbctl create-keys
  #   sudo sbctl enroll-keys -m        # -m incluye las claves de Microsoft
  #                                    # (evita romper el firmware/oprom y Windows)
  # A partir de ahí, el activation script de abajo re-firma en cada switch.
  environment.systemPackages = [ pkgs.sbctl ];

  # Firma automática tras cada nixos-rebuild switch: sbctl solo firma lo que
  # falta o quedó sin firma (nueva generación del kernel/initrd, systemd-boot,
  # fwupd, etc.). Si todavía no existen claves en /var/lib/sbctl, no hace nada.
  system.activationScripts.sbctl-sign = pkgs.lib.stringAfter [ "etc" ] ''
    if [ -d /var/lib/sbctl/keys ]; then
      ${pkgs.sbctl}/bin/sbctl sign-all || true
    fi
  '';
  # NOTA: la alternativa integrada es boot.lanzaboote, que firma generaciones
  # nuevas sin tocar /nix/store. Si algún día se cambia a lanzaboote, quitar
  # este activation script y usar pkiBundle = "/var/lib/sbctl".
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

  # Arreglo para errores de shutdown
  systemd.services.shutdown-lazy-umount = {
    description = "Detach /var/log and /var/lib lazily before shutdown umounts";
    wantedBy = [ "multi-user.target" ];
    before = [ "shutdown.target" ];
    after = [ "var-log.mount" "var-lib.mount" ];
    unitConfig = {
      DefaultDependencies = "no";
      Conflicts = "shutdown.target";
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.coreutils}/bin/true";
      # '-' = ignorar código de salida (si ya está desmontado, no importa)
      ExecStop = "-${pkgs.util-linux}/bin/umount -l /var/log /var/lib";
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
