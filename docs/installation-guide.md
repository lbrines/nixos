# Guía De Instalación NixOS (XFCE + Home Manager + Tooling)

## Fase 0: Preparativos

1. **Clonar el repositorio**
   ```bash
   git clone git@github.com:lbrines/nixos.git
   cd nixos
   ```

2. **Instalar Codex/OpenAI CLI**  
   Según la [documentación oficial de OpenAI – Quickstart](https://platform.openai.com/docs/quickstart), instala la CLI con:
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install --upgrade openai
   ```
   Verifica la instalación:
   ```bash
   openai api ping
   ```

3. **Autenticación en Codex/OpenAI**  
   - Exporta tu API key (obtenida desde la consola de OpenAI/Codex) y, si aplica, tu organización:
     ```bash
     export OPENAI_API_KEY="sk-..."
     export OPENAI_ORG_ID="org-..."
     ```
   - Opcionalmente crea un archivo `.envrc` o similar para cargarlos automáticamente.
   - Comprueba con `openai api models.list`.

4. **Autenticación Git/GitHub**
   - Configura credenciales SSH (`ssh-keygen` + `ssh-add`) o tokens según GitHub.
   - Verifica conexión: `ssh -T git@github.com`.

> Nota: Consulta siempre la documentación oficial de Codex/GitHub para instalación y autenticación.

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
- Edita `/mnt/etc/nixos/hardware-configuration.nix` con los UUID/volúmenes correctos y el dispositivo LUKS.

## Fase 4: Estructura del flake
El repositorio debe contener:
```
flake.nix
configuration.nix
hardware-configuration.nix
modules/
  docker.nix
  kubernetes.nix
  browsers.nix
  bluetooth.nix
  keyboard.nix
  energy.nix
  vpn.nix
  xfce.nix
home/
  lbrines.nix
docs/
```
Tras clonar el repo, copia todo a `/mnt/etc/nixos`.

## Fase 5: Instalación con Flakes
```bash
nixos-install --flake /mnt/etc/nixos#ellie
```
- Define contraseñas para root y `lbrines`.

## Fase 6: Reinicio
```bash
exit
reboot
```
- Quita la ISO para arrancar del disco.

## Fase 7: Post-instalación
1. Inicia sesión como `lbrines`.
2. Sincroniza Home Manager (si aplica):
   ```bash
   home-manager switch --flake /etc/nixos#lbrines
   ```
3. Pruebas recomendadas:
   - XFCE (`startxfce4`).
   - Docker (`docker ps`, `docker run hello-world`).
   - DevShells (`nix develop /etc/nixos#python311`, etc.).
   - Kubernetes tooling (`kubectl version`, `k9s`).
   - VPNs (`openconnect --version`, `wg --version`).
   - AnyDesk/TeamViewer, navegadores, AWS CLI/Azure CLI, sops/age.

## Fase 8: Validaciones finales
- Probar openconnect y Surfshark.
- `modprobe vboxdrv` para VirtualBox.
- `bluetoothctl` para emparejar dispositivos.
- Revisar `systemctl status` (docker, NetworkManager, power-profiles-daemon, auto-cpufreq).

Con estas fases completas, se replica la migración real: NixOS declarativo, XFCE, Home Manager, toolchain DevOps, VPNs y apps remotas.
