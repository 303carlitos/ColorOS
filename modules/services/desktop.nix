{ lib, pkgs, ... }:

{
  # Hyprland
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };
 
  # El materializador de Hyperion invoca bash explícitamente, pero el PATH
  # restringido de este servicio no lo incluye de forma predeterminada.
  systemd.user.services.ryoku-materialize.path = [ pkgs.bash ];
 
  # Qt (normal)
  qt = {
    enable = true;
  };

  # Variables de entorno
  environment.sessionVariables = {
    QT_QPA_PLATFORMTHEME = "qt6ct";
    NIXOS_OZONE_WL = "1";
  };

  # Servicios necesarios
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  programs.dconf.enable = true;
  services.gvfs.enable = true;

  # Ryoku
  programs.ryoku = {
    enable = true;
    defaultCompositor = "hyprland";
    browser = null;
    shell = "fish";
    oniHelper.enable = true;

    # Ryotunes es inutil
    apps = {
      ryomanager.enable = true;
      ryoni.enable = true;
      ryoport.enable = true;
    };

    # Todas las apps ayudan a evitar errores (no hay ninguna innesesaria
    optionalApps = [
      "prompt"
      "bash-edit"
      "fastfetch"
      "cli-tools"
      "git-tools"
      "pavucontrol"
      "songrec"
      "openrgb"
      "upscale"
      "localsend"
      "gamescope"
      "gamemode"
      "mangohud"
      "vm"
      "flatpak"
      "go"
      "pytools"
      "mise"
    ];
  };
  

  # GPU Screen Recorder (siempre util)
  programs.gpu-screen-recorder = {
    enable = true;
    ui.enable = true;
  };

  # Llavero de sesión y agente de polkit para el escritorio
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;

  # Ollama (mi ia local favorita)
  services.ollama.enable = true;
  # No iniciar el servidor en cada arranque: libera memoria para el escritorio
  # y Sober. Se puede iniciar bajo demanda con systemctl start ollama.service.
  systemd.services.ollama.wantedBy = lib.mkForce [ ];

  # Waydroid
  virtualisation.waydroid.enable = true;
  # Newer kernel versions may need
  virtualisation.waydroid.package = pkgs.waydroid-nftables;
}
