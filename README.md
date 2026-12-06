# skills

Personal collection of agent skills for Claude Code and other Agent-Skills-compatible harnesses.

## Install

Copy skills into a project with the [skills.sh](https://skills.sh) installer:

```bash
npx skills@latest add francoisfernando/skills
```

Or install a skill globally by copying (or symlinking) its directory into `~/.claude/skills/`:

```bash
git clone https://github.com/francoisfernando/skills ~/projects/skills
ln -s ~/projects/skills/skills/ratify-emergent-design ~/.claude/skills/ratify-emergent-design
```

## Skills

| Skill | What it does |
|---|---|
| [ratify-emergent-design](./skills/ratify-emergent-design/SKILL.md) | Find the architectural patterns and conventions that emerged in a codebase without being decided, get an intentional/accidental ruling on each, and codify the rulings into `CONTEXT.md`, ADRs, and style rules — with the accidental ones ledgered as design debt. Documents what *is*; never refactors. |
| [recent-sessions](./skills/recent-sessions/SKILL.md) | List your last few Claude Code sessions grouped by repository, each with the `cd` and `claude -r` command that resumes it. `claude --resume` only shows sessions started in the current folder, so this is how you find where an earlier session ran. |

## Philosophy

Skills here follow three rules borrowed from the repos that taught me the format:

- **Small and composable** — each skill is self-contained but uses better primitives (like `grilling`) when they're installed
- **Facts from the environment, decisions from the human** — a skill should never ask what `grep` can answer
- **Documentation artifacts, not side effects** — skills that observe a codebase don't modify it

## License

MIT
