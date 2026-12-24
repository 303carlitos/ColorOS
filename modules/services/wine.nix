{ pkgs, ... }:

{
  services.udev.extraRules = ''
    KERNEL=="ntsync", GROUP="ntsync", MODE="0660"
  '';

  programs.gamemode = {
    enable = true;
    enableRenice = true;
  };

  # Ejecutar .exe directamente con Wine Staging
  boot.binfmt.registrations.wine = {
    recognitionType = "magic";
    magicOrExtension = "MZ";
    interpreter = "${pkgs.wineWow64Packages.stagingFull}/bin/wine";
  };
}
