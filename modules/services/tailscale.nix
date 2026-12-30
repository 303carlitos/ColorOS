{ config, pkgs, ... }:

{
  # 1. Enable the service and the firewall
  services.tailscale.enable = true;
  networking.nftables.enable = true;
  networking.firewall = {
    enable = true;
    # Always allow traffic from your Tailscale network
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    # Allow the Tailscale UDP port through the firewall
    allowedUDPPorts = [ config.services.tailscale.port ];
  };

  # 2. Force tailscaled to use nftables (Critical for clean nftables-only systems)
  # This avoids the "iptables-compat" translation layer issues.
  systemd.services.tailscaled.serviceConfig.Environment = [ 
    "TS_DEBUG_FIREWALL_MODE=nftables" 
  ];

  # Minecraft server
  services.minecraft-server = {
    enable = true;
    eula = true;
    declarative = true;
    package = pkgs.minecraft-server;

    # 8 GB de RAM reservada desde el inicio
    jvmOpts = "-Xms8G -Xmx8G -XX:+UseG1GC";

    serverProperties = {
      server-port = 4586;
      gamemode = "survival";
      difficulty = "normal";
      max-players = 6;
      motd = "Servidor Casero NixOS";
      online-mode = false;
    };
  };

}
