# ADR 0001 - Single Active Handover Per Team

**Status:** accepted  
**Date:** `2026-06-05`  
**Owner:** `Architecture (ARCH)`

## Context

Varios supervisores podrian crear handovers simultaneos para el mismo equipo, generando confusion en web y MAUI.

## Decision

Un solo handover con estado `active` por `team_id`; crear uno nuevo cierra el anterior como `superseded`.

## Validation

- Integration test `duplicate-active-handover` en `cp4-validation.md`.
