{ inputs, ... }:

{
  # --------------------------------------------------------------------->
  # Nix mineral: HARDENING (En alfa), Sin LUKS (Es Innecesario en mi caso)
  # --------------------------------------------------------------------->
   imports = [ inputs.nix-mineral.nixosModules.nix-mineral ];
   nix-mineral = {
    enable = true;

    # Preset orientado a escritorio (ver detalle arriba).
    preset = [ "compatibility" ];

    settings = {
      # nix-mineral aleatoriza la MAC por conexión por defecto. Se desact>
      # para mantener el comportamiento actual de NetworkManager (MAC est>
      # misma identidad ante routers/redes corporativas y con filtro MAC).
      network.random-mac = false;
    };
    extras = {
      # No ocultar /etc/nixos: el instalador y ryoku update necesitan lee>
      tmpfiles.etc-nixos = false;
    };
  };
}
