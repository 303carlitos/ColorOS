# ColorOS

Mi configuración personal de NixOS (unstable, con flakes) adaptada para un Dell OptiPlex 3050 con procesador Intel.

## Qué incluye

- Hyprland (sesión clásica, sin UWSM) con Dux Modular Shell (DMS) en NixOS
- Secure Boot con Lanzaboote
- Endurecimiento con nix-mineral (preset `compatibility`)
- Kernel `latest`, zram y perfiles de energía
- Wine Staging, VirtualBox, Ollama y JDK 25 (para Minecraft)
- Flatpak declarativo (Sober)
- Perfil genérico de CPU Intel; microcódigo Intel y aceleración VA-API
- zram hasta el 50 % de la RAM y Ollama bajo demanda para dejar memoria al escritorio

## Estructura

| Archivo | Contenido |
|---|---|
| `flake.nix` | Entradas y host `optiplex3050` |
| `configuration.nix` | Nix, red, idioma, hora, teclado e imports |
| `modules/boot.nix` | Arranque, kernel, montajes, virtualización y zram |
| `modules/packages.nix` | Paquetes, fuentes, fish y nix-ld |
| `modules/overlays.nix` | `jdk25-custom` |
| `modules/users.nix` | Usuario `carlos` (cámbialo si no te llamas así) |
| `modules/services/desktop.nix` | Hyprland, Dux Modular Shell, grabación y Ollama |
| `modules/services/firmware.nix` | Firmware, gráficos Intel, Bluetooth, audio y energía |
| `modules/services/flatpak.nix` | Flatpak |
| `modules/services/mineral.nix` | Endurecimiento |
| `modules/services/wine.nix` | ntsync, gamemode y ejecución de `.exe` |

`hardware-configuration.nix` **no está en el repositorio**: cada equipo genera el suyo. El flake lo importa desde el directorio de configuración, aunque Git lo ignore.

## Aplicar cambios

```bash
sudo nixos-rebuild switch --flake path:/etc/nixos#optiplex3050
```

Ollama queda instalado pero no se inicia automáticamente. Para usarlo,
inícialo con `sudo systemctl start ollama.service` y detenlo cuando termines
con `sudo systemctl stop ollama.service`.

## Actualizar

```bash
cd /etc/nixos
sudo nix flake update
sudo nixos-rebuild switch --flake path:/etc/nixos#optiplex3050
```

## Reinstalar desde cero

1. Instala NixOS en UEFI, con `/` en Btrfs y Secure Boot desactivado.
2. Clona la rama `Client-pc` y entra en el repositorio:
   ```bash
   nix-shell -p git --run "git clone --branch Client-pc https://github.com/303carlitos/ColorOS.git"
   cd ColorOS
   ```
3. Genera la configuración de hardware para ese OptiPlex:
   ```bash
   nixos-generate-config --show-hardware-config > hardware-configuration.nix
   ```
4. Crea las claves de Secure Boot (o restaura tu copia de `/var/lib/sbctl`):
   ```bash
   sudo nix-shell -p sbctl --run "sbctl create-keys"
   ```
5. Construye y reinicia:
   ```bash
   sudo NIX_CONFIG="experimental-features = nix-command flakes" nixos-rebuild boot --flake path:$PWD#optiplex3050
   sudo reboot
   ```
6. Pon el firmware en *Setup Mode*, arranca y registra las claves:
   ```bash
   sudo sbctl enroll-keys --microsoft
   ```
7. Activa Secure Boot y comprueba con `sbctl status`.

El perfil Intel genérico de `flake.nix` evita depender de módulos específicos de Framework. El archivo `hardware-configuration.nix` generado sigue siendo necesario porque contiene los sistemas de archivos y opciones particulares de la instalación.

## Volver atrás

Mantén pulsada la barra espaciadora al arrancar y elige una generación anterior para ver el menú.