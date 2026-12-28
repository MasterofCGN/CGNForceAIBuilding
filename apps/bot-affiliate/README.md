# CGN Bot Affiliate

Standalone desktop and worker module within CGNForce AI FinallyCore.

- Module ID: `cgn.bot-affiliate`
- Package version: `1.0.1`
- Runtime target: Tauri 2 + React, FastAPI, PostgreSQL, Redis/RQ, APScheduler and Docker Compose

## Integration status

This directory currently contains the module manifest and integration handoff. It is not yet a complete installable source package.

## Planned runtime scope

- Account registration/login with JWT
- Product and campaign catalog
- Content draft generation and approval gate
- Scheduled queue, worker and scheduler processes
- Database migrations and deployment configuration
- Windows setup and automated backend checks

## Activation boundary

Live affiliate product discovery, deeplink generation, social publishing, AI-provider generation and real sales reporting require approved provider access, official API/OAuth credentials and provider-specific adapters. Publishing must remain disabled until those adapters are configured and tested. A source-code push does not deploy a cloud server or guarantee 24/7 uptime.

## Secrets

Never commit `.env`, API keys, OAuth secrets, database passwords or JWT secrets. Use server-side environment variables or a secret manager.
