# ADR-001: Hipervisor Proxmox VE 9 y Passthrough de iGPU UHD 730

- **Estado:** Aceptada
- **Fecha:** 2026-12-13
- **Área:** Hipervisor y Virtualización

---

## 1. Contexto

Se requiere un hipervisor bare-metal (Tipo 1) sobre hardware doméstico (`Intel Core i5-14400`, `32 GB DDR4`) que aísle red crítica, servicios Docker y almacenamiento, aprovechando la aceleración por hardware (Quick Sync y OpenVINO) sin sobrecarga gráfica ni el coste energético de una GPU dedicada.

## 2. Opciones consideradas

| Opción | Pros | Contras |
| :--- | :--- | :--- |
| **Proxmox VE 9 (KVM + LXC)** | Debian 13, ZFS nativo, `pve-firewall`, consola web, comunidad enorme | En nodo único hay que desactivar `corosync`/`pve-ha-*` |
| **VMware ESXi** | Estándar clásico empresarial | Licenciamiento y soporte limitado para hardware de consumo |
| **Docker directo en bare-metal** | Mínima sobrecarga | Sin aislamiento de kernel entre red crítica y aplicaciones |

## 3. Decisión

Elegimos **Proxmox VE 9 (Debian 13 Trixie)** con dos contenedores LXC ligeros (`CT 101` AdGuard y `CT 102` Tailscale, 512 MB RAM cada uno) y una **VM KVM 200** (Debian 13, 12 vCores, 20 GB RAM fija con `balloon=0`) con **PCIe Passthrough** de la iGPU Intel UHD 730 (`00:02.0`).

## 4. Flujo / impacto

```mermaid
flowchart LR
    HW["i5-14400 + UHD 730"] --> PVE["Proxmox VE 9 (Tipo 1)"]
    PVE --> CT101["CT 101 AdGuard (512 MB)"]
    PVE --> CT102["CT 102 Tailscale (512 MB)"]
    PVE --> VM200["VM 200 Docker (20 GB, balloon=0)"]
    HW -.->|"VFIO PCIe 00:02.0"| VM200
```

## 5. Consecuencias

- ✅ **Positivas:** aislamiento real de kernel para Docker, arranque rápido de DNS/VPN y aceleración QSV y OpenVINO nativa.
- ⚠️ **Negativas / riesgos:** al aislar `i915`/`xe`, la salida HDMI física se congela tras GRUB (mitigado con protocolo de rescate `modprobe.blacklist=vfio_pci`). Plan B: LXC con bind mount `/dev/dri`.
- 🔁 **Reversibilidad:** alta (configuración aislada en GRUB/VFIO).

---

⬅️ Volver al [Índice de ADRs](README.md) · 🏠 [README principal](../../README.md)
