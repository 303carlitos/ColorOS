{ config, pkgs, lib, ... }:

{
  # ---------------------------------------------------------------------------
  # FIX APAGADO: "[FAILED] Failed to Unmount /var/log" y "/var/tmp"
  # ---------------------------------------------------------------------------
  # Causa raíz (verificada en este sistema):
  #  - /var/log: systemd-journald.service no tiene dependencia sobre
  #    var-log.mount (flaw de upstream, systemd#867). Al apagar, PID1 detiene
  #    local-fs.target e intenta el umount mientras journald (que corre hasta
  #    el final) aún tiene /var/log/journal abierto -> EBUSY en cada apagado.
  #  - /var/tmp: los servicios con PrivateTmp=yes (fwupd, ollama, bluetooth...)
  #    montan /var/tmp en su namespace; si alguno tarda en morir, el umount
  #    también falla (systemd#4401).
  #
  # Solución: desmontaje LAZY de ambos puntos justo antes de que systemd
  # intente los umount normales (el stop de esta unidad corre antes que el de
  # los mounts por el orden inverso de After=). El mount unit detecta que el
  # punto de montaje desapareció y se desactiva sin job de parada -> sin error.
  #
  # Seguridad de datos: ambos son subvolúmenes del MISMO dispositivo btrfs que
  # /; journald y los servicios siguen escribiendo por fd al mount detachment
  # hasta que mueren, y systemd-shutdown hace sync + remount read-only de todo
  # el dispositivo antes del poweroff. No hay pérdida de datos ni de logs.
  systemd.services.shutdown-lazy-umount = {
    description = "Detach /var/log and /var/tmp lazily before shutdown umounts";
    wantedBy = [ "multi-user.target" ];
    before = [ "shutdown.target" ];
    after = [ "var-log.mount" "var-tmp.mount" ];
    unitConfig = {
      DefaultDependencies = "no";
      Conflicts = "shutdown.target";
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.coreutils}/bin/true";
      # '-' = ignorar código de salida (si ya está desmontado, no importa)
      ExecStop = "-${pkgs.util-linux}/bin/umount -l /var/log /var/tmp";
    };
  };
}
