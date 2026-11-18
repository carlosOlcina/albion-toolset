# Convenciones de Código y Estilo

> La predictibilidad y homogeneidad del repositorio son esenciales para la colaboración
> ágil entre agentes y desarrolladores humanos.

---

## 1. Lenguaje e Idioma

- **Código e Historial:** Todo el código fuente (nombres de variables, funciones, clases, constantes, archivos, tablas y columnas SQL), comentarios, documentación técnica interna y mensajes de commit deben escribirse en **inglés**.
- **Documentación de Gestión / Specs:** Los specs en `specs/` y bitácoras en `progress/` pueden redactarse en español si es el idioma de trabajo del equipo, manteniendo coherencia de términos.

---

## 2. Convenciones de TypeScript y React (`apps/app`, `packages/*`)

- **Tipado Fuerte y Estricto:**
  - `strict: true`, `noImplicitReturns: true`, `noUnusedLocals: true` (`tsconfig.base.json`).
  - Prohibido `any`. Usar `unknown` con *type guards* (`typeof`, `instanceof`, validadores).
  - Tipado explícito en firmas de funciones públicas y métodos exportados.
  - Usar `import type { ... }` para tipos puros.
- **Nombres e Identificadores:**
  - Interfaces, types y componentes React en `PascalCase` (`MarketOrder`, `CraftingCalculator.tsx`).
  - Constantes globales en `SCREAMING_SNAKE_CASE`.
  - Funciones, hooks (`use*`) y variables en `camelCase`.
  - Archivos no-componente en `kebab-case` (`price-calculator.ts`, `api-client.ts`).
- **Formato:** Seguir la configuración de `.prettierrc` y ESLint del workspace (`eslint.config.mjs`).

---

## 3. Convenciones de C#, ASP.NET Core `.NET 10` y SQL (`apps/api`)

- **Estilo C#:**
  - Namespaces *file-scoped* (`namespace api.Controllers;`).
  - Clases, records, métodos y propiedades públicas en `PascalCase`.
  - Parámetros y variables locales en `camelCase`; campos privados en `_camelCase`.
  - Respetar `<Nullable>enable</Nullable>` sin suprimir advertencias de nulabilidad arbitrariamente (`!`).
- **Capas y Datos:**
  - Controladores con `[ApiController]` y enrutado por atributos en `apps/api/Controllers/`.
  - Acceso a PostgreSQL mediante `IDbConnectionFactory` + consultas **Dapper parametrizadas** (prohibida la concatenación de strings en SQL).
  - Clientes externos con `Refit` y resiliencia mediante `Microsoft.Extensions.Http.Resilience`.
  - Verificar patrones oficiales `.NET 10` con la skill `aspnet-microsoft-docs` (`microsoft.docs.mcp`).
- **Migraciones SQL (`apps/api/Data/Scripts/`):**
  - Scripts embebidos ejecutados por DbUp (`DatabaseMigrator`), numerados secuencialmente: `NNN_PascalCaseDescription.sql` (ej. `009_CreateMarketOrdersTable.sql`).
  - Identificadores SQL (tablas, columnas, índices, tipos enum) en `snake_case`.

---

## 4. Estructura de Paquetes en Nx

- **Nomenclatura:** Todos los paquetes internos usan el ámbito del workspace `@org/<nombre>`.
- **Creación y Enlace:**
  - Generar nuevos paquetes o aplicaciones con la skill `nx-generate` (`@nx/js`, `@nx/react`).
  - Vincular paquetes internos usando la skill `link-workspace-packages` (mediante `pnpm`), sin parches manuales en `tsconfig`.
- **Dependencias Internas:** Declaradas con `"workspace:*"` cuando corresponda y respetando `@nx/enforce-module-boundaries`.

---

## 5. Convenciones de Testing

- **Ubicación y Herramientas:**
  - **Frontend / Paquetes TS:** Tests colocados junto al archivo o en `src/` con sufijo `.spec.ts(x)` o `.test.ts(x)` usando `Vitest` y `@testing-library/react`.
  - **Backend (`apps/api`):** Tests unitarios e integración automatizados en proyecto de test `.NET` conectado a Nx cuando se implementen features del backend.
- **Nomenclatura de Pruebas:**
  - Estilo descriptivo con comportamiento esperado:
    ```ts
    describe("PriceCalculator", () => {
      it("should calculate net profit when city bonus is applied", () => { ... });
      it("should throw InvalidTierError when tier is outside range", () => { ... });
    });
    ```
- **Cobertura:** Cada requirement `R<n>` del spec debe reflejarse en al menos una prueba unitaria o de integración verificable.

---

## 6. Manejo de Errores

- No usar excepciones genéricas sin contexto (`throw new Error("fail")`) ni capturar excepciones en bloques `catch` vacíos.
- Definir clases de error de dominio explícitas tanto en TypeScript como en C#.
- En `apps/api`, mapear errores de dominio y validación en los límites de transporte HTTP devolviendo códigos de estado semánticos (`400`, `404`, `409`, `500`) y respuestas estructuradas (`ProblemDetails`).
