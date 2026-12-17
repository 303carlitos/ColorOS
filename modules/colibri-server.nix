{
  config,
  pkgs,
  inputs,
  lib,
  ...
}: {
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
