# agent-skills

My agent skills, grouped by the stage of work they help with.

```
skills/
├── discovery/       # understand the problem: research, grilling, questionnaires
├── planning/        # turn understanding into specs, stories, maps
├── design/          # shape interfaces, modules, UI systems
├── implementation/  # build, debug, hand off
├── review/          # verify, review, retro
├── workflow/        # end-to-end flows that chain the skills above
└── meta/            # skills about skills
```

## Feature workflow

`/feature <description>` takes one app feature through six phases. It pauses for your go-ahead after each one. Each phase leaves a file in `.scratch/features/<slug>/`, so `/feature <slug>` resumes where you stopped. To run one phase on its own, call it directly:

| Phase    | Skill               | Leans on |
|----------|---------------------|----------|
| Discover | `/feature-discover` | Explore subagents, `research`, `grill-with-docs` |
| Plan     | `/feature-plan`     | `to-spec` template, `user-story` |
| Design   | `/feature-design`   | `ui-ux-pro-max`, `apple-design`, `responsive-design`, `prototype`, `codebase-design`, `design-an-interface`, `domain-model` |
| Build    | `/feature-build`    | `tdd`, `server-operations`, `diagnosing-bugs`, `frontend-runtime-debugging` |
| Review   | `/feature-review`   | `verification-before-completion`, `visual-verification`, `derive-e2e-coverage` |
| Retro    | `/feature-retro`    | `retro`, `writing-for-agents` |

## Deliver pipeline

`/deliver <issue# or idea>` takes one feature to a reviewed PR with separate agents. You approve the spec, the design and the brief. Then `deliver-implementer` builds and `deliver-reviewer`, isolated from the implementer's reasoning, reviews in a loop of up to 3 rounds. At the end you accept with a **Human review guide** that points to the few hunks worth your 10–15 minutes.

| Stage | Who | Your gate |
|-------|-----|-----------|
| Spec | main session + you | approve the spec |
| Design | `deliver-architect` (+ `deliver-ux` when UX is open) | approve the design |
| Brief | main session | approve the brief, the last gate before code |
| Build ⇄ Review | `deliver-implementer` ⇄ `deliver-reviewer` | none, unless they escalate |
| Accept | you, with the review guide | accept or request changes |

Each project keeps its facts in `docs/agents/deliver.md` (branches, check commands, environment rules, baseline gaps) and its Definition of Done in `docs/agents/production-readiness.md`. On the first run, `/deliver` writes both with you from the templates in `skills/workflow/deliver/`.

**`/feature` or `/deliver`?** `/feature` runs every phase in one context: cheaper, good for small or solo work. `/deliver` uses separate agents and an isolated reviewer: it costs more tokens (about 0.4–0.6M per feature), but catches what a self-review misses. Use it for features that touch auth, money or data.

Each skill is a folder with a `SKILL.md` (frontmatter `name` + `description`) and optional supporting files. A skill can ship subagents in a `subagents/` folder; `link.sh` links them into `~/.claude/agents`, and the plugin lists them under `agents`.

## Use

**Symlink (day-to-day, edits apply instantly):**

```sh
./scripts/link.sh                                     # into ~/.claude/skills
./scripts/link.sh ~/.claude/skills ~/.agents/skills   # several agents at once
```

Re-run after adding or removing a skill. Skill folder names must be unique across categories.

**Plugin marketplace (other machines / sharing):**

```
/plugin marketplace add <github-user>/agent-skills
/plugin install implementation@unun-skills
```

Each category is its own plugin. Add new skills to its list in `.claude-plugin/marketplace.json`.

## Adding a skill

1. Create `skills/<category>/<name>/SKILL.md`.
2. Add it to `.claude-plugin/marketplace.json`.
3. Run `./scripts/link.sh`.

## Sources

- Copied from my claude.ai synced skills (several originally from [mattpocock/skills](https://github.com/mattpocock/skills)).
- `codebase-design`, `design-an-interface`, `domain-model`, `improve-codebase-architecture`, `grill-with-docs`, `research`, `research-recommend`, `session-bootstrap`, `zoom-out`, `architect-review`, `diagnosing-bugs`, `frontend-runtime-debugging`, `resolving-merge-conflicts`, `server-operations`, `tdd`, `skill-creator`, `verification-before-completion`, `visual-verification`, `derive-e2e-coverage`: from [zentetsukenz/agent](https://github.com/zentetsukenz/agent/tree/main/SKILLS) @ `4d6d5b2`.
- `retro`: from [mattpocock/skills](https://github.com/mattpocock/skills) @ `49dd158`.
- `asd-ste100`: from [danyuchn/asd-ste100-skill](https://github.com/danyuchn/asd-ste100-skill) @ `ffc6618` (MIT).
