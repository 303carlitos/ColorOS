{ pkgs, lib, ... }:

{
  # Actualizaciones de firmware desde el repositorio estable LVFS.
  services.fwupd.enable = true;
  security.rtkit.enable = true;

  # Firmware del equipo y microcódigo Intel.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;

  # Aceleración gráfica Intel (VA-API; iGPU de generaciones compatibles).
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      libvdpau-va-gl
    ];
  };

  # Bluetooth
  hardware.bluetooth = {
    enable = lib.mkForce true;
    powerOnBoot = true;
    settings.Policy.AutoEnable = lib.mkForce true;
  };

  # Audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Energía
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;

  # TRIM periódico para el SSD
  services.fstrim.enable = true;

  # Btrfs
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };
}
