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

Slug style: lowercase kebab-case, descriptive. For dated external sources append a short date/venue tag, e.g. `references/<topic>-<venue>-<yymm>` or `…-chat-2607`. Keep the slug stable once created — it's the citation key other pages link to. If a slug really has to move, see [Renaming a slug](#renaming-a-slug-deprecation--redirect) — never just re-create the page elsewhere and leave a hole.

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
admiralty: C3                        # source reliability + claim credibility — see below
citation_integrity: unchecked        # only when the source cites studies/data
tags: [topic, source-kind]
---

# <Title>
```

### Grading references — Admiralty Code

Every **new** `references/*` page gets an `admiralty:` grade (NATO STANAG 2511). Pages written before 2026-10-26 are ungraded — grade one only when you substantively update it. Two independent axes, because a biased source can make a true claim and a reputable one can overreach:

| Source reliability (track record, bias, incentives) | Claim credibility (the page's core claim) |
|---|---|
| **A** completely reliable | **1** confirmed by independent sources |
| **B** usually reliable (peer-reviewed venue, primary docs) | **2** probably true |
| **C** fairly reliable (reputable practitioner, vendor docs on own product) | **3** possibly true |
| **D** not usually reliable (advocate or vendor with a stake) | **4** doubtful |
| **E** unreliable (demonstrated misrepresentation) | **5** improbable |
| **F** cannot be judged (anonymous, no record) | **6** cannot be judged |

- Grade the **core claim**, not every claim; say why in one sentence in the framing line (e.g. "**Admiralty D3** — advocate with a product line; the cited study is real but unreplicated").
- `citation_integrity:` `passed` | `partial` | `failed` | `unchecked` — set it when the source leans on cited studies. `failed` means the citations don't support the sentences they're attached to (wrong authors, omitted contradicting results, no relevant measurement). On `failed`, also add the `unreliable-citations` tag, a one-line `citation_audit:` summary in frontmatter, and a `> ⚠️` warning blockquote under the H1.
- Checking citations means fetching the primary source (PubMed E-utilities, Europe PMC, Crossref work well when publisher sites block fetching), not trusting the citing article's description of it.
- For health pages, grade individual cited studies by design (RCT / cohort / cross-sectional / animal) inside the body; `admiralty:` stays the page-level summary.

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

- Open with a one-line framing: what this is and (for a reference) its source, any author bias to weight, and its Admiralty grade with the reason.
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

## Renaming a slug (deprecation + redirect)

gbrain has **no native redirect**. `resolve_slugs` is fuzzy *partial-slug matching*, not redirect resolution — it will not rescue a stale citation. And **edges do not follow a rename**: links are stored per page, so a new slug starts with an empty graph while the old page keeps every edge. A rename is therefore a migration, not a rename.

**First, decide whether to rename at all.** Usually don't. The real problem is almost always *discoverability*, not the folder name — a hub nobody can find because `tags: []` and `status:` is wrong is broken; a hub sitting in `concepts/` instead of `hubs/` is merely untidy. Fix the frontmatter and note the discrepancy in the body, and you're done.

Rename only when **both** hold:
- the namespace is genuinely misleading (a `project` filed under `references/`, not just an older convention), **and**
- the page is high-traffic — a hub, or cited by 3+ pages — so the mislabel actively misroutes readers.

Otherwise leave the slug and add one italic line to the body: *"predates the `hubs/` convention; kept for link stability."*

**If you do rename, the full procedure:**

1. `get_backlinks(old)` and `get_links(old)` — inventory inbound and outbound edges *before* touching anything. This is the step people skip, and it's the one that loses the graph.
2. `put_page(new_slug, …)` with the full content.
3. Re-add every outbound edge from the new slug (from step 1's `get_links`).
4. For each backlink: edit the citing page's **body text** to point at the new slug, then `add_link(citing_page, new_slug, …)`. Body links and graph edges are separate — fixing one silently leaves the other stale.
5. `put_page(old_slug, …)` with a **tombstone** (below).
6. `add_link(old_slug, new_slug, 'superseded-by')`.

**The tombstone** — a deliberately live, deliberately tiny page:

```markdown
---
type: <same type as the original>
status: moved
moved_to: <new-slug>
date: 2026-08-02T00:00:00.000Z
tags: [moved]
---

# Moved → `<new-slug>`

Renamed 2026-08-02. Current content lives at [<new-slug>](<relative-path>.md).
Nothing on this page is maintained.
```

Two rules that make or break it:

- **Keep the body to a pointer.** Never leave the original text behind. Duplicate content means two pages with near-identical embeddings competing in semantic search, which splits results and is worse than the broken link you were fixing.
- **Never `delete_page` a tombstone.** Soft-delete hides the row from `get_page`, `search` and `list_pages`, and the autopilot purge phase hard-deletes it after ~72h — which destroys the redirect. A tombstone is a live page forever, or until you've confirmed nothing cites the old slug.

**When reading:** if `get_page` returns `status: moved`, follow `moved_to` before using anything on the page.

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
- `resolve_slugs(partial)` — **fuzzy partial-slug match only.** Useful for "what was that page called"; it is *not* redirect resolution and won't recover a renamed slug.
- `delete_page(slug)` — soft-delete, recoverable ~72h, then hard-purged by autopilot. Not a deprecation mechanism; see [Renaming a slug](#renaming-a-slug-deprecation--redirect).
