{ ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = false;
  };

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
    systemd.target = "graphical-session.target";
  };

  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;

  services.ollama.enable = true;
}
