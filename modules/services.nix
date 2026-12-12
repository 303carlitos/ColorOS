{ config, pkgs, lib, inputs, ... }:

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
  # ---------------------------------------------------------------------------
  # ARREGLO DEFINITIVO APAGADO: "[FAILED] Failed unmounting /var/lib|/var/log"
  # ---------------------------------------------------------------------------
  # Causa raíz (diagnosticada con captura de consola /dev/vcs + /proc/1/mountinfo):
  # los bind mounts de subvolúmenes con `x-initrd.mount` (/etc, /var, /var/lib,
  # /var/log) los monta el initrd en /sysroot Y LUEGO PID1 vuelve a montar
  # /var/lib encima -> montaje APILADO DOBLE (verificado en /proc/1/mountinfo).
  # Al apagar, el umount del job solo quita una instancia, la otra deja el
  # punto montado y el job falla con "[FAILED] Failed unmounting".
  # En stage-1 de NixOS nada necesita estos montajes (no hay LUKS; el journal
  # persistente se rellena después vía systemd-journal-flush, flujo estándar),
  # así que se eliminan de x-initrd: PID1 los monta una única vez y el
  # desmontaje queda limpio.
  fileSystems = {
    "/etc".options = lib.mkForce [ "bind" "nodev" "nosuid" ];
    "/var".options = lib.mkForce [ "bind" "nodev" "noexec" "nosuid" ];
    "/var/lib".options = lib.mkForce [ "bind" "exec" "nodev" "nosuid" ];
    "/var/log".options = lib.mkForce [ "bind" "nodev" "noexec" "nosuid" ];
  };

  # Cinturón y tirantes: LazyUnmount en los mounts para que ningún proceso
  # (p.ej. journald, que vive hasta el final — systemd#867) provoque un
  # EBUSY visible en el último instante del apagado.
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
  # DEBUG TEMPORAL: capturador de consola para diagnosticar los [FAILED] de
  # var-{log,lib}.mount al apagar. Toma instantáneas de /dev/vcs* cada 50 ms
  # y guarda solo los cambios en /console-cap.log (subvol raíz, nunca se
  # desmonta). DefaultDependencies=no para que systemd no lo pare durante el
  # apagado; muere con el SIGTERM/SIGKILL final de systemd-shutdown, después
  # de los jobs de desmontaje. ELIMINAR cuando se resuelva el diagnóstico.
  # ---------------------------------------------------------------------------
  systemd.services.console-cap = {
    description = "Temporary console text capturer (shutdown debug)";
    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];
    unitConfig.DefaultDependencies = "no";
    serviceConfig = {
      Type = "simple";
      Restart = "always";
      ExecStart = pkgs.writeShellScript "console-cap" ''
        export PATH=/run/current-system/sw/bin
        log=/console-cap.log
        # limitar tamaño: conserva solo el último tramo
        if [ "$(stat -c %s $log 2>/dev/null || echo 0)" -gt 5242880 ]; then
          tail -c 1048576 $log > $log.tmp && mv $log.tmp $log
        fi
        { echo "##### BOOT $(cat /proc/sys/kernel/random/boot_id) $(date +%F_%T) #####"; } >> $log
        declare -A prev
        while :; do
          for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
            [ -e /dev/vcs$i ] || continue
            cur=$(dd if=/dev/vcs$i bs=4096 count=128 2>/dev/null | tr -d '\000')
            h=$(printf '%s' "$cur" | md5sum | cut -d" " -f1)
            if [ "''${prev[$i]:-}" != "$h" ]; then
              prev[$i]=$h
              { echo "=== vcs$i t=$(date +%H:%M:%S.%3N) ==="; printf '%s\n' "$cur"; } >> $log
            fi
          done
          sleep 0.05
        done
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
