# ADR-002: Auditoría Previa a Producción, Contrato Operativo y Gobierno Docs-as-Code

- **Estado:** Aceptada
- **Fecha:** 2026-12-20
- **Área:** Gobierno Operativo, Seguridad Zero Trust y Docs-as-Code
- **Artefacto resultante:** `Manual_Operativo_Homelab_PVE9_ZeroTrust.md`

---

## 1. Contexto

Al consolidar la arquitectura inicial del Homelab en un documento PDF de referencia (`Manual Maestro Consolidado Homelab Proxmox VE 9 Zero Trust.pdf`, 29 páginas) y contrastarlo contra el servidor bare-metal desplegado y el contrato de saneamiento previo, se identificaron cuatro vectores críticos de fallo que hacían inviable su ejecución directa:

- **Deriva documental frente al hardware real verificado:** discrepancias entre componentes proyectados e instalados en producción:
  - NVMe real `Lexar SSD NM610 PRO 500GB` (`hdsize=430` para ~35,7 GiB de sobreaprovisionamiento) frente a `NM620 512 GB`.
  - Disco local de copias `Seagate Barracuda 1 TB` (`ST1000DM003-1SB102` en `ata7`, storage `backups-local-1tb`) frente a `WD Blue 1 TB` (`backups-wd1tb`).
  - Fuente de alimentación verificada de `650 W` frente a `500 W`, placa `Gigabyte B760M D3HP DDR4` (BIOS `F10` con `VT-d = Enabled`, `Internal Graphics = Enabled` y `Resizable BAR = Enabled`) y `WD Purple 4 TB` (`WDC WD40PURZ-85TTDY0` en `ata8`) con vigilancia sobre su línea base SMART (`UDMA_CRC_Error_Count = 993`).
  - Hardware pendiente de instalación física (`2× SSD TLC 1 TB` para el ZFS Mirror `vault` y `SSD Scratch 480 GB` para `scsi1`), que el PDF asumía ya conectado.
- **Corrupción sintáctica por extracción OCR y maquetación:** aparición de caracteres griegos (`44θ`, `1θ`), *here-strings* inválidos (`cat <<< 'EOF'`) en lugar de *heredocs*, cierres `EOF` prematuros a mitad de script, flags rotos (`systemctl enable-now`, `update-initramfs uk all`), espacios dentro de expansiones de llaves Bash (`{a, b}`) e indentación YAML/HuJSON aplanada a columna 0.
- **Nueve bloques truncados en salto de página:** además de los 6 ficheros inicialmente inventariados (`jail.d/homelab.local`, `200.fw`, ACLs de Tailscale, `authelia/configuration.yml`, `immich/compose.yaml` y `media-vpn/compose.yaml`), la auditoría destapó cortes en la segregación de usuarios/SSH de `VM 200`, en `Caddyfile` y en las unidades `systemd.timer` / tareas `vzdump`.
- **Riesgos operativos de lockout y brechas lógicas:** estación de administración `cachyos-admin` operando temporalmente en `192.168.1.151` (`wlan0`) frente a `192.168.1.50` fijo en firewall, ausencia de bloqueo saliente desde `VM 200` hacia el router Digi (`192.168.1.1`), incompatibilidades de runtime real (BusyBox `wget` en `gluetun`, `/bin/sh` apuntando a `dash` en Debian, `!` vs `*` en `/etc/shadow` con OpenSSH) y un fallo lógico en el backup Pull que evaluaba snapshots locales en lugar de remotos antes de ejecutar `rsync --delete`.

Ejecutar documentación no auditada sobre el hipervisor contradice el principio de operar el laboratorio con disciplina de producción.

---

## 2. Opciones consideradas

| Opción | Pros | Contras |
| :--- | :--- | :--- |
| **1. Ejecutar el PDF original y depurar errores en caliente sobre el servidor** | Sensación de avance inmediato sin fase documental previa. | Riesgo elevado de lockout en SSH/PAM o `pve-firewall`, fallos silenciosos en backups (`ro` no restaurado o `--delete` destructivo) y deriva entre servidor y notas. |
| **2. Reescribir el manual de una sola pasada sin auditoría ni revisión por fases** | Mejora estética del formato Markdown en menos tiempo. | Alta probabilidad de rellenar ficheros truncados con suposiciones no validadas (flags GNU en contenedores Alpine/BusyBox, sintaxis no soportada por `pve-firewall` o tags inexistentes). |
| **3. Auditoría exhaustiva + Revisión iterativa en 4 Fases (Bloques 0–7) + Tabla Canónica y Contrato Operativo** | Detecta fallos de sintaxis y lógica antes de tocar producción, adapta el despliegue al hardware físico actual mediante guardas condicionales y consolida un manual ejecutable verificado. | Requiere una inversión inicial estructurada de auditoría y validación cruzada fase a fase antes de generar el artefacto definitivo. |

*Nota sobre la comparativa:* La evaluación refleja las compensaciones operativas observadas para un entorno de nodo único administrado en remoto (*headless*) tras CGNAT.

---

## 3. Decisión y Registro de Toma de Decisiones Operativas

Se elige la **Opción 3**: establecer un gobierno **Docs-as-Code con puerta de auditoría previa por fases** (Fase 1: Bloques 0–1; Fase 2: Bloques 2–3; Fase 3: Bloques 4–5; Fase 4: Bloques 6–7) y promover `Manual_Operativo_Homelab_PVE9_ZeroTrust.md` como **Fuente Única de Verdad** ejecutable.

### 3.1. Reglas rectoras del Contrato Operativo
1. **Saneamiento previo bloqueante:** ninguna instrucción pasa al manual consolidado sin validar sintaxis Bash (`set -euo pipefail`, `bash -n`, cierres `EOF`/`fi`/`done` en línea propia), compilación de cortafuegos (`pve-firewall compile >/dev/null`), configuración SSH (`sshd -t`) y esquemas YAML/Caddy (`docker compose config --quiet`, `caddy validate`, `authelia config validate`).
2. **Tabla Canónica Única:** se congela un único identificador verificado por disco físico (`/dev/disk/by-id/`), almacenamiento Proxmox (`backups-local-1tb`), repositorio APT `deb822` (`pve-no-subscription.sources` con `Enabled: no` en repos empresariales), red Docker y ruta de copias.
3. **Plantilla de Bloque Operativo con etiquetado de impacto:** cada sección exige **Objetivo y Precondiciones**, **Pasos etiquetados** (`[READ-ONLY]`, `[PERSISTENTE]`, `[DESTRUCTIVO]`), **Verificación**, **Rollback** determinista y **Captura requerida** (`[CAP-01]` a `[CAP-11]`).
4. **Guardas condicionales frente a hardware diferido:** prohibido asumir hardware ausente. Los bloques que dependen de los `2× SSD TLC 1 TB` (`vault`) y del `SSD Scratch 480 GB` (`scsi1`) emplean comparaciones POSIX exactas (`[ "$VAR" = "[COMPLETAR_VERIFICADO]" ]`) y modos de transición (`upload-staging`, `homelab-staging`, `require-mounts.conf` dinámico) que permiten operar hoy sin bloquear servicios ni arriesgar la fototeca definitiva.
5. **Protocolo de anonimización e higiene de repositorio:** uso exclusivo del dominio canónico `int.example.internal` (`int.[DOMINIO]`) en código versionado, censura mediante rectángulo sólido 100 % opaco en las 11 capturas de auditoría (tokens, claves privadas, hashes, `Client Secret` OIDC, `Tailnet ID`, IDs Hetzner, correos familiares y números de serie) y exclusión de material con copyright o secretos locales.

### 3.2. Decisiones técnicas clave adoptadas durante la auditoría (Bloques 0 a 7)

| ID | Ámbito / Bloque | Problema real detectado | Decisión de ingeniería aplicada |
| :--- | :--- | :--- | :--- |
| **D-01** | Red Admin y Firewall (Bloques 3.4 y 7.2) | `cachyos-admin` opera temporalmente en `192.168.1.151` (`wlan0`) sin reserva DHCP `.50` aún aplicada. | Autorizar temporalmente `.151` junto a `.50` en `admin_mgmt` y `backup-pull`, exigir salvavidas automático `at now + 5 minutes` al activar `cluster.fw` y documentar su retirada tras fijar `.50`. |
| **D-02** | Cuentas SSH sin shell y PAM (Bloques 1.4 y 3.3) | `passwd -l` escribe `!` en `/etc/shadow`, haciendo que OpenSSH en Debian rechace `publickey` en `backup-pull` y `cfg-reader`; riesgo de perder backup PAM con globs. | Crear cuentas de servicio con `--disabled-password` / `usermod -p '*'` (`*` bloquea contraseña permitiendo llave SSH), guardar ruta exacta en `PAM_BAK` y cubrir IPv4-mapped IPv6 `(?:::ffff:)?<HOST>` en Fail2ban (`:memory:`). |
| **D-03** | Sintaxis `pve-firewall` y brecha LAN (Bloques 3.4 y 4.2) | El parser de `pve-firewall` rechaza `!+dc/lan_clients` en `[RULES]`; además `VM 200` podía alcanzar `192.168.1.1` (Router Digi) y `@hyperion` chocaba con el bloqueo LAN. | Reemplazar negaciones por secuencia explícita (`OUT ACCEPT` a `.11` → `OUT DROP -dest +dc/lan_clients` → `OUT ACCEPT`), retirar `udp/67` de `101.fw` y dejar `@hyperion` comentado hasta habilitar su regla dedicada. |
| **D-04** | Cadena de suministro y ACLs Tailscale (Bloque 2) | Instalaciones con `curl \| sh`, prefijo `./dist/` rompiendo `sha256sum -c` en AdGuard y `autogroup:admin` rechazado en `"tests"` de Tailscale. | Verificar binario de AdGuard normalizando `checksums.txt` con `awk`, instalar Tailscale vía repositorio APT firmado y usar identidades concretas placeholder en `"tests"` validando solo rutas `/32`. |
| **D-05** | Permisos POSIX ACL y PostgreSQL (Bloques 3.3, 4 y 5) | `setfacl -R -d` falla sobre ficheros regulares y aplicar ACLs recursivas sobre `/opt/stacks/immich` contaminaba `pgdata` (`0700`). | Desacoplar ACL de acceso (`setfacl -m`) y ACL por defecto (`find -type d -exec setfacl -m d:...`) y excluir `pgdata` con `-prune` para preservar intacto el modo `0700` de PostgreSQL. |
| **D-06** | Aislamiento en Immich (Bloque 5) | `immich-machine-learning` como `UID 1000` fallaba al escribir en `/.cache`, recibía `DB_PASSWORD` vía `.env` sin necesitarlo, y el test de red con `sh` (`/bin/dash`) daba falso positivo en `/dev/tcp`. | Definir `HOME=/cache`, `XDG_CACHE_HOME` y `MPLCONFIGDIR`, retirar `env_file` del contenedor ML, verificar tags reales en GHCR antes de fijar `.env` y auditar aislamiento con `docker network inspect` (`Internal=true`) + `bash -c`. |
| **D-07** | Gluetun BusyBox y `s6-overlay` (Bloque 6.2) | `qmcgaw/gluetun` usa BusyBox `wget` (sin flags GNU de cookies) y los contenedores `linuxserver/*` fallaban al hacer `chmod` sobre carpetas `1000:1000` sin `FOWNER`. | Reescribir el hook NAT-PMP en POSIX puro extrayendo `SID=` de `Set-Cookie:` en memoria con bucle de reintentos (sin ficheros en disco) y añadir `FOWNER` a `cap_add` en los servicios `linuxserver/*`. |
| **D-08** | Continuidad 3-2-1 anti-ransomware (Bloque 7) | SFTP en Hetzner no es `append-only` por sí solo; carrera `rw`/`ro` entre `vzdump` y Restic; `pull-homelab-backup.sh` contaba snapshots en destino local permitiendo propagar un `--delete` vacío. | Exigir Snapshot Plan automático en Hetzner Console como precondición bloqueante, coordinar `vzdump-ro-hook.sh` (en `/etc/vzdump.conf`) y `homelab-backup.sh` con `flock`, y auditar `REMOTE_SNAPS >= 1` en el origen remoto antes de autorizar `rsync --delete --max-delete=200` hacia `/mnt/hdd/backups-homelab/restic-repo`. |

---

## 4. Flujo de gobierno e impacto operativo

```mermaid
flowchart LR
    A[PDF Maestro Original<br/>+ Notas Día 1/2] --> B{Puerta de Auditoría<br/>Bloques 0 a 7}
    B -->|14 Erratas + Hallazgos OCR<br/>+ 9 Bloques Truncados| C[Tabla Canónica Única<br/>+ Decisiones D-01..D-08]
    C --> D[Validación Iterativa<br/>Fases 1 a 4]
    D -->|bash -n / sshd -t<br/>pve-firewall compile<br/>docker compose config| E[Manual Operativo Consolidado<br/>Fuente Única de Verdad .md]
    E --> F[Ejecución Segura en Host/VMs<br/>con Guardas y Rollback]
    F --> G[11 Capturas CAP-01..11<br/>Anonimizadas con Bloque Opaco]
