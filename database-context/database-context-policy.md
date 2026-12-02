# Database Context Policy

## Allowed

- anonymized schema summaries
- table and field descriptions without private values
- relationship maps
- fixture templates
- migration notes without sensitive values

## Not Allowed

- raw database files
- raw SQL dumps
- credentials
- production data
- logs with private values

## Usage By Layer

| Layer | Allowed Use |
|---|---|
| Backend | contracts, integration fixtures, schema review |
| Frontend | payload shape and UI state mapping |
| Android | local persistence contracts and sync boundaries |
| MAUI | storage contract and platform adapters |
| QA | fixtures and traceability |

## Review Gates

- `data-schema-expert` reviews schema and mappings.
- `sync` reviews offline, retries and conflicts.
- `backend-api-expert` reviews API and server contracts.
- `security` reviews sensitive data and evidence handling.
