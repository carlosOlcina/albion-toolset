---
name: aspnet-microsoft-docs
description: >-
  Use this skill whenever working on the ASP.NET Core backend in apps/api
  (controllers, endpoints, middleware, dependency injection, OpenAPI/Swagger,
  HttpClient resilience, Refit, configuration, authentication, or .NET 10 APIs).
  Directs the agent to verify official Microsoft documentation and code samples
  using the Microsoft Learn MCP server before implementing or refactoring .NET
  code.
---

# ASP.NET Core with Microsoft Learn MCP (`apps/api`)

When developing, debugging, or reviewing ASP.NET Core code in `apps/api`, use
the configured Microsoft Learn MCP server (`microsoft.docs.mcp`, registered in
Antigravity as `microsoft-docs_microsoft.docs.mcp`) as the primary source of
truth for .NET 10 and Microsoft package APIs.

## Project Stack Context (`apps/api`)

- **Framework**: ASP.NET Core on `.NET 10` (`net10.0`, `Microsoft.NET.Sdk.Web`)
- **API Style**: Attribute-routed controllers (`AddControllers()`, `MapControllers()`, `apps/api/Controllers/`)
- **OpenAPI / Docs**: `Microsoft.AspNetCore.OpenApi` + `Swashbuckle.AspNetCore`
- **HTTP Clients & Resilience**: `Microsoft.Extensions.Http.Resilience` + `Refit.HttpClientFactory`
- **Data Access**: `Npgsql`, `Dapper`, `dbup-postgresql` (`apps/api/Data/Scripts/*.sql`)

## Workflow

1. **Identify the Microsoft/.NET topic first**
   - Before writing or updating ASP.NET Core features (OpenAPI in .NET 10,
     `AddStandardResilienceHandler`, `ProblemDetails`, validation, filters,
     authorization, logging, configuration binding, etc.), query Microsoft Learn
     instead of relying on older .NET 6/7/8 patterns from memory.
2. **Search and fetch via the Microsoft Learn MCP server**
   - Because the Microsoft Docs MCP tools are lazy-loaded in Antigravity, read
     the server's tool schemas under
     `<appDataDir>\mcp\microsoft-docs_microsoft.docs.mcp\` first if needed,
     then invoke them with `call_mcp_tool` (`ServerName`:
     `"microsoft-docs_microsoft.docs.mcp"`).
   - Start with `microsoft_docs_search` (targeting `.NET 10` / `ASP.NET Core`) or
     `microsoft_code_sample_search` for concrete C# examples.
   - Follow up with `microsoft_docs_fetch` on the returned Microsoft Learn URL
     whenever you need complete setup steps, exact option types, or breaking
     changes.
3. **Apply changes following `apps/api` conventions**
   - Keep registrations in `apps/api/Program.cs`, controllers in
     `apps/api/Controllers/`, database helpers/migrations in `apps/api/Data/`,
     entities in `apps/api/Entities/`, and application services in
     `apps/api/Services/`.
   - Prefer `net10.0` APIs verified in Microsoft Learn over deprecated patterns.
4. **Verify via Nx**
   - Per the workspace `AGENTS.md` guidelines, run verification through the
     package manager's Nx CLI (for example `pnpm nx build api` or the relevant
     Nx target) after making changes.
