# Guía Técnica · Configuración de BIOS Gigabyte B760M D3HP DDR4 para Proxmox VE 9

- **Placa base:** Gigabyte B760M D3HP DDR4 · Chipset Intel B760, socket LGA1700, Realtek GbE LAN 1 Gbps, 2x M.2 PCIe 4.0 x4 y 4x SATA 6Gb/s
- **Procesador:** Intel Core i5-14400 · 10 núcleos: 6 P-cores + 4 E-cores, 16 hilos e iGPU Intel UHD Graphics 730
- **Refrigeración y chasis:** DeepCool AG300 G2 + caja FSP S110-B + fuente de 650 W
- **Versión de BIOS:** F10 estable · actualizada desde F9 mediante Q-Flash y *Load Optimized Defaults*
- **Sistema destino:** Proxmox VE 9 · `proxmox-ve_9.3-1.iso` con arranque UEFI puro

---

## 1. Documentación Oficial de Referencia

- **Soporte y descargas del modelo:** [Gigabyte B760M D3HP DDR4 — Soporte y Descargas](https://www.gigabyte.com/es/Motherboard/B760M-D3HP-DDR4/support)
- **Manual de usuario de la serie B760M:** [Manual de Usuario Gigabyte B760M Series](https://download.gigabyte.com/FileList/Manual/mb_manual_b760m-series_1004_e.pdf?v=bf1c07faac8f426532a61556211ed78f)
- **Guía de configuración BIOS Intel Serie 700:** [Guía BIOS Setup Intel 700 Series](https://download.gigabyte.com/FileList/Manual/mb_manual_intel700series-bios_e.pdf)
- **Guía de instalación rápida:** [Quick Installation Guide Gigabyte](https://download.gigabyte.com/FileList/Manual/mb_manual_installation-guide_12QM-100xR.pdf)

---

## 2. Ajustes 1x1 y Criterio de Ingeniería

### 2.1. Base y CPU · `Tweaker → Advanced CPU Settings` / `Save & Exit`

| Parámetro / Acción | Valor / Estado | Motivo de elección |
| :--- | :--- | :--- |
| **Load Optimized Defaults** | Ejecutar tras flashear a F10 | Garantiza un estado CMOS limpio y coherente con la nueva versión de firmware antes de aplicar cambios. |
| **Virtualización CPU · VT-x / VMX** | Activo por microcódigo / *Enabled* si aparece | Base necesaria para que KVM ejecute máquinas virtuales a velocidad nativa sin emulación por software `TCG`. En placas Intel 700 de Gigabyte no siempre figura con el nombre literal `VT-x`. |
| **Estados de energía CPU · C-States** | Habilitados · *C1E*, *C6/C7* | Permite que el i5-14400 reduzca frecuencia, voltaje y consumo en reposo en operación 24/7. |

### 2.2. Gráficos Integrados, PCIe, Red y Almacenamiento · `Settings → IO Ports`

| Parámetro / Submenú | Valor | Motivo de elección |
| :--- | :--- | :--- |
| **Internal Graphics** | **Enabled** · evitar *Auto* | Garantiza que la iGPU Intel UHD 730 y `/dev/dri` sigan disponibles en modo *headless* sin monitor conectado, imprescindible para Quick Sync en LXC o VMs. |
| **DVMT Pre-Allocated** | **128M** | Reserva un bloque inicial suficiente en memoria compartida para el *framebuffer* y la aceleración gráfica durante el arranque. |
| **Above 4G Decoding** | **Enabled** | Habilita direccionamiento MMIO de 64 bits por encima de 4 GB para dispositivos PCIe modernos y virtualización gráfica. |
| **Re-Size BAR Support** | **Enabled** | Permite a la CPU acceder de forma eficiente a regiones de memoria de dispositivos gráficos. Si en el futuro se añade *passthrough* de GPU dedicada y presenta conflictos, se revisará este ajuste. |
| **Above 4GB MMIO BIOS Assignment** | **Disabled** · temporal para Ventoy | Se mantiene desactivado solo para el primer arranque con Ventoy, evitando conflictos de reserva de memoria UEFI al cargar la ISO. Tras instalar Proxmox se vuelve a evaluar. |
| **OnBoard LAN Controller** | **Enabled** | Mantiene activa la interfaz Ethernet Realtek GbE LAN de 1 Gbps integrada, soportada de forma nativa en Proxmox VE 9 mediante `r8169`. |
| **Gigabyte Utilities Downloader** | **Disabled** | Impide que el firmware intente inyectar utilidades orientadas a Windows en el sistema. |
| **SATA Configuration / VMD setup menu** | SATA **Enabled**, VMD **Disabled** · AHCI | Evita encapsular discos tras Intel VMD/RST, facilitando el acceso directo de Proxmox y la lectura limpia de telemetría S.M.A.R.T. |

### 2.3. IOMMU y Consumo 24/7 · `Settings → Miscellaneous` y `Settings → Platform Power`

| Parámetro | Ruta | Valor | Motivo de elección |
| :--- | :--- | :--- | :--- |
| **VT-d** | `Settings → Miscellaneous` | **Enabled** | Activa la IOMMU de Intel para aislar DMA y habilitar *PCIe passthrough* hacia máquinas virtuales. |
| **Native ASPM** | `Settings → Platform Power` | **Enabled** | Delega al kernel Linux la gestión del ahorro energético PCIe ASPM para reducir consumo en operación continua 24/7. |
| **AC BACK** | `Settings → Platform Power` | **Always On** | Asegura el encendido automático del servidor al restablecerse la corriente tras un corte eléctrico. |

### 2.4. Arranque UEFI y Secure Boot · `Boot`

| Parámetro | Ruta | Valor | Motivo de elección |
| :--- | :--- | :--- | :--- |
| **CSM Support** | `Boot` | **Disabled** | Fuerza arranque **UEFI puro** y habilita correctamente las capacidades PCIe modernas. |
| **Secure Boot** | `Boot → Secure Boot` | **Disabled** | Facilita el arranque del instalador y evita bloqueos al cargar módulos de kernel o paquetes DKMS en el hipervisor. |

---

## 3. Verificación Post-Instalación en Proxmox VE 9

Comandos de solo lectura para confirmar desde la shell del hipervisor que el hardware y la BIOS quedaron operativos:

```bash
ls /sys/firmware/efi
grep -o vmx /proc/cpuinfo | head -n1
dmesg | grep -i -e dmar -e iommu
ls -la /dev/dri
lspci -nnk | grep -iA3 ethernet
```

---

⬅️ Volver al [README principal](../../README.md) · 📐 [ADR-001](../adr/ADR-001-proxmox-ve9-igpu-passthrough.md)
