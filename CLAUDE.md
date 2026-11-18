<!-- nx configuration start-->
<!-- Leave the start & end comments to automatically receive updates. -->

# General Guidelines for working with Nx

- For navigating/exploring the workspace, invoke the `nx-workspace` skill first - it has patterns for querying projects, targets, and dependencies
- When running tasks (for example build, lint, test, e2e, etc.), always prefer running the task through `nx` (i.e. `nx run`, `nx run-many`, `nx affected`) instead of using the underlying tooling directly
- Prefix nx commands with the workspace's package manager (e.g., `pnpm nx build`, `npm exec nx test`) - avoids using globally installed CLI
- You have access to the Nx MCP server and its tools, use them to help the user
- For Nx plugin best practices, check `node_modules/@nx/<plugin>/PLUGIN.md`. Not all plugins have this file - proceed without it if unavailable.
- NEVER guess CLI flags - always check nx_docs or `--help` first when unsure

## Scaffolding & Generators

- For scaffolding tasks (creating apps, libs, project structure, setup), ALWAYS invoke the `nx-generate` skill FIRST before exploring or calling MCP tools

## When to use nx_docs

- USE for: advanced config options, unfamiliar flags, migration guides, plugin configuration, edge cases
- DON'T USE for: basic generator syntax (`nx g @nx/react:app`), standard commands, things you already know
- The `nx-generate` skill handles generator discovery internally - don't call nx_docs just to look up generator syntax

<!-- nx configuration end-->

---

# Harness Engineering — Spec Driven Development (SDD)

> Este archivo es el **punto de entrada principal** para cualquier agente o desarrollador que trabaje en este monorepo.
> NO es una biblia de reglas estáticas: es un **mapa interactivo**. Lee progresivamente lo que necesites cuando lo requieras (*divulgación progresiva*).

---

## 1. Antes de empezar (Obligatorio)

1. Ejecuta la verificación base para comprobar el estado actual:
   ```bash
   pnpm nx run-many -t lint typecheck build
   ```
2. Lee `progress/current.md` para entender en qué estado concluyó la sesión anterior.
3. Lee `feature_list.json`. Toda nueva funcionalidad con `"sdd": true` está sujeta a **Spec Driven Development** (ver `docs/specs.md`).
4. Lee `docs/specs.md` antes de redactar, revisar o implementar cualquier spec o feature.

---

## 2. Mapa del Repositorio

| Archivo / Carpeta | Qué contiene | Cuándo consultarlo |
|---|---|---|
| `feature_list.json` | Lista canónica de features con estado (`pending`, `spec_ready`, `in_progress`, `done`, `blocked`) | Siempre, al comenzar la sesión |
| `progress/current.md` | Estado, notas de progreso y verificaciones de la sesión en curso | Siempre, al empezar y al actualizar avance |
| `progress/history.md` | Bitácora histórica append-only de sesiones completadas y cerradas | Para consultar contexto de decisiones pasadas |
| `specs/<feature>/` | Tríada SDD: `requirements.md` (EARS) + `design.md` + `tasks.md` | Antes y durante la implementación de la feature |
| `docs/specs.md` | Definición exhaustiva del ciclo SDD, sintaxis EARS y puertas humanas | Antes de redactar o validar un spec |
| `docs/architecture.md` | Arquitectura del monorepo Nx, capas permitidas y dirección de dependencias | Antes de diseñar o estructurar código |
| `docs/conventions.md` | Reglas de estilo, TypeScript/React, C#/.NET 10, SQL, testing y convenciones | Antes de escribir o refactorizar código |
| `docs/verification.md` | Protocolo de pruebas, comandos de Nx y matriz de trazabilidad | Antes de declarar una tarea o feature lista |
| `CHECKPOINTS.md` | Criterios objetivos de evaluación final (C1 a C6) | Para autoevaluación o revisión formal |
| `.agents/agents/` | Definiciones de agentes (`leader`, `spec_author`, `implementer`, `reviewer`, `commiter`, `secure-auditer`, `skill-generator`) | Para entender roles u orquestar subagentes |
| `.agents/skills/` & `.agents/plugins/` | Skills de workspace (`nx-workspace`, `nx-generate`, `nx-run-tasks`, `link-workspace-packages`, `monitor-ci`) y plugin `microsoft-docs` (`aspnet-microsoft-docs`) | Para operar Nx o verificar documentación oficial de .NET 10 |
| `apps/api/` | Backend ASP.NET Core `.NET 10` (`Controllers/`, `Services/`, `Entities/`, `Data/` con Dapper, Npgsql y DbUp) | Para implementar endpoints, lógica de negocio y migraciones SQL |
| `apps/app/` | Frontend web `@org/app` (React 19 + Vite 8 + React Router 6 + Vitest) | Para implementar interfaz de usuario y clientes HTTP |
| `packages/` | Librerías y paquetes compartidos reutilizables (`@org/*`) | Para implementar contratos, utilidades o componentes compartidos |
| `nx.json` | Configuración de plugins, targets por defecto, cacheo y generadores de Nx | Para revisar o ajustar pipelines de tareas |

---

## 3. Reglas Duras (No Negociables)

- **Una sola feature a la vez:** Prohibido mezclar cambios de múltiples tareas en una sola sesión.
- **No declares una tarea `done` sin pruebas verdes:** `pnpm nx run-many -t lint typecheck build test` debe finalizar con éxito absoluto.
- **No saltes la fase de spec:** Toda feature `"sdd": true` debe ser redactada por `spec_author` y aprobada por un humano antes de tocar código.
- **Respeta las dos puertas de aprobación humana:**
  1. *Puerta 1:* Pausa obligatoria en `spec_ready` (el humano aprueba el spec).
  2. *Puerta 2:* Pausa obligatoria tras el veredicto `APPROVED` del `reviewer` (el humano acepta la entrega).
- **Cierre con commits atómicos y Pull Request:** El `commiter` crea la rama `feat/<name>`, estructura commits semánticos bajo Conventional Commits, realiza push y abre la PR con GitHub CLI.
- **Documentación continua:** Registra el avance en `progress/current.md` en tiempo real, no al concluir.
- **Repositorio limpio:** Sin archivos temporales, sin código comentado y sin `console.log()` de depuración.
- **Consulta la documentación:** Si algo no está claro, busca en `docs/` (y en `microsoft-docs` para `.NET 10`) antes de asumir o inventar atajos.

---

## 4. Flujo de Trabajo Spec Driven Development (SDD)

```
pending → [spec_author] → spec_ready → ⏸ PUERTA 1: HUMANO APRUEBA → in_progress
       → [implementer → reviewer] → ⏸ PUERTA 2: HUMANO ACEPTA
       → [implementer: done] → [commiter: commits + PR]
```

1. El **`leader`** detecta la primera feature `pending` con `"sdd": true` en `feature_list.json`.
2. El leader invoca al subagente **`spec_author`**, quien crea `specs/<name>/{requirements.md, design.md, tasks.md}` y marca el estado como `spec_ready`.
3. **⏸ Puerta 1 (Pausa Humana):** El usuario revisa los documentos en `specs/<name>/` y emite su aprobación (o solicita cambios).
4. Tras la aprobación humana, el leader actualiza el estado a `in_progress` e invoca al **`implementer`**.
5. El implementer ejecuta secuencialmente las tareas de `tasks.md`, escribe las pruebas asociadas y marca cada tarea `[x]`.
6. El leader invoca al **`reviewer`**, quien valida la matriz de trazabilidad `R<n>` ↔ tests, el cumplimiento de `CHECKPOINTS.md` y ejecuta los comandos de Nx.
7. **⏸ Puerta 2 (Aceptación Humana):** Si el reviewer aprueba (`APPROVED`), el leader presenta el veredicto y consulta al humano mediante `ask_question` si todo está conforme.
   - Si el humano pide cambios: se reitera con implementer/reviewer (o spec_author si cambia el diseño).
8. Con el visto bueno humano, el implementer pasa el estado a `done` y traslada el informe a `progress/history.md`.
9. El leader invoca al subagente **`commiter`**, quien crea la rama `feat/<name>`, genera commits atómicos con Conventional Commits, realiza push y crea la PR contra la rama principal (`progress/pr_<name>.md`).

---

## 5. Protocolo de Cierre de Sesión

Antes de dar por concluida cualquier intervención:

1. Ejecuta:
   ```bash
   pnpm nx run-many -t lint typecheck build test
   ```
   Todo debe reportar éxito (verde).
2. Si la feature fue formalmente aceptada por el humano:
   - Estado `done` en `feature_list.json`.
   - Rama creada, commits atómicos generados y PR abierta mediante `commiter`.
   - Resumen de sesión trasladado de `progress/current.md` al final de `progress/history.md`.
   - `progress/current.md` restaurado con su plantilla en blanco.
3. El árbol de Git debe quedar en un estado limpio y predecible.

---

## 6. Procedimiento ante Bloqueos

- Si una herramienta, dependencia o comando produce un error inesperado, **no improvises un parche o workaround frágil**.
- Documenta con claridad el motivo exacto, el comando ejecutado y la traza en `progress/current.md`.
- Cambia el estado de la feature a `blocked` en `feature_list.json` y escala la situación al humano.

---

## 7. Estándares Universales de Código y Estilo

- **Idioma técnico:** Inglés en todo el código (variables, funciones, clases, tipos, SQL), comentarios y commits.
- **Simplicidad:** Priorizar la solución más simple y mantenible (KISS y YAGNI).
- **Tipado Fuerte:** TypeScript `strict: true` sin `any` en `apps/app` y `packages/*` (usar `unknown` y validación segura); C# `.NET 10` con `<Nullable>enable</Nullable>` estricto en `apps/api`.
- **Arquitectura Limpia:** Separación estricta entre capas de transporte/entrada (Controllers / UI) y lógica de negocio / acceso a datos.
- **Manejo de Errores:** Errores de dominio tipados y explícitos (`ProblemDetails` / códigos HTTP semánticos en backend); nunca suprimir errores ni capturar excepciones sin tratamiento adecuado.
