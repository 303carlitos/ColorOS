{ pkgs, lib, ... }:

{
  # Firmware Only
  services.fwupd = {
    enable = true;
    extraRemotes = [ "lvfs-testing" ]; # Framewrok no actualiza firmware >
  };
  services.hardware.bolt.enable = true;
  security.rtkit.enable = true;
  
  # Hardware firmware
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.framework.enableKmod = false;
  
  # GPU config
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # VA-API (iHD) para la iGPU Intel
      vpl-gpu-rt         # QuickSync (oneVPL)
      libvdpau-va-gl     # VDPAU sobre VA-API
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
  
  # Energy
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;
  
  # TRIM periódico para el SSD
  services.fstrim.enable = true;

  # Btr
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };
}
