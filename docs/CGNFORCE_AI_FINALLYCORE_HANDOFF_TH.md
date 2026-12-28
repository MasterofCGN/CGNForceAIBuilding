# CGNForce AI FinallyCore — Engineering Handoff (TH)

Updated: 2026-12-28 (Asia/Bangkok)

## Canonical project identity

- Product/repository name: CGNForce AI FinallyCore
- Repository: https://github.com/MasterofCGN/CGNForce-AI-FinallyCore
- Stable baseline: `main`
- Current work branch for this change: `cgn/identity-install-hardening-20261228`
- Never force-push or write directly to `main`.

## Repository state inspected before this change

- Latest `main` commit inspected: `1613fb93147475d9def33974cb5e3f5998f234a4`.
- GitHub Actions CI run #70 for that commit completed successfully (run ID `52068114375`).
- The old `cgn/fullsystem-hardening` branch is divergent from main: 3 commits ahead and 9 behind at inspection. Do not merge or force-update it blindly.
- The `cgn/operations-followup-20261227` branch is one commit behind main; its operations workflow work has already been merged via PR #4.
- A new identity/install hardening branch was created from current main to avoid rewriting either main or the divergent branch.

## Product scope

1. CGN AI Center: API gateway, auth boundary, project registry and job dispatch.
2. Artifact Hub: artifact catalog, versions and role-gated operations.
3. Control Panel: operational view of modules, jobs and artifacts.
4. Workflow automation: n8n workflows and webhook integrations.
5. Domain workers: CGNFlow, CGNMeta, CGNReel and Feline Universe adapters.
6. Device management: MultiPhone capabilities, subject to real device integration.
7. Operations: health checks, queue/job visibility, logs, retries and deployment safety.

## Verified implementation boundaries

- Root README, Thai local deployment guide, Docker Compose, Windows installer, workspace package metadata and CI were inspected.
- CI run #70 for the current main commit passed.
- User reported that a Windows deployment was running in a previous installation session. That report is not an E2E verification of this repository's current branch.
- Supabase credentials and migration must be configured/applied before database-backed AI Center operations are considered connected.
- n8n workflow JSON must be imported, credentials configured and intended workflows published.
- Worker folders are adapters; they do not prove real inference, video generation, affiliate API access or social publishing.
- No claim of full-system or production readiness is justified until real integration and E2E tests pass.

## Immediate engineering work

1. Keep the product identity consistent in source, docs, installer, UI and logs.
2. Verify installer and Compose configuration with CI; never print secrets except the generated initial owner credential intended for first login.
3. Add service health checks and startup dependency conditions where the application supports them.
4. Add integration tests for Artifact Hub/PostgreSQL, AI Center/Supabase and AI Center/n8n callbacks.
5. Import and validate the n8n bundle in a disposable test environment.
6. Implement actual worker execution with bounded retries, idempotency, timeout and structured results.
7. Add backup/restore and Windows upgrade procedures.
8. Release only after a clean CI run and documented E2E evidence.

## Security and operating rules

- Never commit `.env`, database passwords, JWT secrets, webhook secrets, API keys or OAuth tokens.
- Preserve Docker Volumes during upgrades; never run `docker compose down -v` without explicit backup and approval.
- Do not bypass provider permissions, platform terms, login protections or 2FA.
- Work on a feature branch created from the latest main; preserve main.
- Read current file content and blob SHA before every update.
- Verify CI for the exact resulting commit before reporting success.
- Clearly distinguish implemented, configured, tested and merely planned capabilities.
