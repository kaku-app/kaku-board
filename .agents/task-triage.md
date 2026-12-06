# Task triage — Guía de clasificación para agentes

Cuando Roberto describe una idea, bug o tarea nueva para OpenBoard / KakuBoard, el agente hace el triage completo y **propone la clasificación exacta** antes de crear la tarjeta (o la crea directo si Roberto ya dijo "agrega / procede"). El objetivo es quitar carga mental al humano: el agente consulta el tablero vivo, aplica las tablas de decisión y presenta una propuesta cerrada para aprobar o ajustar en una línea.

## Proceso (en orden)

1. **Leer el estado vivo del tablero:** llama a `list_projects` (y `list_tasks` en el proyecto candidato si hay riesgo de duplicado). Usa los nombres reales de proyectos, lanes, modules y labels que devuelve el tablero — nunca inventes nombres como existentes.
2. **Clasificar en los 6 ejes** usando las tablas de referencia abajo: Proyecto, Lane, Module (carril), Labels, Ruta (`Trivial / OS` vs `Ingeniería / WK+RV`), Tipo y Prioridad.
3. **Detectar nombres faltantes:** si la clasificación óptima requiere un `Module` o `Label` que aún no existe en el proyecto, márcalo explícitamente como **`[crear en app]`** en la propuesta (los agentes solo pueden asignar nombres existentes).
4. **Entregar la propuesta compacta** usando el formato final. Criterio de cierre: los 6 ejes cubiertos, sin duplicar tareas abiertas y con distinción clara entre nombres existentes y nombres por crear.

---

## Tablas de decisión

### 1. Lane de entrada (`Backlog` vs `To Do`)

| Señal de la petición | Lane |
| :--- | :--- |
| Idea futura, mejora de largo plazo, "después lo vemos", fricción anotada para otro momento | **`Backlog`** *(cold backlog)* |
| Bug que molesta ahora, ajuste inmediato del trabajo en curso, o algo que Roberto quiere ejecutar ya | **`To Do`** *(accionable ahora)* |
| Roberto pide ejecutarlo en este mismo turno | **`In Progress`** *(al iniciar)* |

### 2. Module (unidad de trabajo / carril)

Un **Module** agrupa tareas que pertenecen a una misma unidad de trabajo o frente activo (`NN · Nombre`, ej. `01 · Bootstrap Forks`).

| Caso | Decisión de Module |
| :--- | :--- |
| Idea fría en `Backlog` (sin fecha ni compromiso de ejecución) | **Sin módulo** (`null`) |
| Pertenece a un frente ya abierto en `list_projects` | **Usar módulo existente** (nombre exacto) |
| Abre un frente nuevo de 2+ tareas o un spec formal | **Proponer crear nuevo:** `NN · <Nombre corto>` `[crear en app]` |
| Fix puntual o tarea de 1 solo paso que no abre un frente nuevo | **Sin módulo** + label **`00 · Quick Fixes`** *(o el módulo activo si es bug directo de una tarea de ese módulo)* |

### 3. Labels (atributos estables — múltiples por tarea)

Cada label responde a un atributo estable (nunca a estado `backlog`/`doing`):

- **Repositorio / área:** reutiliza la label existente del proyecto (ej. `FORK-OPENBOARD`, `HOME-REPO`).
- **Quick fix / oneshot puntual:** añade **`00 · Quick Fixes`** cuando sea un ajuste rápido de 1 sola tarea.
- **Agente / escritorio Niri (opcional en ejecución):** si el proyecto tiene labels de tool (`agy`, `opencode`, `claude`, `codex`) o escritorio (`ws-2`…`ws-9`), añádelas al tomar la tarea.
- **Si falta una label útil:** propón el nombre exacto marcado como `[crear en app]` y ofrece crear la tarjeta mientras tanto con las labels ya existentes.

### 4. Complejidad y ruta de ejecución (`Trivial / OS` vs `Ingeniería / WK+RV`)

| Criterio | Ruta | Comportamiento esperado |
| :--- | :--- | :--- |
| Cambio acotado, reversible (`two-way`), 1–3 archivos, sin diseño arquitectónico ni migración de esquema (ej. ícono, docs, flag, config, ajuste CSS puntual) | **`Trivial (OS)`** | Ejecución directa en un paso, verificación liviana (`check` / `test`), sin `RV` formal ni spec previo. |
| Requiere decisiones de diseño/spec, toca esquema SQLite (`db.rs`), contratos MCP/CLI, lógica de estado, múltiples módulos o tiene riesgo de regresión | **`Ingeniería (WK + RV)`** | Primero `Investigating` / spec (o desglose en tickets bajo un Module), implementación por `WK`, pruebas reales y auditoría `RV` antes de `Done`. |

### 5. Tipo y prioridad (alineado con `/triage` de GitHub)

Mapeo de vocabulario entre GitHub (`skills`) y OpenBoard / KakuBoard:
- `bug` / `enhancement` → `Type` (`bug`, `feature`, `improvement`, `task`)
- `spec` padre → `Module` (`NN · Nombre`)
- `needs-triage` / `needs-info` → `Backlog` · `ready-for-agent` → `To Do` · `wontfix` → `Archive`

- **Tipo (`type`):**
  - `bug` → algo roto o que no coincide con lo esperado
  - `feature` → capacidad nueva visible para el usuario o agentes
  - `improvement` → mejora de UX, ergonomía o rendimiento sobre algo que ya existe
  - `task` → trabajo operativo, infra, CI, docs o configuración

- **Prioridad (`priority`):** decide la posición y el rol de la tarea en `Backlog` y `To Do`:

| Priority | Rol operativo | Cuándo asignarla |
| :--- | :--- | :--- |
| **`urgent`** | **Bloqueante hoy** | Rompe el flujo actual o impide avanzar en un carril abierto; interrumpe lo demás. |
| **`high`** | **`What's Next`** | Siguiente bloque prioritario a promover, handoff activo de sesión, o fricción diaria real. |
| **`medium`** | **Cola normal** | Valor claro, entra en orden normal después de *What's Next* sin prisa inmediata. |
| **`low`** | **`Maybe` (cold backlog)** | Ya evaluada; pulido menor, *nice-to-have* o idea que puede esperar semanas en frío. |
| **`none`** | **`needs-triage`** | Captura rápida sin evaluar todavía; al pasar por triage el agente la promueve a uno de los 4 niveles anteriores. |

---

## Formato de propuesta obligatoria

Cuando Roberto plantee una tarea sin especificar dónde va, responde primero con este bloque compacto antes de escribir (o junto a la creación si ya dio luz verde):

```text
Propuesta de clasificación:
- Proyecto:    <KEY> (<Nombre>)
- Lane:        Backlog | To Do
- Module:      <Nombre existente> | Ninguno | Nuevo: "NN · <Nombre>" [crear en app]
- Labels:      <existentes> (+ Nuevo: "<Label>" [crear en app], si aplica)
- Tipo / Prio: <bug|feature|improvement|task> · <low|medium|high|urgent>
- Ruta:        Trivial (OS) | Ingeniería (WK + RV) — <razón en 1 línea>
- Título:      <título corto e imperativo>
```
