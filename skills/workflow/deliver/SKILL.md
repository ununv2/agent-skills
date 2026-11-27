---
name: deliver
description: Take one feature from idea or issue to a reviewed, tested PR. Spec and design with the human in this session, then an implementer agent builds and an isolated reviewer agent reviews in a loop, then the human accepts with a risk-based review guide.
disable-model-invocation: true
---

# Deliver

Run one issue through five **stages**. You (the main session) are the orchestrator. You talk to the human; the agents do not.

| # | Stage | Who | Human gate |
|---|-------|-----|------------|
| 1 | Spec | you, with the human | approve the spec before the issue is created |
| 2 | Design | `deliver-architect` (+ `deliver-ux` when UX is open) | approve the design |
| 3 | Brief | you | approve the brief: **the last gate before code** |
| 4 | Build ⇄ Review | `deliver-implementer` ⇄ `deliver-reviewer` | none, unless they escalate |
| 5 | Accept | the human, with the Human review guide | accept, or request changes |

The human reviews by risk, not line by line: most effort goes into gates 1–3, and gate 5 takes about 10–15 minutes.

**Agent names:** installed with `scripts/link.sh`, the agents are `deliver-architect`, `deliver-ux`, `deliver-implementer` and `deliver-reviewer`. Installed as the `workflow` plugin, they carry the plugin prefix (`workflow:deliver-reviewer`).

**State** lives in `.scratch/deliver/<id>/` (gitignore `.scratch/`), where `<id>` is the issue number. The files are `brief.md`, `design.md`, `log.md` and `review-guide.md`. On start, if the folder exists, read `log.md` and resume at the first unfinished stage.

## 0. Setup and size check

**Project config.** Read `docs/agents/deliver.md`. It holds this project's branches, issue tracker, doc paths, readiness checklist, check commands, environment rules and known baseline gaps. If it is missing, build it with the human from [config-template.md](config-template.md). If `docs/agents/production-readiness.md` is missing, adapt [production-readiness-template.md](production-readiness-template.md) to the project's stack. Show both drafts and write them only after the human says yes.

**Size check.** If the change is small (about 50 lines or less, one module) and touches no high-risk area (auth, payments, webhooks, uploads, schema), say so and offer to do it directly in this session. The pipeline costs about 0.4–0.6M tokens; a small change does not need it.

## 1. Spec

Skip this stage when the argument is an existing issue that already has acceptance criteria.

1. Use `grilling` only on real gaps: scope, edge cases, who may do what, failure behavior. Ask one question at a time.
2. Read the `to-spec` skill file (`.claude/skills/to-spec/SKILL.md` in the project, else `~/.claude/skills/to-spec/SKILL.md`) and write the spec with its template. List the user stories that change behavior; do not pad the list. Add **Given/When/Then** acceptance criteria.
3. Show the spec and the exact command that creates the issue (per the issue tracker in the config). Run it only after the human says yes.

## 2. Design

Start `deliver-architect` with the issue number. Start `deliver-ux` in parallel only when the issue leaves real UX decisions open (layout, states, motion, components). When the issue already fixes the UX, skip `deliver-ux` and let the brief carry the issue's UX rules. Skip a track that the issue does not touch, and write `Skipped: <reason>` in `design.md`.

When a draft returns, save it to `design.md`. Show the human a summary of 15 lines or less: contracts, data changes, readiness decisions and open questions. Show the full draft only when asked. Resolve open questions with the human. When the human approves a doc, an ADR or a glossary entry, write it yourself from the approved draft, at the paths in the config. Do not resume the agent for this: a resume re-sends its whole context.

## 3. Brief

Write `brief.md`. It is the implementer's whole world, so make it complete and short:

```markdown
# Brief #<issue> — <title>
Issue: <url> · Base: <sha> · Branch: <per config>
Design with exact values: .scratch/deliver/<id>/design.md (read a section only when this brief points to it)
## Acceptance criteria
- AC1 Given … when … then …
## Design
<contracts, data changes and flow, copied from design.md: only what the build needs>
## Files
- Change: <paths>  · Exemplars to copy: <paths>
## Test seams
- AC1 → <seam, e.g. unit test on OrderService.create>
## Readiness in scope
Checklist: <path from config>. <item ids in scope, with N/A reasons for the rest>
## Security-sensitive code (only when the change has it)
<the safe pattern to use, e.g. "parse with new URL, then allowlist same-origin paths" for redirects; and the attack inputs the implementer must prove in a table before the first commit>
## Environment
<the config's environment rules that this change needs; what the orchestrator already set up>
## Checks (only for apps the change touches, copied from the config)
- <app>: <typecheck> · <lint> · <test>
- e2e: <command and what it needs>
- Known baseline gaps: <failures that exist before this change, from the config>
```

Create the branch from the base. Show the human the brief and ask for approval. Do any environment setup the config asks for yourself, before stage 4: it is cheaper than an agent doing it. After this gate, run stage 4 without stopping, unless an agent escalates.

## 4. Build ⇄ Review loop

1. Start `deliver-implementer`: "Issue #<id>, round 1. Brief: .scratch/deliver/<id>/brief.md."
2. If its report shows a failing check, send the failure back. After 2 failed tries, escalate to the human.
3. Start `deliver-reviewer`: "Issue #<id>, round 1, base <base sha>. Brief: .scratch/deliver/<id>/brief.md." Add the implementer's "Deviations from brief" lines as claims to check. The reviewer verifies them against the diff and lists them in section 3 of the guide.
4. On **PASS**, go to stage 5. On **CHANGES REQUIRED**, send only the blocking findings, verbatim. Do not send should-fix items or nits. For each agent, choose fresh or resume:
   - **Fresh (the default for later rounds):** start a new agent of the same type. Give it the round number, the head sha, the brief path and the findings (implementer), or the delta range and the open findings (reviewer). Fresh cost grows with the size of the task (~30K for a small fix).
   - **Resume with `SendMessage`:** only when the next round needs much of the earlier exploration, such as a large rework of the same files. Resume cost grows with the agent's history (~80K+ even for a 3-line fix).
5. **Disputes:** when the implementer disputes a finding, send its evidence to the reviewer once. If the reviewer still holds the finding, escalate to the human with both sides in 6 lines or less, and let the human decide.
6. **Stop after 3 review rounds.** If blocking findings remain, escalate with the open findings.
7. **If a resume fails** (the session restarted, so the agent's transcript is gone), start a fresh agent as in step 4.
8. **For security-sensitive code, ask for proof in every round, starting with round 1:** the implementer runs a table of attack inputs and safe inputs before it commits, and pastes the output. The reviewer tries to break the code once more with its own inputs.
9. **Verify surprising claims yourself** when it is cheap (one command): a pre-existing failure, a claimed vulnerability, a SQL statement. Do not pass an unverified claim on as fact.

After each agent report, append to `log.md`: stage, round, head sha, verdict and open finding ids.

## 5. Accept

The reviewer's PASS report ends with a **Human review guide**. Save it to `.scratch/deliver/<id>/review-guide.md`. If the last PASS came from a delta review, make sure the guide covers the whole diff from the base, not only the last delta.

Show the human the report below, with the guide in full. Then ask for one answer:

- **accept:** push the branch and open a PR to the config's PR target, with the repo's PR template if it has one. Put the guide in the description. The human merges it.
- **change: \<comment\>:** each comment becomes a blocking finding (`H<n>`) for one fresh implementer round, then a fresh delta review. Human rounds do not count toward the 3-round limit. Then show the updated guide and ask again.

Undo any temporary environment changes from stage 3 before the report.

Report, in the handoff format:

- **Done:** branch and head sha, rounds used, check results, each AC as met/not met, readiness items as passed/N/A.
- **Open:** should-fix items (file:line and claim) and the number of nits.
- **Human review guide:** in full.
- **Your next action (one):** follow the guide, then answer accept or change.
- **After that:** what happens on each answer. Do not push until the human says accept.

## Token rules

- **Prefer a fresh, narrow agent over a resume for small rounds** (step 4). A resume re-sends the agent's whole transcript.
- **Write approved docs yourself.** Do not resume an agent just to write a file.
- **Give the safe pattern up front** for security-sensitive code, so round 1 gets it right.
- **Pass file paths, not contents.** Agents read the brief themselves.
- **Run checks before review.** Never start the reviewer while a check fails.
- **Loop on blocking findings only.** Should-fix items and nits go into the report.
- **Keep summaries short.** Show the human summaries, and show the full documents only when asked.
