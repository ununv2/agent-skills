# Deliver config

Project facts for the `deliver` skill and its agents. Keep it short: the agents read it on every run.

## Branches
- Base branch: <e.g. dev>
- PR target: <e.g. dev>
- Branch name: <e.g. feat/<issue>-<slug>, per the branching ADR if one exists>

## Issue tracker
<e.g. "GitHub Issues via gh; see docs/agents/issue-tracker.md">

## Docs
- Design doc: <e.g. docs/TAD.md, or none>
- ADRs: <e.g. docs/adr/>
- Glossary: <e.g. CONTEXT.md, or none>
- UI rules: <e.g. apps/web/DESIGN.md, or none>

## Readiness checklist
docs/agents/production-readiness.md

## Checks (per app; never commands that write files, such as `--fix`)
- <app>: <typecheck> · <lint> · <test>
- e2e: <command>. Needs: <running servers, seeded data, ...>
- Schema changes: <how a migration must ship>

## Environment
<setup steps the orchestrator runs before stage 4, and safety rules: which database and services are local, which are shared and must never be written, env overrides>

## Known baseline gaps
<failures that already exist on the base branch, so agents do not blame the change for them>

## Extra skills (optional)
- deliver-ux: <project UX skills, e.g. a design-engineering or UI-library skill>
- deliver-architect: <project domain or architecture skills>
