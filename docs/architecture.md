# Arquitectura del Workspace — Estándares y Principios

> Este documento define el estándar de ingeniería y arquitectura del monorepo **Nx**.
> Todos los agentes y desarrolladores evalúan y construyen código conforme a estas directrices.

---

## 1. Principios del Monorepo Nx

1. **Gestión con `pnpm` Workspaces y Nx:**
   - La raíz orquesta la ejecución, dependencias del grafo y caché de tareas con `nx` (`nx.json`).
   - Todas las tareas se ejecutan siempre a través de Nx con `pnpm`:
     - Workspace completo: `pnpm nx run-many -t lint typecheck build test`
     - Proyecto individual: `pnpm nx run <proyecto>:<target>` (ej. `pnpm nx run @org/app:test`, `pnpm nx run api:build`)
     - Proyectos afectados: `pnpm nx affected -t lint typecheck build test`
   - Para explorar proyectos, targets y grafo de dependencias, consultar la skill `nx-workspace`. Para scaffolding de apps o librerías, invocar la skill `nx-generate`.

2. **Organización de Espacios:**
   ```
   albion-tool/
   ├── apps/
   │   ├── api/            # Backend ASP.NET Core (.NET 10, project: api)
   │   └── app/            # Frontend React 19 + Vite 8 (project: @org/app)
   ├── packages/           # Librerías y paquetes TypeScript compartidos (@org/*)
   ├── specs/              # Especificaciones SDD (requirements, design, tasks)
   ├── progress/           # Bitácora de sesión actual e historial histórico
   ├── docs/               # Documentación y estándares del arnés
   ├── nx.json             # Configuración de plugins, targets y caché de Nx
   └── package.json        # Configuración raíz de dependencias y tooling JS/TS
   ```

3. **Flujo y Fronteras de Dependencias:**
   - **`apps/*` pueden importar `packages/*`**.
   - **`packages/*` pueden importar otros `packages/*`** (en orden acíclico, respetando `@nx/enforce-module-boundaries` en `eslint.config.mjs`).
   - **Prohibido:** Una `app` NUNCA puede ser importada por otra `app` o por un `package`.
   - **Prohibido:** Dependencias circulares entre paquetes o enlaces manuales fuera del gestor de paquetes (usar la skill `link-workspace-packages` cuando se conecten paquetes internos).

---

## 2. Capas y Responsabilidades

### Backend (`apps/api` — ASP.NET Core `.NET 10`)
- **`Controllers/`:** Transporte HTTP, enrutado por atributos (`[ApiController]`), validación de entrada, documentación OpenAPI/Swagger (`Microsoft.AspNetCore.OpenApi` + `Swashbuckle.AspNetCore`) y transformación de errores a respuestas semánticas (`ProblemDetails`). Nunca contienen lógica de negocio ni SQL directo.
- **`Services/`:** Lógica de negocio y casos de uso; clientes HTTP externos configurados con `Refit.HttpClientFactory` y `Microsoft.Extensions.Http.Resilience`.
- **`Entities/`:** Modelos y entidades de dominio.
- **`Data/`:** Acceso a datos y migraciones:
  - `IDbConnectionFactory` / `NpgsqlConnectionFactory` y consultas SQL parametrizadas con `Dapper` + `Npgsql` (sin ORM pesado).
  - `DatabaseMigrator` con `dbup-postgresql` ejecutando scripts SQL embebidos desde `apps/api/Data/Scripts/*.sql`.
- **`Program.cs`:** Registro de dependencias, middlewares y arranque de la aplicación.

### Frontend (`apps/app` — `@org/app`, React 19 + Vite 8 + React Router 6)
- **Presentación y Rutas:** Páginas, componentes React, gestión de estado de cliente y consumo tipado de la API.
- **Consumo:** Consume contratos, utilidades o componentes compartidos definidos en `packages/*`.
- **Testing:** Tests unitarios y de componentes con `Vitest` y `@testing-library/react`.

### En Paquetes Compartidos (`packages/*` — `@org/*`)
- **Contratos y Modelos:** Schemas de validación, interfaces, DTOs y tipos compartidos.
- **Lógica de Dominio / Utilidades:** Transformadores, cálculos puros y helpers reutilizables.
- **UI Compartida:** Componentes React reutilizables con sus propios tests y configuraciones.

---

## 3. TypeScript, C# y Calidad de Código

- **TypeScript (`apps/app` y `packages/*`):**
  - `strict: true` activado en `tsconfig.base.json`.
  - Sin `any`: utilizar `unknown` con *type narrowing* o genéricos tipados.
  - Imports limpios usando nombres de paquete `@org/*`, evitando rutas relativas inter-paquete.
- **C# / `.NET 10` (`apps/api`):**
  - `<Nullable>enable</Nullable>` y `<ImplicitUsings>enable</ImplicitUsings>` habilitados.
  - Verificar APIs y patrones modernos de `.NET 10` mediante el plugin `microsoft-docs` (skill `aspnet-microsoft-docs`) antes de implementar cambios nuevos.
  - Errores de dominio explícitos y manejo uniforme en los límites HTTP.

---

## 4. Qué NO Hacer

- ❌ NUNCA crear imports cruzados entre aplicaciones en `apps/`.
- ❌ NUNCA mezclar lógica de negocio o SQL directo dentro de `Controllers/` o componentes React.
- ❌ NUNCA utilizar `console.log()` ni trazas de depuración huérfanas en código productivo.
- ❌ NUNCA commitear código sin tests asociados que garanticen la funcionalidad.
- ❌ NUNCA saltarse Nx ni modificar manualmente `tsconfig` paths para evitar `@nx/enforce-module-boundaries`.
