# Verificación — Demostración de Calidad y Funcionamiento

> Regla fundamental: **El agente no dice "funciona", lo demuestra con evidencia ejecutable.**
> Toda feature, refactor o fix termina con pruebas verificadas mediante **Nx**, nunca con afirmaciones verbales.

---

## 1. Niveles de Verificación

### Nivel 1 — Tests Unitarios y de Integración (Obligatorio)
- Cada función pública, componente, módulo o servicio dispone de pruebas que cubren:
  1. El camino feliz (*happy path*).
  2. Los casos límite (*edge cases*) y manejo de errores.
- Comando en el workspace:
  ```bash
  pnpm nx run-many -t test
  ```
  O para un proyecto específico:
  ```bash
  pnpm nx run <project-name>:test
  ```
  (Por ejemplo: `pnpm nx run @org/app:test`).

### Nivel 2 — Typecheck y Compilación (Obligatorio)
- Verificación estricta de tipos en TypeScript (`tsc --build`) y compilación de `.NET 10` (`dotnet build`) y bundles (`vite build`):
  ```bash
  pnpm nx run-many -t typecheck build
  ```

### Nivel 3 — Linting y Formateo (Obligatorio)
- Cumplimiento de reglas de ESLint, límites de módulos (`@nx/enforce-module-boundaries`) y ausencia de variables no utilizadas:
  ```bash
  pnpm nx run-many -t lint
  ```
- Comprobación de formato con Prettier/Nx cuando aplique:
  ```bash
  pnpm nx format:check
  ```

### Nivel 4 — Trazabilidad de Requirements (Obligatorio para SDD)
- Cada `R<n>` definido en `specs/<name>/requirements.md` debe estar explícitamente vinculado a al menos una prueba ejecutable.
- El implementador registra la tabla en `progress/impl_<name>.md`:
  ```markdown
  ## Trazabilidad R<n> ↔ Tests
  - R1: Cubierto por `apps/app/src/app/app.spec.tsx > should render ...`
  - R2: Cubierto por `apps/api.Tests/Services/MarketServiceTests.cs > Should_Return...`
  ```

---

## 2. Comandos de Verificación Completa

Antes de solicitar revisión al agente `reviewer` o al usuario humano:

```bash
pnpm nx run-many -t lint typecheck build test
```

Todos los targets ejecutados por Nx deben concluir en verde sin errores.

---

## 3. Anti-patrones Prohibidos

- ❌ "He agregado el código, ya debería compilar y funcionar": Falta ejecución y evidencia real de comandos Nx.
- ❌ Tests vacíos o que solo comprueban que no arroje excepción sin evaluar el resultado.
- ❌ Deshabilitar tests (`it.skip` / `test.skip` / `[Fact(Skip = ...)]`) o alterar aserciones para que pasen artificialmente.
- ❌ Marcar `done` en `feature_list.json` con targets de Nx fallidos.
- ❌ Silenciar warnings del linter o compilador con directivas `eslint-disable`, `// @ts-ignore` o `#pragma warning disable` sin justificación documentada.

---

## 4. Gestión de Fallos o Bloqueos

Si algún comando de verificación falla y no puede resolverse dentro del alcance de la tarea:
1. No inventes soluciones cosméticas ni modifiques specs sin aprobación.
2. Anota detalladamente el error en `progress/current.md`.
3. Establece el estado de la feature como `blocked` en `feature_list.json`.
4. Comunica el bloqueo al humano indicando comando ejecutado, salida del terminal y opciones de resolución.
