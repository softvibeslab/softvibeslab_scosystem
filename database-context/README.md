# Database Context Neutral

This folder does not include real database files.

It provides policy and templates to connect curated or anonymized database knowledge when a team has permission.

## Included

- `database-context-policy.md`
- `anonymized-schema-template.md`
- `data-model-template.md`
- `database-feature-checklist.md`

## Excluded

- raw database files
- raw SQL dumps
- production data
- credentials
- private payloads

## How To Use

1. Read `database-context-policy.md` to know what is allowed to share.
2. Copy `data-model-template.md` and fill it with your own anonymized model.
3. Run `database-feature-checklist.md` during CP0-CP5.
4. Keep raw database files, real schema and raw SQL outside any shared package.
