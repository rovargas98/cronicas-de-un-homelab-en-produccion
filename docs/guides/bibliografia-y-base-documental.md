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

## 4. Documentación oficial unificada disponible en el repositorio

Como recurso abierto para la comunidad y cualquier persona que visite este portafolio, incluyo en [`docs/resources/`](../resources/) la compilación en archivo único Markdown de la documentación oficial de las principales herramientas del stack, lista para consulta offline o ingesta directa en NotebookLM:

| Archivo | Tecnología | Uso recomendado |
| :--- | :--- | :--- |
| [Tailscale-docs.md](../resources/Tailscale-docs.md) | Tailscale | Consulta offline completa de conectividad Zero Trust, *subnet routers* y ACLs |
| [Caddy-docs.md](../resources/Caddy-docs.md) | Caddy | Referencia de proxy inverso, TLS automático y Caddyfile |
| [Docker-docs.md](../resources/Docker-docs.md) | Docker | Referencia de Docker Engine, Compose, redes y seguridad de contenedores |
| [Authelia-docs.md](../resources/Authelia-docs.md) | Authelia | Referencia de autenticación multifactor, OIDC y control de acceso |
| [Restic-docs.md](../resources/Restic-docs.md) | Restic | Referencia de copias de seguridad cifradas, deduplicadas y verificación |
| [Jellyfin-docs.md](../resources/Jellyfin-docs.md) | Jellyfin | Referencia de servidor multimedia y aceleración por hardware |
| [Immich-docs.md](../resources/Immich-docs.md) | Immich | Referencia de gestión fotográfica autoalojada y aceleración de inferencia |
| [pve-admin-guide.pdf](../resources/pve-admin-guide.pdf) | Proxmox VE | Guía oficial de administración del hipervisor, LXC, KVM y almacenamiento |
| [MANIFEST.homelabdocu.json](../resources/MANIFEST.homelabdocu.json) | Manifiesto | Trazabilidad SHA-256, versiones y fuentes exactas de cada archivo |

### Paquete listo para NotebookLM en `docs/resources/notebooklm/`

Además de los archivos individuales, incluyo el paquete completo y reproducible adaptado para **Google NotebookLM** con su script generador [`fetch-docs.sh`](../resources/notebooklm/fetch-docs.sh), los índices de referencia y el manifiesto [`MANIFEST.json`](../resources/notebooklm/MANIFEST.json):

- [`authelia-oidc-mfa.md`](../resources/notebooklm/sources/authelia-oidc-mfa.md) — OIDC, MFA y control de acceso con Authelia.
- [`docker-hardening-compose.md`](../resources/notebooklm/sources/docker-hardening-compose.md) — Endurecimiento de Docker Engine y Compose.
- [`immich-jellyfin-hw.md`](../resources/notebooklm/sources/immich-jellyfin-hw.md) — Aceleración por hardware y operación de Immich y Jellyfin.
- [`restic-backups.md`](../resources/notebooklm/sources/restic-backups.md) — Copias de seguridad cifradas y deduplicadas con Restic y `rest-server`.
- [`zero-trust-containers-nat.md`](../resources/notebooklm/sources/zero-trust-containers-nat.md) — Arquitectura Zero Trust NIST SP 800-207, seguridad de contenedores NIST SP 800-190 y *NAT traversal*.
- [`zfs-openzfs-freebsd.md`](../resources/notebooklm/sources/zfs-openzfs-freebsd.md) — Documentación oficial de OpenZFS y manual ZFS de FreeBSD.

---

## 5. Política de propiedad intelectual e higiene del repositorio

- **Cero distribución de material protegido:** Ningún libro en formato PDF o EPUB se sube ni se subirá jamás a GitHub; su exclusión está garantizada mediante reglas explícitas en `.gitignore` en el entorno privado.
- **Documentación oficial abierta y sin datos sensibles:** Los archivos incluidos en `docs/resources/` proceden exclusivamente de documentación pública oficial en Markdown y no contienen credenciales, direcciones IP privadas ni notas internas del proyecto.

---

⬅️ Volver al [README principal](../../README.md) · 📘 [Guía BIOS F10](bios-gigabyte-b760m-proxmox-ve9.md) · 📝 [Bitácora Día 1](../logs/01-hardware-bringup-proxmox-install.md) · 📐 [ADR-001](../adr/ADR-001-proxmox-ve9-igpu-passthrough.md)
