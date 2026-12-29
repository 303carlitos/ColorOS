{ pkgs, ... }:

{
  # Classic Hyprland session with Dux Modular Shell.
  programs.hyprland = {
    enable = true;
    withUWSM = false;
  };

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
    systemd.target = "graphical-session.target";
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
