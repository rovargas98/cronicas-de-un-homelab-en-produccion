# Bitácora Día 1 · Bring-Up Hardware, Proxmox VE 9.3-1 y Diagnóstico en Caliente

- **Fecha:** 2026-12-18
- **Fase:** Fase 1 — Base sobre bare-metal
- **Estado:** Proxmox VE 9.3-1 operativo · pendiente sustitución de HDD de 1 TB detectado como defectuoso en auditoría inicial

---

## 1. Resumen de la puesta en marcha

Con el hardware físico ensamblado y verificado térmicamente a **58 °C máximos bajo carga**, completamos la actualización de firmware a **BIOS F10 estable** y el despliegue inicial de **Proxmox VE 9.3-1** en modo UEFI puro sobre el SSD NVMe de sistema.

---

## 2. Incidencias reales encontradas y resolución

### 2.1. Fallo de arranque UEFI con Ventoy y `initrd` incompleto
- **Síntoma 1:** Al arrancar desde un pendrive genérico con Ventoy aparecía `can't allocate memory` / `ventoy read chunk empty failed`.
- **Síntoma 2:** Tras cambiar de USB y completar una primera instalación vía Ventoy, el primer arranque desde el SSD lanzó `Kernel panic: VFS: Unable to mount root fs on unknown-block` por `initrd` incompleto.
- **Resolución:** Grabación directa de `proxmox-ve_9.3-1.iso` con `dd` sin capas intermedias, verificando previamente el `SHA256SUMS` oficial. La instalación terminó limpia y arrancó al primer intento en UEFI puro.

### 2.2. Detección temprana de HDD defectuoso mediante logs del kernel
- **Síntoma:** Tras el primer arranque por SSH, el disco duro SATA de 1 TB no aparecía en `lsblk`, mientras que el NVMe de sistema y el HDD de 4 TB sí estaban operativos.
- **Evidencia en `journalctl -k -b`:**
  ```text
  ata7: SATA link up 6.0 Gbps
  ata7.00: failed to IDENTIFY (INIT_DEV_PARAMS failed, err_mask=0x80)
  ata7: limiting SATA link speed to 3.0 Gbps
  ata7.00: failed to IDENTIFY (INIT_DEV_PARAMS failed, err_mask=0x80)
  ```
- **Confirmación:** El puerto SATA levantaba enlace físico pero el disco fallaba el comando `ATA IDENTIFY` con `err_mask=0x80` acompañado de chasquido mecánico repetitivo en cabezales.
- **Decisión:** Descartar el disco antes de asignarle ningún rol y sustituirlo mañana antes de continuar con el endurecimiento del nodo. Auditar el kernel en el Día 1 evitó introducir un disco tocado en producción.

---

## 3. Verificación base del nodo Proxmox VE 9.3-1

Resultados comprobados en solo lectura por SSH tras el primer arranque:

| Verificación | Resultado observado | Estado |
| :--- | :--- | :--- |
| **Versión y kernel** | `proxmox-ve 9.3.0` · `pve-manager 9.3.1` · Kernel `7.0.14-30-pve` | ✅ |
| **Arranque UEFI** | `/sys/firmware/efi/efivars` presente | ✅ |
| **CPU y virtualización** | Intel Core i5-14400 · 16 hilos · `VT-x` / `vmx` activos | ✅ |
| **Microcódigo e IOMMU** | Microcódigo Intel `0x00000137` · `DMAR-IR` / `IOMMU` activos | ✅ |
| **iGPU integrada** | `00:02.0` · Intel Raptor Lake-S UHD Graphics · PCI ID `8086:a782` · driver `i915` | ✅ |
| **Interfaz Ethernet** | Realtek GbE · driver nativo `r8169` · `vmbr0 UP` | ✅ |
| **Sistema y almacenamiento** | NVMe 500 GB en `ext4` + `LVM-Thin` activos · HDD 4 TB a 6.0 Gbps · 28 GiB RAM libres | ✅ |
| **Disco SATA secundario 1 TB** | Fallo `ATA IDENTIFY` + chasquido mecánico · retirado para sustitución | ⚠️ |

---

## 4. Próximos pasos inmediatos

1. Sustituir el HDD de 1 TB y confirmar su enlace limpio a 6.0 Gbps y salud S.M.A.R.T.
2. Ejecutar la post-instalación de nodo único: repositorios `pve-no-subscription`, actualización del sistema, `intel-microcode`, parámetros `intel_iommu=on iommu=pt`, desactivación de `pve-ha-lrm`/`pve-ha-crm` y endurecimiento SSH con usuario administrativo dedicado.

---

⬅️ Volver al [README principal](../../README.md) · 📘 [Guía BIOS F10](../guides/bios-gigabyte-b760m-proxmox-ve9.md) · 📐 [ADR-001](../adr/ADR-001-proxmox-ve9-igpu-passthrough.md)
