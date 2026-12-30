{ pkgs, ... }:

{
  # QT
  qt = {
  enabled = true;
  }

  # Cinnamon
  services.xserver.enable = true;
  services.xserver.desktopManager.cinnamon.enable = true;  
  services.xserver.displayManager.lightdm = {
    enable = true;
    greeters.slick = {
      enable = true;
      theme.name = "Mint-Y-Dark-Aqua";
      iconTheme.name = "Mint-Y-Aqua";
    };
  };
  
  # Llavero de sesión y agente de polkit para el escritorio
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;

  # Ollama (mi ia local favorita)
  services.ollama.enable = true;
}
