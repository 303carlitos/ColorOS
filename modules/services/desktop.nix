{ pkgs, ... }:

{
  # Umbriel compositor with the Noctalia desktop shell.
  programs.umbriel = {
    enable = true;
  };

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    systemd.target = "umbriel-session.target";
    recommendedServices.enable = true;
  };
 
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

  # GPU Screen Recorder (siempre util)
  programs.gpu-screen-recorder = {
    enable = true;
  };

  # Llavero de sesión y agente de polkit para el escritorio
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;

  # Waydroid
  virtualisation.waydroid.enable = true;
  # Newer kernel versions may need
  virtualisation.waydroid.package = pkgs.waydroid-nftables;
}
