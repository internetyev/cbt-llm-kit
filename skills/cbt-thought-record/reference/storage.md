# Storage & Save Format

Read `data/config.json` (or, if running as the portable Skill with no local
files, the `config.json` in the Obsidian vault root — see the Skill) and honor it
when saving. Do not invent paths; use exactly what the config says.

## 1. Resolve the save format — `save_format`

- `json`  → write the per-day JSON file (original behavior).
- `md`    → write the per-day Markdown note (see template below).
- `both`  → write both.

## 2. Resolve where to save — `storage.mode`

| mode       | base location | how to read/write |
|------------|---------------|-------------------|
| `local`    | `storage.local.records_path` (default `records`) | local file tools |
| `obsidian` | `storage.obsidian.vault_path` + `/` + `storage.obsidian.records_subfolder` | local file tools |
| `dropbox`  | `storage.dropbox.vault_path` + `/` + `storage.dropbox.records_subfolder` | **Dropbox MCP** (`list_folder`, `get_file_content`, `create_file`) |

The Obsidian vault lives inside the Dropbox **DropsyncFiles** folder, so in
`dropbox` mode the records folder is e.g. `/DropsyncFiles/Obsidian Vault/CBT/records`.

**Cross-machine paths:** the `dropbox` `vault_path` is Dropbox-relative and identical
on every machine. The local `obsidian` `vault_path` may start with `~` (or `$HOME`) —
expand it to the current user's home directory before use, so the same config works on
MB1 (`/Users/andrei/...`) and MB2 (`/Users/andriy/...`). Never assume a literal username.

In `dropbox` mode use the Dropbox connector for everything — this is what makes
the kit work online (claude.ai, Android) and on Claude Desktop with no local files:
- read today's file with `get_file_content`
- list existing records with `list_folder`
- write with `create_file` (create the `CBT/records` folders first if missing)

## 3. File naming

- JSON: `<base>/YYYY-MM-DD.json`
- Markdown: `<base>/YYYY-MM-DD.md`

Append additional records for the same day to the same file (a new `## Record N`
section in Markdown, or a new entry in the `records` array in JSON).

## 4. Markdown note template (one note per day)

```markdown
---
type: cbt-thought-record
date: YYYY-MM-DD
records: 1
distortions: [mind_reading, personalization]
core_beliefs: [unlovability]
tags: [cbt, thought-record]
---

# CBT Thought Records — YYYY-MM-DD

## Record 1

- **Situation:** ...
- **Automatic thought:** ...
- **Emotions (before):** anxiety 60, rejection 70
- **Physical sensations:** racing_heart, chest_tightness
- **Behavior:** ...
- **Evidence for:** 
  - ...
- **Evidence against:** 
  - ...
- **Alternative thought:** ...
- **Safety behavior:** ...
- **Cognitive distortions:** mind_reading, personalization
- **Core beliefs:** unlovability
- **Emotions (after):** anxiety 30, rejection 40

## Daily Check-in

- **How I feel now:** ...
- **Patterns identified:** ...
- **Observation:** ...
```

Keep the frontmatter keys in sync as records are added (update `records`, and the
aggregated `distortions` / `core_beliefs` lists) so Obsidian Dataview/search can
aggregate across days.
