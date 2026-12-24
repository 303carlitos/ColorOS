# ColorOS

Mi configuración personal de NixOS (unstable, con flakes) para un Framework 13 con Intel de 13.ª gen.

## Qué incluye

- Hyprland con Ryoku on NixOS
- Secure Boot con Lanzaboote
- Endurecimiento con nix-mineral (preset `compatibility`)
- Kernel `latest`, zram y power-profiles-daemon
- Wine Staging, VirtualBox, Ollama y JDK 25 (para Minecraft)

## Estructura

| Archivo | Contenido |
|---|---|
| `flake.nix` | Entradas y definición del host `framework` |
| `ryoku.nix` | Escritorio Ryoku, Hyprland y preferencias del host |
| `configuration.nix` | Nix, red, idioma, hora y teclado |
| `hardware-configuration.nix` | Discos y hardware de este equipo (MODIFICAR CON ``` nixos-generate-config --root /mnt/ # O el nombre del directorio de configs ```) |
| `modules/boot.nix` | Arranque, kernel, hardware y energía |
| `modules/services.nix` | Servicios, hardening y escritorio |
| `modules/packages.nix` | Paquetes, fuentes y nix-ld |
| `modules/overlays.nix` | `jdk25-custom` |
| `modules/users.nix` | Usuario `carlos` (Modificar si no te llamas carlos) |

## Aplicar cambios

```bash
sudo nixos-rebuild switch --flake /etc/nixos#framework
```

## Actualizar

```bash
cd /etc/nixos
sudo nix flake update
sudo nixos-rebuild switch --flake .#framework
```

## Reinstalar desde cero

1. Instala NixOS en UEFI, con `/` en Btrfs y Secure Boot desactivado.
2. Clona el repositorio y entra en él.
3. Reemplaza `hardware-configuration.nix` por el del equipo nuevo:
   ```bash
   nixos-generate-config --show-hardware-config > hardware-configuration.nix
   ```
4. Crea las claves de Secure Boot (o restaura tu copia de `/var/lib/sbctl`):
   ```bash
   sudo nix-shell -p sbctl --run "sbctl create-keys"
   ```
5. Construye la configuración:
   ```bash
   sudo NIX_CONFIG="experimental-features = nix-command flakes" nixos-rebuild boot --flake .#framework
   ```
6. Pon el firmware en *Setup Mode*, arranca y registra las claves:
   ```bash
   sudo sbctl enroll-keys --microsoft
   ```
7. Activa Secure Boot y comprueba con `sbctl status`.

## Volver atrás (En cuanto a generaciones del proyecto)

Mantén pulsada la barra espaciadora al arrancar para ver el menú y elegir una generación anterior.
