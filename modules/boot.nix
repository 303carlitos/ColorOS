{ config, pkgs, lib, ... }:

{
  # ---------------------------------------------------------------------------
  # ARRANQUE Y KERNEL
  # ---------------------------------------------------------------------------
  # SECURE BOOT con lanzaboote: reemplaza el instalador de systemd-boot por uno
  # que firma cada generación (kernel+initrd como UKI) con las claves de
  # /var/lib/sbctl (gestionadas con sbctl, ver modules/services.nix).
  # No hay que re-firmar nada a mano en cada rebuild.
  # Nota: boot.loader.systemd-boot.configurationLimit sigue siendo el que usa
  # lzbt para limitar generaciones, aunque systemd-boot.enable = false.
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
  boot.loader.systemd-boot.enable = false;
  boot.loader.timeout = 0;
  # 2 generaciones es muy poco margen si una actualización rompe algo.
  boot.loader.systemd-boot.configurationLimit = 4;
  boot.loader.efi.canTouchEfiVariables = true;
  # Kernel latest (7.x) de nixpkgs + endurecimiento runtime vía nix-mineral
  # (modules/hardening.nix). NOTA: `linuxPackages_hardened` fue eliminado de
  # nixpkgs unstable (2026-03-18, falta de mantenimiento; todo hardened ≤ 6.14
  # está EOL) y nix-mineral omite linux-hardened a propósito (docs/OMITTED.md:
  # rompe userns sin privilegio y tiene actualizaciones irregulares). El kernel
  # stock de NixOS ya trae compilado FORTIFY_SOURCE, STACKPROTECTOR_STRONG,
  # SLAB_FREELIST_HARDENED/RANDOM, HARDENED_USERCOPY, IBT y MODULE_SIG.
  #
  # Decisión (2026): NO activar module.sig_enforce ni lockdown=integrity.
  # Sería lo único que falta, pero rechazaría los módulos out-of-tree sin
  # firmar de VirtualBox (vboxdrv). Si algún día se firma con MOK, revisar.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Touchpad I2C-HID (PIXA3854) del Framework + ntsync para Wine (kvm-intel ya está en hardware-configuration.nix)
  boot.kernelModules = [ "i2c_hid_acpi" "i2c_designware_pci" "intel_lpss_pci" "ntsync" ];

  # Compresión y menos escrituras en SSD para Btrfs
  fileSystems."/".options = [ "compress=zstd" "noatime" ];

  # Hardening + Shutdown Fixing
  fileSystems = {
    "/etc".options = lib.mkForce [ "bind" "nodev" "nosuid" ];
    "/var".options = lib.mkForce [ "bind" "nodev" "noexec" "nosuid" ];
    "/var/lib".options = lib.mkForce [ "bind" "exec" "nodev" "nosuid" ];
    "/var/log".options = lib.mkForce [ "bind" "nodev" "noexec" "nosuid" ];
  };
  # Fixing service
  systemd.units = {
    "var-log.mount" = {
      overrideStrategy = "asDropin";
      text = ''
        [Mount]
        LazyUnmount=yes
      '';
    };
    "var-lib.mount" = {
      overrideStrategy = "asDropin";
      text = ''
        [Mount]
        LazyUnmount=yes
      '';
    };
    "var-tmp.mount" = {
      overrideStrategy = "asDropin";
      text = ''
        [Mount]
        LazyUnmount=yes
      '';
    };
  };
  
  # Optimizando NixOS
  systemd.services.NetworkManager-wait-online.enable = false;
  systemd.network.wait-online.enable = false;

  # ---------------------------------------------------------------------------
  # HARDWARE: FIRMWARE, GRÁFICOS, AUDIO, BLUETOOTH
  # ---------------------------------------------------------------------------
  # Incluye sof-firmware (audio), wifi/bluetooth Intel, etc.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.framework.enableKmod = false;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # VA-API (iHD) para la iGPU Intel
      vpl-gpu-rt         # QuickSync (oneVPL)
      libvdpau-va-gl     # VDPAU sobre VA-API
    ];
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # DDC/CI para controlar el brillo de monitores externos
  hardware.i2c.enable = true;

  # Habilitar uinput
  hardware.uinput.enable = true;

  # --- VIRTUALIZACIÓN (Con virtualbox) ---
  virtualisation.virtualbox.host.enable = true;
  users.extraGroups.vboxusers.members = [ "carlos" ];
  virtualisation.spiceUSBRedirection.enable = true;

  # ---------------------------------------------------------------------------
  # ENERGÍA Y RENDIMIENTO (i5-1340P: 4 núcleos P + 8 E, 28 W)
  # ---------------------------------------------------------------------------
  # Con 24 GB de RAM, zram con zstd es más que suficiente y evita escribir en el SSD.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };

  # Menos despertares de CPU/disco en batería.
  boot.kernel.sysctl = {
    "vm.dirty_writeback_centisecs" = 1500;
    "kernel.nmi_watchdog" = 0;
  };
}
