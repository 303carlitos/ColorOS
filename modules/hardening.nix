# Endurecimiento del sistema con nix-mineral (nix-community/nix-mineral).
#
# Objetivo: máxima reducción de superficie de ataque SIN cambios en el uso
# diario. Para eso se usa el preset "compatibility", que relaja exactamente lo
# que rompería este equipo:
#   - yama "relaxed": permite ptrace padre->hijo (debuggers, gamemode, Wine).
#   - multilib: necesario para Wine 32 bits / DXVK y libGL 32 bits.
#   - binfmt-misc: necesario para el registro binfmt de Wine (.exe) de services.nix.
#   - kernel-modules.enable = false: sin blacklists de módulos (bluetooth,
#     i2c-hid del touchpad del Framework, uinput, etc. siguen funcionando).
#   - /home, /tmp y /var/lib sin noexec; /proc sin hidepid (Wayland/Hyprland).
#   - nix-wheel = false: nix funciona como siempre.
#
# Nota: en nix-mineral actual, `kernel.only-signed-modules` y `kernel.lockdown`
# están deprecated y son no-op; además, forzarlos (module.sig_enforce /
# lockdown=integrity) rompería los módulos sin firmar de VirtualBox. Decisión
# documentada en modules/boot.nix: no se activan.
#
# El preset "compatibility" ya activa todo el endurecimiento de kernel sin
# fricción (mitigations=auto,nosmt, KFENCE, hardened_usercopy, init_on_free,
# io_uring/kexec/BPF restringidos, kptr_restrict=2, etc.).
#
# Los sysctls de modules/boot.nix (vm.dirty_writeback_centisecs,
# kernel.nmi_watchdog) son definiciones explícitas y prevalecen sobre los
# valores mkDefault de nix-mineral.
#
# Documentación de cada opción:
# https://nix-community.github.io/nix-mineral/
{ inputs, ... }:

{
  imports = [ inputs.nix-mineral.nixosModules.nix-mineral ];

  nix-mineral = {
    enable = true;

    # Preset orientado a escritorio (ver detalle arriba).
    preset = [ "compatibility" ];

    settings = {
      # nix-mineral aleatoriza la MAC por conexión por defecto. Se desactiva
      # para mantener el comportamiento actual de NetworkManager (MAC estable,
      # misma identidad ante routers/redes corporativas y con filtro MAC).
      network.random-mac = false;
    };
  };
}
