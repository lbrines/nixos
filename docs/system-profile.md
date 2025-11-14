# Ficha Técnica De La Laptop (Dell Latitude 5510)

Este documento resume los datos críticos del equipo para que cualquier LLM o administrador pueda reinstalar y configurar NixOS sin repetir la auditoría.

## 1. Hardware

- **Modelo**: Dell Latitude 5510.
- **CPU**: Intel Core i5-10310U (4C/8T, Tiger Lake), gráfica integrada Intel UHD (módulo `i915`).
- **RAM**: 32 GB DDR4 (2×16 GB SODIMM).
- **Almacenamiento**: NVMe WDC WDS100T2B0C-00PXH0 (1 TB). Particiones actuales: `nvme0n1p1` EFI, `p2` root, `p3` swap (cryptswap), `p4` /home.
- **Red**: Ethernet Intel I219-LM (`eno1`), Wi-Fi Qualcomm Atheros QCA6174 (`ath10k_pci`), Bluetooth integrado (`btusb`).
- **Periféricos**: lector SD Realtek RTS525A, cámara integrada, lector huellas no utilizado, dock/puertos Thunderbolt JHL7540.
- **Estado batería**: reporta ~15 % de capacidad (10 Wh de 68 Wh diseñados) → planificar reemplazo.

## 2. Servicios Y Herramientas Críticas

- **VPN corporativa**: Cisco Secure Client + AppProtection (AnyConnect). Objetivo: reemplazar con `openconnect` + Flatpak Citrix (AppProtection plugin) si IT lo aprueba.
- **VPN personal**: Surfshark (OpenVPN/WireGuard). Guardar perfiles `.ovpn`/`wg`.
- **Remote desktop**: AnyDesk y TeamViewer (corren como root, puertos 7070 y 5939).
- **Dev toolchain**:
  - Docker/compose (`/home/lbrines/system/docker` como data-root).
  - Kubernetes tooling: kubectl, k9s, helm, minikube, kubectx, kubens.
  - VSCode, Cursor, Brave, Chrome, Firefox.
  - AWS CLI, Azure CLI, krew plugins, stern, k6, restic, sops, age.
- **Alias/scripts**: `~/bin/ss` ya no se usa; otros scripts (p.ej. `~/llm/memory/backup_memory.sh`) deben migrarse a Home Manager si se quieren conservar.

## 3. Software Que NO Se Migrará Por Defecto

- Servicios locales: PostgreSQL, Redis, Prometheus, etcd (eran usados para labs/containers pero se descartan en la instalación limpia).
- Timeshift y scripts de backup obsoletos (se reemplazan por snapshots Btrfs + restic/borg).

## 4. Configuración Deseada En NixOS

- **Particionamiento**: LUKS único sobre NVMe → Btrfs con subvolúmenes `@root`, `@home`, `@nix`, `@persist`. EFI + `/boot` separados.
- **Estado declarativo**: Flake (`/etc/nixos/flake.nix`) + Home Manager (`home/lbrines.nix`).
- **Escritorio**: XFCE (`services.xserver.desktopManager.xfce.enable = true`).
- **Audio/video**: PipeWire (pulse + alsa).
- **Red**: NetworkManager con firewall activo; UFW ya no será necesario.
- **VPN**: módulos `networking.openconnect` y `networking.wg-quick` con secretos en `/persist/secrets`.
- **Herramientas**: Docker, VirtualBox host, direnv, devShells para Python/Node/Go/Rust/Kubernetes.

## 5. Credenciales Y Secretos A Respaldar

- AWS (`~/.aws/credentials`).
- Bitbucket (`~/.git-credentials`).
- Kubeconfigs (`~/.kube`, `~/.config/k9s`).
- Surfshark perfiles (WireGuard/OpenVPN). 
- Cisco Secure Client / AppProtection certificados y contraseñas.

## 6. Pruebas De Aceptación Post-Instalación

1. Wi-Fi (wlp59s0) y Ethernet (eth0) operativas.
2. Bluetooth audio (Plantronics Voyager) y cámara integrada (PipeWire).
3. VPN corporativa vía `openconnect`; Surfshark vía WireGuard/OpenVPN.
4. Docker + docker-compose, minikube/VirtualBox, kubectl/k9s/helm.
5. VSCode Remote SSH, Cursor, editores y navegadores.
6. AnyDesk/TeamViewer funcionales (si siguen siendo requeridos por IT).
7. Suspensión/Resume, brillo, teclado US-Intl, lector SD.

## 7. Checklist Resumido Pre-Formateo

- [ ] Respaldar `/home`, `~/VirtualBox VMs`, repos y configuraciones clave.
- [ ] Guardar todos los secretos (AWS, Bitbucket, kubeconfigs, VPNs) en gestor seguro.
- [ ] Anotar extensiones de VSCode/Cursor y cualquier script crítico.
- [ ] Limpiar `.minikube`, `.config/Cursor`, `.local/share/Trash` para ahorrar espacio.
- [ ] Validar con IT la sustitución de Cisco Secure Client/AppProtection.
- [ ] Definir particionado (LUKS + Btrfs) y crear el flake inicial.
- [ ] Preparar pruebas de aceptación enumeradas arriba.

Con esta ficha técnica cualquier persona (humana o LLM) puede aplicar el plan de migración sin repetir la auditoría original.
