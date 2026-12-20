# Crónicas de un Homelab en Producción

[![Proxmox VE 9](https://img.shields.io/badge/Hypervisor-Proxmox%20VE%209-E57000?style=flat-square&logo=proxmox&logoColor=white)](docs/adr/ADR-001-proxmox-ve9-igpu-passthrough.md)
[![Debian 13](https://img.shields.io/badge/OS-Debian%2013%20Trixie-A81D33?style=flat-square&logo=debian&logoColor=white)](docs/adr/ADR-001-proxmox-ve9-igpu-passthrough.md)
[![Docs as Code](https://img.shields.io/badge/Approach-Docs--as--Code-2EA44F?style=flat-square)](docs/adr/README.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)

Repositorio **Docs-as-Code** donde documento, decisión a decisión, el diseño, despliegue y operación de una infraestructura privada de tipo Homelab bajo estándares de producción: **Administración de Sistemas, Segmentación de Redes, Arquitectura Zero Trust y prácticas DevOps**.

> **Estado actual:** Proxmox VE 9.3-1 instalado y verificado sobre bare-metal en UEFI puro. En curso: sustitución de un HDD defectuoso detectado en la auditoría del Día 1 antes de aplicar el endurecimiento base del nodo.

---

## 🎯 Motivación y objetivos de ingeniería

Operar en primera línea dentro de grandes entornos corporativos aporta criterio sólido en diagnóstico, gestión de identidades e ITIL, pero la segregación de funciones restringe el acceso directo a capas críticas como hipervisores, cortafuegos, almacenamiento o planos de control.

Este proyecto nace para diseñar, implementar y operar **esa capa de infraestructura backend** bajo restricciones reales de hardware, consumo eléctrico y disponibilidad para usuarios activos en gestión fotográfica y streaming multimedia:

- **Arquitectura orientada a producción:** Aislamiento estricto entre plano de control, plano de red y cargas de aplicación.
- **Decisiones trazables:** Cada elección y compromiso técnico queda documentado mediante un **ADR**, *Architecture Decision Record*, detallando contexto, alternativas descartadas, decisión y riesgos.
- **Eficiencia de recursos:** Dimensionamiento ajustado a presupuesto finito, cuidado del ciclo de vida del hardware y consumo eléctrico sostenible en operación 24/7.

---

## 🖥️ Base de Hardware y Virtualización · Capítulo 1

| Componente | Especificación | Criterio de diseño |
| :--- | :--- | :--- |
| **CPU / iGPU** | Intel Core i5-14400 · UHD 730 | Aceleración por hardware con Quick Sync y OpenVINO mediante *PCIe Passthrough* hacia la VM de aplicaciones, evitando el consumo y coste de una GPU dedicada. |
| **Placa base** | Gigabyte B760M D3HP DDR4 · BIOS F10 | Conectividad SATA y M.2 suficiente para segregar sistema operativo, almacenamiento de datos y copias de seguridad. |
| **Memoria RAM** | 32 GB DDR4 | Capacidad dimensionada para hipervisor, contenedores LXC de red y una VM dedicada a contenedores. |
| **Chasis, PSU y disipación** | FSP S110-B · 650 W · DeepCool AG300 G2 | Validación térmica a 58 °C máx. bajo carga y margen eléctrico sobrado para operación 24/7. |
| **Hipervisor** | Proxmox VE 9 · Debian 13 Trixie | Hipervisor *bare-metal* Tipo 1 que aísla el plano de red en contenedores LXC no privilegiados del plano de aplicaciones en VM KVM. |

### Topología base

```mermaid
flowchart LR
    HW["Intel i5-14400 + UHD 730<br/>32 GB DDR4 · Gigabyte B760M"] --> PVE["Proxmox VE 9 · Tipo 1"]
    PVE --> CT101["CT 101 · AdGuard Home<br/>LXC · 512 MB RAM"]
    PVE --> CT102["CT 102 · Tailscale<br/>LXC · 512 MB RAM"]
    PVE --> VM200["VM 200 · Docker Core<br/>Debian 13 · 20 GB RAM · balloon=0"]
    HW -.->|"PCIe Passthrough · VFIO 00:02.0"| VM200
```

---

## 📐 Decisiones de Arquitectura y Guías Técnicas

| Documento | Descripción | Área | Estado |
| :--- | :--- | :--- | :--- |
| [ADR-001](docs/adr/ADR-001-proxmox-ve9-igpu-passthrough.md) | Hipervisor Proxmox VE 9 y Passthrough de iGPU UHD 730 | Hipervisor | ✅ Aceptada |
| [ADR-002](docs/adr/ADR-002-auditoria-manual-operativo-y-gobierno-docs-as-code.md) | Auditoría previa a producción, contrato operativo y gobierno Docs-as-Code | Gobierno / Docs-as-Code | ✅ Aceptada |
| [Guía BIOS F10](docs/guides/bios-gigabyte-b760m-proxmox-ve9.md) | Configuración 1x1 de BIOS Gigabyte B760M D3HP DDR4 para Proxmox VE 9 | Hardware / BIOS | ✅ Validada |
| [Bitácora Día 1](docs/logs/01-hardware-bringup-proxmox-install.md) | Bring-up hardware, instalación Proxmox VE 9.3-1 y diagnóstico de HDD defectuoso | Operación / Día 1 | ✅ Documentada |
| [Base Documental y Bibliografía](docs/guides/bibliografia-y-base-documental.md) | Metodología de documentación oficial, flujo NotebookLM y bibliografía técnica previa a la Fase 2 | Documentación / Fase 1.5 | ✅ Compilada |

Consulta el índice de decisiones en [docs/adr/README.md](docs/adr/README.md).

---

## 🗺️ Hoja de ruta técnica

- [x] **Fase 1 — Base sobre bare-metal:** Hardware, Proxmox VE 9, segmentación LXC/VM y *PCIe Passthrough* de iGPU — ver [ADR-001](docs/adr/ADR-001-proxmox-ve9-igpu-passthrough.md).
- [x] **Fase 1.5 — Base documental y bibliografía técnica:** Compilación local de documentación oficial, adaptación para estudio asistido con NotebookLM y bibliografía de ingeniería previa a la Fase 2 — ver [Base Documental y Bibliografía](docs/guides/bibliografia-y-base-documental.md).
- [ ] **Fase 2 — Acceso remoto y perímetro seguro:** Estrategia de conectividad privada sin exposición innecesaria hacia Internet.
- [ ] **Fase 3 — Publicación HTTPS y control de acceso:** Capa centralizada de entrada, cifrado y gestión de identidad.
- [ ] **Fase 4 — Almacenamiento y resiliencia:** Diseño de persistencia, rendimiento y continuidad ante fallos.
- [ ] **Fase 5 — Despliegue reproducible y verificación:** Plantillas sanitizadas, automatización y batería de pruebas de validación.

---

## 📁 Estructura del repositorio

```text
.
├── docs/
│   ├── adr/
│   │   ├── README.md                                                     # Índice de decisiones de arquitectura
│   │   ├── ADR-001-proxmox-ve9-igpu-passthrough.md                       # ADR-001: Proxmox VE 9 + iGPU UHD 730
│   │   └── ADR-002-auditoria-manual-operativo-y-gobierno-docs-as-code.md # ADR-002: auditoría previa y gobierno Docs-as-Code
│   ├── guides/
│   │   ├── bibliografia-y-base-documental.md        # Fase 1.5: metodología documental y bibliografía técnica
│   │   └── bios-gigabyte-b760m-proxmox-ve9.md       # Configuración 1x1 de BIOS F10 para Proxmox VE 9
│   ├── logs/
│   │   └── 01-hardware-bringup-proxmox-install.md   # Bitácora Día 1: bring-up, Proxmox 9.3 y diagnóstico HDD
│   └── resources/                                   # Documentación oficial unificada en Markdown, guía oficial Proxmox VE y paquete NotebookLM
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🔒 Política de seguridad del repositorio

- Este repositorio **nunca** contendrá credenciales, tokens, claves privadas, archivos `.env` reales ni información sensible de red o entornos corporativos.
- Tampoco se distribuyen libros protegidos por derechos de autor; ese material permanece exclusivamente en el entorno local de estudio. Los archivos en `docs/resources/` corresponden únicamente a documentación oficial pública compilada en Markdown.
- Las configuraciones publicadas en fases posteriores utilizarán exclusivamente plantillas sanitizadas como `.env.example` y dominios ficticios de documentación.
