# Base Documental y Bibliografía Técnica · Fase 1.5

- **Fecha:** 2026-12-19
- **Fase:** Fase 1.5 — Preparación documental previa a la Fase 2
- **Estado:** Base documental compilada y estructurada en entorno local privado

---

## 1. Por qué existe una Fase 1.5 antes de avanzar al perímetro y servicios

Antes de desplegar nuevas capas de red, identidad o almacenamiento en producción, dediqué una iteración específica a construir una **base de conocimiento verificable**. El objetivo es evitar configuraciones copiadas sin criterio y respaldar cada ADR y despliegue futuro con **documentación oficial primaria** y **bibliografía de ingeniería de referencia**.

---

## 2. Metodología de documentación local

Para mantener un flujo ágil de estudio sin inflar ni comprometer este repositorio público, toda la documentación primaria se organiza en local dentro de una sección dedicada y separada del código publicado:

1. **Documentación oficial unificada en Markdown:** Descarga controlada de documentación oficial directamente desde sus fuentes canónicas — incluyendo el manual de administración de **Proxmox VE 9**, la documentación oficial de **Tailscale**, la documentación oficial de **Docker** y las guías técnicas de los servicios previstos para fases posteriores — consolidada en archivos buscables con manifiesto JSON de trazabilidad.
2. **Fuentes adaptadas para estudio asistido con NotebookLM:** Generación reproducible mediante script local de resúmenes estructurados y manifiestos versionados por fecha para cruzar arquitectura, redes, contenedores y almacenamiento sin alucinaciones ni fuentes obsoletas.
3. **Biblioteca técnica privada:** Colección local de libros de ingeniería de sistemas, Linux, redes TCP/IP, contenedores y ZFS excluida explícitamente mediante `.gitignore`.

---

## 3. Bibliografía técnica de referencia

Los siguientes títulos conforman la base bibliográfica consultada durante el diseño, operación y endurecimiento del Homelab:

| Título | Autoría | Área aplicada al proyecto |
| :--- | :--- | :--- |
| *The Practice of System and Network Administration, Volume 1* | Thomas A. Limoncelli, Christina J. Hogan, Strata R. Chalup | Operación de sistemas, diseño de servicios, gestión de cambios y criterio de producción |
| *Linux Bible* | Christopher Negus | Administración Linux, `systemd`, permisos, almacenamiento y endurecimiento base |
| *Efficient Linux at the Command Line* | Daniel J. Barrett | Flujo avanzado en shell POSIX, diagnóstico rápido y automatización por tuberías |
| *The TCP/IP Guide* | Charles M. Kozierok | Fundamentos profundos de direccionamiento, enrutamiento, DNS y protocolos de red |
| *Docker Deep Dive* | Nigel Poulton | Arquitectura de contenedores, aislamiento, redes virtuales y operación sobre la VM de aplicaciones |
| *FreeBSD Mastery: Advanced ZFS* | Michael W. Lucas y Allan Jude | Integridad de datos, diseño de pools, snapshots y resiliencia de almacenamiento |

---

## 4. Documentación oficial primaria consultada

- **Proxmox VE Administration Guide:** Referencia oficial del hipervisor, gestión de almacenamiento, LXC no privilegiados, KVM y *PCIe Passthrough*.
- **Tailscale Official Documentation:** Referencia completa sobre conectividad privada Zero Trust, *subnet routers*, ACLs y enrutamiento seguro.
- **Docker Official Documentation:** Referencia oficial sobre Docker Engine, Compose, seguridad de contenedores y redes aisladas.
- **Documentación oficial de servicios de fases siguientes:** Compilada localmente para preparar las Fases 2 a 5 conforme se vayan validando y documentando en sus respectivos ADRs.

---

## 5. Política de propiedad intelectual e higiene del repositorio

- **Cero distribución de material protegido:** Ningún libro en formato PDF o EPUB se sube ni se subirá jamás a GitHub; su exclusión está garantizada mediante reglas explícitas en `.gitignore` en el entorno privado.
- **Repositorio público ligero y trazable:** Tampoco se versionan copias masivas de documentación de terceros; este repositorio conserva únicamente decisiones de arquitectura, guías propias, bitácoras verificadas y referencias bibliográficas.

---

⬅️ Volver al [README principal](../../README.md) · 📘 [Guía BIOS F10](bios-gigabyte-b760m-proxmox-ve9.md) · 📝 [Bitácora Día 1](../logs/01-hardware-bringup-proxmox-install.md) · 📐 [ADR-001](../adr/ADR-001-proxmox-ve9-igpu-passthrough.md)
