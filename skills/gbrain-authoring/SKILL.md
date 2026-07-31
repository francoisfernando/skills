---
name: gbrain-authoring
description: Conventions and workflow for writing to a gbrain knowledge base over MCP — slug taxonomy (projects/ references/ hubs/), page types, frontmatter, tagging, and graph-linking. Use whenever adding, updating, or organizing gbrain pages, articles, projects, or references, or when consolidating research/links into the brain. Covers the remote-client gotcha where auto_link is skipped and edges must be created explicitly.
---

# gbrain authoring

How to add and organize pages in a gbrain knowledge base so new material lands consistent with what's already there, and the graph actually connects. gbrain is an AI-automated Zettelkasten: atomic pages, an explicit link graph, and hub pages that index threads. Write to match the brain you're in — inspect a few existing pages first — but the conventions below hold across gbrain instances.

## Before writing: look, don't assume

1. `list_pages(sort=updated_desc)` and `list_pages(type=…)` to see the live slug namespaces and page types.
2. `search` / `query` for the topic to **avoid creating a duplicate** — prefer updating an existing page.
3. `get_page` on one neighbour of the type you're about to write, and copy its frontmatter + house style.

## Slug taxonomy

Slugs are namespaced by a leading folder. Typical namespaces (a given brain may have more):

- `projects/<slug>` — an active or past work thread (type `project`)
- `references/<slug>` — an external artifact digested into notes: paper, doc, article, chat (type `reference`, sometimes `concept`)
- `hubs/<slug>` — an index page that ties a cluster of threads together (type `concept`, `status: hub`)
- `concepts/<slug>`, `tools/<slug>`, `people/<slug>`, plus domain folders — mirror what the brain already uses

Slug style: lowercase kebab-case, descriptive. For dated external sources append a short date/venue tag, e.g. `references/<topic>-<venue>-<yymm>` or `…-chat-2607`. Keep the slug stable once created — it's the citation key other pages link to.

## Page types & frontmatter

`put_page` takes full markdown with YAML frontmatter. Set `type:` explicitly in frontmatter; the body's first line is an `# H1` title. The body becomes the page's compiled content.

**Project:**
```markdown
---
type: project
date: 2026-07-20T00:00:00.000Z
status: research        # research | idea | design-accepted | active | done
tags: [topic, area]
---

# <Title> — <one-line framing>
```

**Reference (external source digest):**
```markdown
---
type: reference
checked: 2026-07-20T00:00:00.000Z   # or `date:` for a dated artifact/chat
tags: [topic, source-kind]
---

# <Title>
```

**Hub (index page):**
```markdown
---
type: concept
date: 2026-07-19T00:00:00.000Z
status: hub
tags: [area, hub, index]
---

# <Area> — work hub
```

Tags in frontmatter are reconciled automatically on `put_page` — no separate call needed. Use lowercase, reuse tags already in the brain over inventing near-duplicates.

## House style for the body

- Open with a one-line framing: what this is and (for a reference) its source + any author bias to weight.
- Dense and skimmable: tables for comparisons/matrices, short sections with `##` headers, dated claims.
- Link liberally with `[[wikilinks]]` to related slugs — they aid reading and *do* auto-resolve to edges when the brain is written locally.
- For a reference, name the source at the bottom (publication/URL, sparingly quoted). For a project, end with open questions and a "Rhymes" note connecting it to sibling threads.

## Linking — the critical gotcha

`[[wikilinks]]` in the body only auto-create graph edges when `put_page` runs **locally**. **Over MCP as a remote client, `auto_link` is skipped** (the `put_page` result shows `auto_links: {skipped: "remote"}`) — the wikilinks render but **no edges are created**. When you see that, add every edge **explicitly**:

```
add_link(from, to, link_type)
```

Common `link_type` values in use: `references` (project → its sources), `relates-to` (sibling projects, cross-referencing sources), `indexed-by` / `indexes` (project ↔ hub). Backlinks are derived — you only add each edge once, in the natural direction.

Checklist after `put_page` on a remote client:
- project → each `references/*` it cites (`references`)
- project → its hub (`indexed-by`) and hub → project (`indexes`)
- project → sibling projects it builds on (`relates-to`)
- reference → closely-related reference (`relates-to`)

## Keep hubs current

When a new thread belongs to an existing cluster, **also update the hub page**: add a one-line bullet describing it under the right section, and create the hub↔page edges. A thread that isn't listed in its hub is effectively lost. (Example: one brain routes all its work threads under `hubs/evergen`, split into "data infrastructure" and "control / modelling" sections — new work gets a bullet in the matching section plus the edges.)

## Consolidation pattern (research → brain)

When asked to fold a batch of links/chats into the brain:
1. Fetch anything you only have a URL for, so notes reflect real content, not guesses.
2. Write one `reference` page per source (dense digest, note author/vendor bias).
3. Write or update the `project` page that synthesizes them — a comparison across the axes that matter beats a summary of each source.
4. Wire all edges explicitly (remote gotcha above) and update the hub.

## Quick tool map

- `put_page(slug, content)` — create/update. Re-running with the same slug updates in place.
- `add_link(from, to, link_type)` — one graph edge.
- `search` / `query` — find existing pages before creating; `list_pages` for recency/type sweeps.
- `get_page(slug)` — read a neighbour to match style; `get_backlinks` / `get_links` to check wiring.
