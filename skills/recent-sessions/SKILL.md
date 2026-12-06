---
name: recent-sessions
description: List the last few Claude Code sessions grouped by repository, each with the `cd <folder> && claude -r <id>` command that resumes it from the right folder. Use when the user wants to find or resume an earlier session, asks which sessions they had going or where they were working on something, or can't see a session in `claude --resume` because it was started in another folder.
argument-hint: "[count] [filter]"
---

# Recent sessions

`claude --resume` (and `/resume`) only offer sessions that were started in the current folder, so getting back to yesterday's session means remembering where it ran. This skill lists the newest sessions across every folder, grouped by repository, with the command that reopens each one.

## Run it

```bash
"${CLAUDE_SKILL_DIR}/scripts/recent-sessions.sh" $ARGUMENTS
```

Both arguments are optional. A number sets how many sessions to list (10 by default); any other text keeps only the sessions whose folder, branch or title contains it, ignoring case. When the user asks in words ("the last 20", "the ones about the login page"), turn that into arguments. A filter that matches little looks through every session, so it can take several seconds.

Show the output unchanged in a code block, so the commands can be copied, without summarising or reordering it. If the user was after a particular session, point to it after the block.

You can't change the folder of the user's terminal: they leave this session and run the `cd … && claude -r …` line themselves.

## Reading the output

- Repositories are ordered by their most recent session. A session started in a subfolder or a linked worktree is listed under the main checkout, and its `cd` goes to the folder it started in, because that's where `claude -r` looks for it.
- Each line shows how long ago the session was last active, its latest branch, and its title: the name given with `/rename`, otherwise the generated title, otherwise the last prompt.
- `desktop` marks a session started in the Claude desktop app.
- "folder no longer exists" means the folder has gone, often a removed worktree, so there is nowhere to resume the session from.
- The session running the skill is left out.

The script needs bash, jq and git, and runs on macOS and Linux. It can also be run directly from a shell, with `--help` for usage.
