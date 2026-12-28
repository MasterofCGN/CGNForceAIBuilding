# CGNForce AI FinallyCore

CGNForce AI FinallyCore is a modular monorepo for AI orchestration, artifact management, workflow automation and domain-specific worker applications.

## Quick start — Windows

Requirements: Windows 10/11 x64, Git, Docker Desktop using Linux containers, WSL2 and Docker Compose v2.

```powershell
git clone https://github.com/MasterofCGN/CGNForce-AI-FinallyCore.git
Set-Location CGNForce-AI-FinallyCore
git switch cgn/identity-install-hardening-20261228
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install-windows.ps1
```

The installer creates local secrets in `.env`, selects an available host port for the AI Center, builds the Compose services and prints the initial Artifact Hub owner credentials. Keep `.env` private.

## Local service endpoints

- Artifact Hub: http://localhost:3001
- CGN AI Center: http://localhost:<CGN_AI_CENTER_PORT> (default 3000; installer may select another available port)
- n8n: http://localhost:5678

Check service state with `docker compose ps` and logs with `docker compose logs --tail=100`.

## Developer setup

Requires Node.js 20+ and npm 10+.

```bash
npm install
npm run build
npm run typecheck
npm test
```

Apply `db/supabase/migrations/0001_init_cgn_core.sql` to the configured Supabase project before using database-backed AI Center endpoints.

## Architecture

- `apps/cgn-ai-center`: API gateway, authentication boundary, job dispatch and artifact registry routes.
- `apps/artifact-hub`: PostgreSQL-backed artifact catalog, version history and role-gated operations.
- `apps/control-panel`: operational dashboard.
- `packages/shared-types`: shared runtime contracts.
- `packages/worker-runtime`: worker callback utilities.
- `workers/*`: domain worker adapters.
- `workflows/n8n`: importable automation workflows.

## Implementation boundary

A successful build or running container does not mean every product capability is complete. Worker adapters are not AI inference engines. Real LLM/video providers, affiliate APIs, social publishing, cloud storage and mobile/desktop integrations require provider credentials, approved account permissions and further implementation. Supabase migrations must be applied and n8n workflows imported/configured before end-to-end jobs can run.

Never commit `.env`, service-role keys, JWT secrets, OAuth tokens or provider credentials. Local Docker deployment is not a hosted 24/7 cloud service.

## Project documentation

- [Thai Windows/local deployment guide](docs/LOCAL_RUN_TH.md)
- [Engineering handoff and verified status](docs/CGNFORCE_AI_FINALLYCORE_HANDOFF_TH.md)
- [n8n workflow bundle guide](workflows/n8n/README.md)
