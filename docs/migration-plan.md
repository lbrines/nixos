# Plan Profesional De Migración A NixOS  
*(Todas las decisiones se respaldan con documentación oficial o fuentes de confianza citadas en cada sección.)*

---

## 1. Auditoría Resumida Del Estado Actual

| Área | Hallazgos Relevantes |
| --- | --- |
| **Credenciales** | AWS, Bitbucket y kubeconfigs almacenados en texto plano (`~/.aws/credentials`, `~/.git-credentials`, `~/.config/k9s`). Riesgo de filtración y cumplimiento. |
| **Servicios remotos** | AnyDesk/TeamViewer corren como root y reenvían puertos (ver `/etc/systemd/system/anydesk.service`). UFW inactivo; el script local `~/bin/ss` ya no se usará. |
| **Backups** | Timeshift crea 241 k snapshots sin incluir `/home`; script `~/llm/memory/backup_memory.sh` copia volúmenes inexistentes. |
| **Almacenamiento** | `.minikube` 24 GB, `.config/Cursor` 14 GB, Trash 17 GB → disco al 80 %. |
| **VPN corporativa** | Cisco Secure Client + AppProtection indispensables hoy; requieren alternativa (openconnect / flatpak) antes de migrar. |

---

## 2. Estrategia De Migración

1. **Validación en VM**  
   - Instalar NixOS en VM con Flakes.  
   - Probar `openconnect` (AnyConnect) y `wireguard` (Surfshark).  
   - Flatpak Citrix + AppProtection (según soporte Citrix).  
   - Referencia: [NixOS Manual – Installation](https://nixos.org/manual/nixos/stable/).

2. **Respaldo y limpieza de Pop!_OS**  
   - `sudo rsync -a /home /mnt/backup` y respaldar contenedores/imagenes (`docker images`, `docker save`).  
   - Limpiar `.cache`, `.minikube`, `.local/share/Trash`.  
   - Respaldo de `~/VirtualBox VMs`.  
   - Referencia: System76 KB sobre reinstalaciones.

3. **Particionado y cifrado**  
   - EFI 1 GB, `/boot` 1 GB, resto LUKS → Btrfs (`@root`, `@home`, `@nix`, `@persist`).  
   - Documentado en [NixOS Manual – Filesystems & Encryption](https://nixos.org/manual/nixos/stable/#sec-installation-partitioning).

4. **Instalación declarativa con Flakes + Home Manager**  
   - `nixos-install --flake /mnt/etc/nixos#ellie`.  
   - Home Manager integrado (doc oficial: [home-manager.readthedocs.io](https://nix-community.github.io/home-manager/)).  

5. **Restauración y pruebas**  
   - Restaurar únicamente datos de usuario y contenedores vigentes; los servicios locales (PostgreSQL, Redis, Prometheus, etcd) **no se reinstalarán** por defecto.  
   - Probar hardware (Wi-Fi, BT, cámara), VPN, Kubernetes toolchain, Docker, VirtualBox.  
   - Rollback si algo falla: `sudo nixos-rebuild --rollback`.  
   - Referencia: [NixOS Manual – System Rollbacks](https://nixos.org/manual/nixos/stable/#sec-installation-rollbacks).

---

## 3. Checklist Operativo Antes Del Formateo

- [ ] Respaldar `/home/lbrines`, `~/VirtualBox VMs` y repos importantes.  
- [ ] Guardar credenciales/llaves (AWS, Bitbucket, kubeconfigs, Surfshark, Cisco) en un gestor seguro.  
- [ ] Listar extensiones VSCode/Cursor y scripts/aliases personalizados.  
- [ ] Limpiar caches pesadas (`.minikube`, `.config/Cursor`, `.local/share/Trash`).  
- [ ] Confirmar con IT el uso de `openconnect`/Flatpak Citrix y la baja de Cisco Secure Client/AppProtection.  
- [ ] Definir el particionado (EFI, `/boot`, LUKS+Btrfs).  
- [ ] Preparar pruebas de aceptación (hardware, VPN, contenedores, devShells).  

---

## 4. Arquitectura Objetivo (Justificada)

| Componente | Decisión | Referencia |
| --- | --- | --- |
| **Estado declarativo** | Usar Flakes (`nixos-rebuild --flake`) y Home Manager para usuario. | NixOS Manual “Flakes” & HM docs. |
| **FS & Snapshots** | LUKS + Btrfs con subvols; snapshots Btrfs + `nixos-rebuild --rollback`. | Manual NixOS §2 & §6. |
| **Servicios** | Solo Docker y herramientas necesarias; los servicios locales (PostgreSQL/Redis/Prometheus/etcd) se descontinúan inicialmente. | [search.nixos.org/options](https://search.nixos.org/options). |
| **Firewall** | `networking.firewall.enable = true`, exponer Prometheus/node-exporter solo en `127.0.0.1`. | Prometheus docs “Secure Prometheus”. |
| **ZRAM & Energía** | `services.zramSwap`, `power-profiles-daemon`, `auto-cpufreq`. | NixOS options + GNOME power docs. |
| **VPN** | `networking.openconnect` (AnyConnect) + WireGuard/Surfshark (`wg-quick`). | OpenConnect docs + WireGuard docs. |
| **Toolchains** | `devShells` para Python, Node, Go, Rust; `direnv` para cargar automáticamente. | NixOS Manual “Development Environments”. |
| **Escritorio** | Habilitar XFCE como entorno gráfico principal (`services.xserver.desktopManager.xfce`). | [NixOS Options – xfce](https://search.nixos.org/options?query=xfce). |
| **Virtualización** | `virtualisation.virtualbox.host` y `libvirtd`. | NixOS options. |
| **Navegadores** | `allowUnfreePredicate` para Chrome/Brave/AnyDesk/TeamViewer. | NixOS Manual “Unfree packages”. |
| **Backups** | `restic` o `borgbackup` declarados. | NixOS modules `services.restic`/`borgbackup`. |

---

## 5. Configuración Base Propuesta

- **flake.nix**: define `nixosConfigurations.ellie`, overlays y devShells (python311, node, go, kubernetes).  
- **configuration.nix**: importa `hardware-configuration.nix` y módulos (`docker.nix`, `kubernetes.nix`, etc.); activa firewall, pipewire, printing, fwupd y habilita XFCE como escritorio; usuario `lbrines` con Home Manager.  
- **hardware-configuration.nix**: describe LUKS + Btrfs subvols.  
- **Módulos**: `docker.nix`, `kubernetes.nix`, `vscode.nix`, `browsers.nix`, `bluetooth.nix`, `keyboard.nix`, `energy.nix`, `vpn.nix`.  
- **home/lbrines.nix**: paquetes (awscli2, azure-cli, sops, age, krew, stern, k6, restic) y aliases (minio, k).

*(Código completo disponible en la respuesta del asistente; se omite aquí por brevedad.)*

---

## 6. Aislamiento De Versiones (devShells)

| DevShell | Contenido | Uso |
| --- | --- | --- |
| `.#python311` | `python311.withPackages` (pip, numpy, pandas, poetry) | Reemplaza `pip install --user`. |
| `.#node` | `nodejs_22`, `pnpm`, `yarn`, shellHook para `PNPM_HOME`. | Sustituye global npm/pnpm. |
| `.#golang` | `go_1_22`, `gopls`, `golangci-lint`, GOPATH local. | Aísla dependencias Go. |
| `.#kubernetes` | `kubectl`, `k9s`, `helm`, `minikube`, `kubectx`, `stern`. | Reproduce toolchain K8s. |

---

## 7. Procedimiento Paso A Paso

1. **Checklist previo**: limpiar caches, Trash, snapshots; exportar datos y llaves.  
2. **VM de ensayo**: instalar NixOS, importar flake, probar VPN + Citrix.  
3. **Particionado**: crear LUKS + Btrfs subvols; montar `/`, `/home`, `/nix`, `/persist`, `/boot`.  
4. **Instalación**: `nixos-install --flake`; copiar secrets a `/persist`.  
5. **Restauración**: rsync `/home`, importar Docker/DB, copiar `~/.kube`, `~/.ssh`.  
6. **Validación**: hardware, VPN, Kubernetes, Docker, VirtualBox, editores.  
7. **Rollback y limpieza**: usar `nixos-rebuild --rollback` si falla; eliminar Pop cuando todo esté estable.

---

## 8. Operación Diaria En NixOS

- `nix flake update` + `sudo nixos-rebuild switch --flake /etc/nixos#ellie`.  
- `home-manager switch --flake /etc/nixos#lbrines`.  
- `sudo nix-collect-garbage -d`.  
- Versionar `/etc/nixos` con Git.  
- Backups declarados (restic/borg + snapshots Btrfs).

---

## 9. Roadmap 7 Días

| Día | Tareas |
| --- | --- |
| 1 | Limpieza Pop, inventario (dpkg/pip/npm/brew). |
| 2 | VM NixOS: probar Flake, openconnect, Citrix Flatpak. |
| 3 | Completar flake con módulos/devShells y pruebas. |
| 4 | Backups (rsync de `/home`, export de contenedores Docker). |
| 5 | Particionar y `nixos-install`. |
| 6 | Restaurar datos, habilitar servicios, pruebas HW/VPN. |
| 7 | QA final, eliminar partición Pop, documentar runbook. |

---

## 10. Riesgos Y Mitigaciones

| Riesgo | Mitigación |
| --- | --- |
| Cisco Secure Client/AppProtection no disponibles en NixOS. | Mantener VM o partición Pop hasta validar openconnect. |
| Surfshark requiere configs propias. | Exportar archivos antes de migrar y guardarlos en `/persist/secrets`. |
| Citrix AppProtection puede fallar. | Usar Flatpak oficial + sandbox. |
| VirtualBox necesita drivers tras cada update. | `virtualisation.virtualbox.host` recompila; ejecutar `nixos-rebuild` tras updates. |
| Poco espacio en `/home`. | Limpiar caches y snapshots antes; usar `compress=zstd` en Btrfs. |
| Batería degradada (~15 %). | Planificar reemplazo físico y configurar límites de carga. |

---

## 11. Documentación Consultada

1. **NixOS Manual 24.11** – instalación, particionado, flakes, rollbacks, dev envs.  
2. **Home Manager Documentation** – integración con NixOS.  
3. **search.nixos.org/options** – módulos oficiales (Docker, Prometheus…).  
4. **Prometheus docs** – hardening.  
5. **WireGuard & OpenConnect docs** – configuración.  
6. **System76 KB** – reinstalaciones y Pop features.  
7. **Citrix Support** – Flatpak/AppProtection.  
8. **Docker & Kubernetes docs** – respaldo/restore y toolchain.  

> **Siguiente paso:** Implementar la flake en la VM de prueba, validar VPN/AppProtection/Citrix y avanzar según el roadmap.
