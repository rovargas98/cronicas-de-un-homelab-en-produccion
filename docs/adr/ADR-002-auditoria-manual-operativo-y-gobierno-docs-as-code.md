# ADR-002: Auditoría Previa a Producción, Contrato Operativo y Gobierno Docs-as-Code

- **Estado:** Aceptada
- **Fecha:** 2026-12-20
- **Área:** Gobierno Operativo y Docs-as-Code

---

## 1. Contexto

Al consolidar el diseño inicial del Homelab en un manual PDF de referencia y contrastarlo contra el servidor real desplegado en la Fase 1, aparecieron dos riesgos críticos habituales en proyectos de infraestructura:

- **Deriva documental frente al hardware real:** diferencias entre especificaciones proyectadas y componentes finalmente validados en bare-metal, como la sustitución de un HDD defectuoso detectado por `ATA IDENTIFY`, el modelo exacto de NVMe, la potencia de la fuente y el ajuste `Re-Size BAR = Disabled` en BIOS F10.
- **Errores de extracción y fragmentos truncados:** al pasar documentación desde PDF a texto aparecían comandos partidos entre líneas, indentaciones YAML perdidas, flags incompletos y bloques de firewall o servicios cortados a mitad de página que podían provocar fallos de despliegue o pérdida de acceso administrativo.

Ejecutar un manual sin una puerta de calidad previa contradice el objetivo de operar el Homelab bajo estándares reales de producción.

## 2. Opciones consideradas

| Opción | Pros | Contras |
| :--- | :--- | :--- |
| **Ejecutar el manual original y corregir sobre la marcha** | Arranque más rápido en apariencia | Alto riesgo de *lockout* en SSH o firewall, deriva entre notas y hardware real, y documentación poco fiable |
| **Reescribir el manual sin auditoría formal previa** | Mejora la redacción general | Riesgo de rellenar bloques truncados a ciegas y arrastrar contradicciones silenciosas entre secciones |
| **Auditoría previa, Tabla Canónica Única y Contrato de Bloque Operativo** | Elimina errores bloqueantes antes de tocar producción, garantiza trazabilidad real y estandariza rollbacks y anonimización | Requiere una iteración inicial de saneamiento documental antes de avanzar a la Fase 2 |

## 3. Decisión

Adoptamos un **gobierno Docs-as-Code con puerta de auditoría previa** y promovemos la versión auditada del manual operativo como **Fuente Única de Verdad**, regida por cinco reglas obligatorias:

1. **Saneamiento previo por severidad:** clasificar y resolver erratas de sintaxis, rutas, permisos, `fstab`, firewall y YAML/JSON con severidad *Bloqueante* o *Alta* antes de ejecutar cambios sobre el nodo.
2. **Tabla Canónica Única:** congelar un único identificador oficial por cada componente físico verificado, interfaz de red, repositorio APT en formato deb822 y ruta de almacenamiento o respaldo.
3. **Contrato de Bloque Operativo:** todo procedimiento debe incluir obligatoriamente *Precondiciones*, *Comandos verificados*, *Salida esperada*, *Rollback* y *Captura requerida*.
4. **Prohibición de rellenos a ciegas:** cualquier bloque truncado o dependiente de hardware aún no instalado se marca explícitamente con `[COMPLETAR_VERIFICADO]` hasta validarse sobre el host real.
5. **Protocolo de anonimización e higiene pública:** ocultar con bloque sólido opaco tokens, claves privadas, hashes, correos y números de serie en capturas, manteniendo libros con derechos de autor y notas privadas fuera del repositorio público.

## 4. Flujo / impacto

```mermaid
flowchart LR
    V1["Manual v1 · Diseño inicial"] --> AUD["Auditoría de erratas<br/>Bloqueante / Alta"]
    AUD --> CAN["Tabla Canónica Única<br/>Hardware y Red reales"]
    CAN --> CON["Contrato de Bloque Operativo<br/>Precondiciones · Comandos · Rollback"]
    CON --> V2["Manual Operativo v2<br/>Fuente Única de Verdad"]
    V2 --> PUB["Repo Público Docs-as-Code<br/>Anonimizado y trazable"]
```

## 5. Consecuencias

- ✅ **Positivas:** cero comandos rotos por saltos de línea, prevención explícita de *lockout* administrativo mediante ventanas temporales y rollback, total coherencia entre hardware real y documentación, y un estándar auditable de portafolio profesional.
- ⚠️ **Negativas / riesgos:** añade disciplina y tiempo de revisión antes de cada fase; cualquier cambio futuro de hardware o red obliga a actualizar primero la Tabla Canónica Única.
- 🔁 **Reversibilidad:** alta; es una política documental y operativa que evoluciona mediante nuevos ADRs conforme madure el Homelab.

---

⬅️ Volver al [Índice de ADRs](README.md) · 🏠 [README principal](../../README.md)
