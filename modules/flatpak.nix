{ ... }:

{
  services.flatpak = {
    enable = true;

    # Sober se instala de forma declarativa desde Flathub con nix-flatpak.
    packages = [
      "org.vinegarhq.Sober"
    ];
  };
}
