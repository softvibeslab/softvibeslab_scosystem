# TRUST 5 Checklist

> Language: **English** · [Espanol](trust5-checklist.md)

## Tested

- Tests written first: observed RED -> GREEN evidence for each task pair (`ftd.md` or
  `cp4-validation.md`), or a declared `Excepcion TDD: <reason>`.
- Manual evidence only as a declared exception, stating what was validated and how.
- Positive, negative and edge cases.
- Full suite green at closure, not only the new tests.
- Blockers documented.
- Verifiable: `install/verify-governance.* <root> --feature <folder> --strict`.

## Readable

- Clear names.
- Documentation in the agreed language.
- Code with understandable intent.

## Unified

- Respects the layered architecture.
- Does not duplicate contracts without reason.
- Uses ecosystem patterns.

## Secured

- No hardcoded secrets.
- No unnecessary private data.
- Inputs validated.
- Safe logs.

## Trackable

- Spec, ADR or decision log linked.
- Commit or ticket with reference.
- Evidence available.
