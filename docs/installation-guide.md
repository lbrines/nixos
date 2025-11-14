# Guía De Instalación NixOS (XFCE + Home Manager + Tooling)

## Fase 0: Preparativos

1. **Clonar el repositorio**
   ```bash
   git clone git@github.com:lbrines/nixos.git
   cd nixos
   ```

2. **Instalar Codex CLI** (consultar documentación oficial del entorno Codex y seguir los pasos de instalación en tu plataforma). Asegúrate de contar con la versión compatible para ejecutar comandos `nix` y `git`.

3. **Autenticación**
   - Configura tus credenciales SSH (`ssh-keygen` + `ssh-add`) o tokens según los lineamientos de GitHub.
   - Verifica la conexión: `ssh -T git@github.com`.

> Nota: Para mayor detalle revisa la documentación oficial de Codex y GitHub sobre instalación y autenticación.

## Fase 1: Sesión Live
```bash
sudo su
loadkeys us   # ajusta si usas otro layout
ping nixos.org -c 3   # validar red
```

## Fase 2: Particionado (LUKS + Btrfs)
1. Crear particiones en `/dev/sda`:
   ```bash
   gdisk /dev/sda
   # Partición 1: +512M tipo EF00
   # Partición 2: resto tipo 8300
   ```
2. Cifrado y Btrfs:
   ```bash
   cryptsetup luksFormat /dev/sda2
   cryptsetup open /dev/sda2 luksroot
   mkfs.btrfs /dev/mapper/luksroot
   mkfs.vfat -n EFI /dev/sda1
   ```
3. Subvolúmenes y montajes:
   ```bash
   mount /dev/mapper/luksroot /mnt
   btrfs subvolume create /mnt/@root
   btrfs subvolume create /mnt/@home
   btrfs subvolume create /mnt/@nix
   btrfs subvolume create /mnt/@persist
   umount /mnt

   mount -o compress=zstd,subvol=@root /dev/mapper/luksroot /mnt
   mkdir -p /mnt/{home,nix,persist,boot}
   mount -o compress=zstd,subvol=@home /dev/mapper/luksroot /mnt/home
   mount -o compress=zstd,subvol=@nix /dev/mapper/luksroot /mnt/nix
   mount -o compress=zstd,subvol=@persist /dev/mapper/luksroot /mnt/persist
   mount /dev/sda1 /mnt/boot
   ```

## Fase 3: Configuración base
```bash
nixos-generate-config --root /mnt
```
- Edita `/mnt/etc/nixos/hardware-configuration.nix` para reflejar los subvolúmenes y el dispositivo LUKS (`/dev/disk/by-uuid/<UUID-sda2>`).

## Fase 4: Flake y módulos
1. Copia el contenido del repositorio clonado (con `flake.nix`, `configuration.nix`, módulos y `home/lbrines.nix`) a `/mnt/etc/nixos`.
2. Verifica que `configuration.nix` incluye:
   - XFCE (`services.xserver.desktopManager.xfce.enable = true`).
   - Firewall, PipeWire, printing, fwupd.
   - Módulos: docker, kubernetes (kubectl/k9s/helm/minikube/virtualbox), browsers, bluetooth, keyboard, energy (zram/auto-cpufreq), vpn (openconnect + wireguard).
   - Home Manager para `lbrines` con toolchain (awscli2, azure-cli, sops, age, krew, stern, k6, restic, alias, etc.).

## Fase 5: Instalación con Flakes
```bash
nixos-install --flake /mnt/etc/nixos#ellie
```
- Define contraseñas para root y `lbrines` (si aplica).

## Fase 6: Reinicio
```bash
exit
reboot
```
- Retira la ISO para arrancar del disco.

## Fase 7: Post-instalación
1. Inicia sesión como `lbrines`.
2. Refresca Home Manager (si es necesario):
   ```bash
   home-manager switch --flake /etc/nixos#lbrines
   ```
3. Pruebas recomendadas:
   - XFCE (`startxfce4` si no arranca en el login gráfico).
   - Docker (`docker ps`, `docker run hello-world`).
   - DevShells (`nix develop /etc/nixos#python311`, etc.).
   - Tooling Kubernetes (`kubectl version`, `k9s`).
   - VPNs (`openconnect --version`, `wg --version`).
   - AnyDesk/TeamViewer, navegadores (Firefox/Chrome/Brave), AWS CLI/Azure CLI, sops/age.

## Fase 8: Validaciones finales
- Probar openconnect con un perfil de prueba y Surfshark (WireGuard/OpenVPN).
- Confirmar VirtualBox host (`modprobe vboxdrv`).
- `bluetoothctl` para emparejar un dispositivo.
- Revisar `systemctl status` para servicios clave (docker, NetworkManager, power-profiles-daemon, auto-cpufreq).

Con estas fases completas, el sistema reproduce la migración real: NixOS declarativo, XFCE, Home Manager, toolchain DevOps, VPNs y aplicaciones remotas.
