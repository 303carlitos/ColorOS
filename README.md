# ColorOS

Mi configuración personal de NixOS (unstable, con flakes) para un Framework 13 con Intel de 13.ª gen.

## Qué incluye

- KDE Plasma 6 con SDDM y una selección amplia de aplicaciones KDE
- Secure Boot con Lanzaboote
- Endurecimiento con nix-mineral (preset `compatibility`)
- Kernel `latest`, zram y power-profiles-daemon
- Wine Staging, VirtualBox, Ollama y JDK 25 (para Minecraft)
- Flatpak declarativo (Sober)

## Estructura

| Archivo | Contenido |
|---|---|
| `flake.nix` | Entradas y host `framework` |
| `configuration.nix` | Nix, red, idioma, hora, teclado e imports |
| `modules/boot.nix` | Arranque, kernel, montajes, virtualización y zram |
| `modules/packages.nix` | Paquetes, fuentes, fish y nix-ld |
| `modules/overlays.nix` | `jdk25-custom` |
| `modules/users.nix` | Usuario `carlos` (cámbialo si no te llamas así) |
| `modules/services/desktop.nix` | KDE Plasma 6, SDDM y Ollama |
| `modules/services/firmware.nix` | Firmware, gráficos, Bluetooth, audio y energía |
| `modules/services/flatpak.nix` | Flatpak |
| `modules/services/mineral.nix` | Endurecimiento |
| `modules/services/wine.nix` | ntsync, gamemode y ejecución de `.exe` |

`hardware-configuration.nix` **no está en el repositorio**: cada equipo genera el suyo. Por eso se usa `path:`, que permite a Nix leerlo aunque Git lo ignore.

## Aplicar cambios

```bash
sudo nixos-rebuild switch --flake path:/etc/nixos#framework
```

## Actualizar

```bash
cd /etc/nixos
sudo nix flake update
sudo nixos-rebuild switch --flake path:/etc/nixos#framework
```

## Reinstalar desde cero

1. Instala NixOS en UEFI, con `/` en Btrfs y Secure Boot desactivado.
2. Clona el repositorio y entra en él:
   ```bash
   nix-shell -p git --run "git clone https://github.com/303carlitos/ColorOS.git"
   cd ColorOS
   ```
3. Genera la configuración de hardware:
   ```bash
   nixos-generate-config --show-hardware-config > hardware-configuration.nix
   ```
4. Crea las claves de Secure Boot (o restaura tu copia de `/var/lib/sbctl`):
   ```bash
   sudo nix-shell -p sbctl --run "sbctl create-keys"
   ```
5. Construye y reinicia:
   ```bash
   sudo NIX_CONFIG="experimental-features = nix-command flakes" nixos-rebuild boot --flake path:$PWD#framework
   sudo reboot
   ```
6. Pon el firmware en *Setup Mode*, arranca y registra las claves:
   ```bash
   sudo sbctl enroll-keys --microsoft
   ```
7. Activa Secure Boot y comprueba con `sbctl status`.

En otro equipo, cambia o quita en `flake.nix` el perfil `framework-13th-gen-intel`.

## Volver atrás

Mantén pulsada la barra espaciadora al arrancar y elige una generación anterior.r para ver el menú y elegir una generación anterior.
