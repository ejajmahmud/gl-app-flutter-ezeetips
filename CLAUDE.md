# CLAUDE.md  -  EzeeTips
> Project-level rules. Layered ON TOP of vault-root CLAUDE.md at D:\AI Knowledge Base\.
> Keep under 150 lines. Refactor out if you need more.

## What this project is

Live tip calculator app published under Tenvaro  -  Flutter, iOS + Android.

Stack: Flutter (Dart), no backend, pure client-side calculation
Path: `E:\Projects\EzeeTips`
Status: `active`

## Project-specific conventions

- Single source of truth for tip math in lib/calc/  -  heavily tested
- Locale-aware currency formatting from day one (US, EU, etc.)
- Accessibility: must be usable with screen reader, large text, color blind modes
- Haptic feedback on calculation completion (subtle, not nagging)

## Decision table  -  when user asks X in this project, do Y

| Request | Agent / Skill / Action |
|---|---|
| "build the next feature" | [[Builder]] -> see `Skills & Rules/Agents/Projects/EzeeTips/` |
| "audit / check / review" | [[Auditor]] -> `EzeeTips/audit` project agent |
| "fix bug in <file>" | [[Writer]] -> edit `src/<file>` |
| "what's the API key for X" | check `Sources/api-keys.md` index, never paste real keys here |

## Stack

- See README.md "Stack" line
- Project agents owned by this project: `Skills & Rules/Agents/Projects/EzeeTips/`
- Vault skill: see `Skills & Rules/Skills/` for any project-specific skills

## Folder layout

Framework will define most of this once you run the init command (see README).
Treat the framework's structure as canonical; don't fight it.

## Secrets

- Local dev keys: `.env` in this folder (NEVER committed, NEVER in vault)
- Production keys: platform secret store (Workers Secret, EAS Secret, etc.)
- Master backup: 1Password / Bitwarden
- Reference index: `D:\AI Knowledge Base\Sources\api-keys.md`

## Anti-patterns (don'ts for this project)

- Don't add analytics that send any data off-device  -  privacy is the pitch
- Don't bloat the binary; this is a calculator, keep it tight
- Don't break parity between iOS and Android

## Status

Current focus:
Blockers:
Next milestone:

## Retrospective  -  lessons specific to this project

> Append after major work sessions. Don't dump every commit; only durable lessons.

-