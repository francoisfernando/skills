---
name: ratify-emergent-design
description: Walk a codebase, name the architectural patterns and conventions that emerged without being decided, ask the user pattern-by-pattern whether each is intentional or accidental, then ratify the intentional ones into CONTEXT.md / ADRs / style rules and ledger the accidental ones as design debt. Use when onboarding onto a mature codebase, after a period of fast growth, or when the user wants implicit design made explicit. Do not use for prescriptive refactoring advice — this skill documents what IS, it does not redesign.
disable-model-invocation: true
---

# Ratify Emergent Design

Emergent design (in the XP sense) is design that grew through increments rather than upfront decisions. In a mature codebase most of the real architecture is emergent — and undocumented, so every new contributor (human or agent) re-infers it, inconsistently. This skill finds those patterns, gets an explicit intentional/accidental ruling on each from the user, and writes the rulings down where agents will read them.

**Prime directive: this is a ratification session, not a refactoring session.** Never modify source code. The only outputs are documentation artifacts and a debt ledger.

## Process

### 1. Scope

- If the user named a module, subsystem, or pain point — take it.
- Otherwise walk `git log --oneline` over a good stretch of history and let the hot spots (files/areas that keep recurring) pull attention. State the chosen scope in one line before scanning.
- Read `CONTEXT.md`, `.ai-style-rules.md`, and `docs/adr/` first if they exist. **Anything already ratified there is settled — do not re-litigate it.**

### 2. Scan for emergent patterns

Explore the scoped code (use a read-only subagent for large scopes). You are looking for **recurring structure nobody wrote down**, not for problems. Categories to probe:

- **Conventions** — naming schemes, file/folder layout, error-handling idioms, logging shapes, test placement and style
- **Structure** — layering that everyone respects but no doc mandates, module boundaries, data-flow shapes (e.g. "everything reaches the DB through X"), implicit state machines, copy-paste families that constitute a de-facto template
- **Domain language** — terms the code uses consistently that appear in no glossary

For each candidate pattern, collect **evidence before judgment**:

- 2–3 concrete file references (`path:line`)
- Consistency: does it hold everywhere, or are there violations? (A violation list is part of the evidence.)
- Age: first appearance via `git log` — long-lived + consistent patterns rank higher

Discard candidates with fewer than three occurrences — twice is coincidence, not design.

### 3. Interview — one pattern at a time

If a `grilling` skill is installed, run the interview with it. Otherwise apply these rules directly:

- Present **one pattern per question**, in dependency order (structure before conventions that hang off it), and wait for the answer.
- Each question shows: the pattern, the evidence, the violations, and **your recommended ruling**.
- Facts come from the repo — never ask the user something `grep` can answer. The **rulings** are theirs.

For each pattern the user rules one of:

| Ruling | Meaning | Destination |
|---|---|---|
| **Intentional** | We decided this, it was just never written down | Ratify (step 4) |
| **Accidental — adopt** | Nobody decided it, but it's good; make it law | Ratify (step 4) |
| **Accidental — debt** | It grew wrong; we want out eventually | Debt ledger (step 5) |
| **Coincidence** | Not actually a pattern | Drop |

### 4. Ratify

Write each ratified pattern to the artifact that matches its category — creating files lazily, only when there is something to write:

- **Domain language** → `CONTEXT.md` glossary entry (glossary only; no implementation detail)
- **Structure** → an ADR in `docs/adr/`, but only if it passes all three of: **hard to reverse**, **surprising without context**, **the result of a real trade-off**. Structure that fails the gate goes into the style rules instead — do not inflate the ADR log.
- **Conventions** → `.ai-style-rules.md` (or a clearly-marked block in `CLAUDE.md` if the project prefers one file), phrased as enforceable rules with one example each

Record inside each artifact that it was *ratified from emergent design on \<date\>* — future readers should know these were observed, then confirmed, not designed upfront.

### 5. Ledger the debt

Accidental-debt rulings go to `docs/design-debt.md` (create lazily): pattern, evidence, why it's wrong, rough blast radius. **Do not fix anything now** — surgical scope. If the project uses an issue tracker, offer (don't assume) to file them.

### 6. Close

End with a short summary: patterns found / ratified / adopted / debted / dropped, artifacts touched, and the violation lists for ratified patterns (those violations are now, by definition, bugs against ratified design — the user decides what to do with them).

## Rules

- Never edit source code, tests, or configs — documentation artifacts only.
- Every claim carries a `path:line` citation.
- One question at a time; never a bulk questionnaire.
- Re-runs are incremental: skip anything already recorded in the artifacts, and scan what changed since (git history since the newest artifact's last ratification date).
