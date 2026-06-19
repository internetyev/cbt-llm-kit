# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased] - obsidian

### Added

- `data/config.json` — central config for `language`, `save_format` (`json` / `md` /
  `both`), and `storage` (`local` / `obsidian` / `dropbox` with vault paths)
- `data/storage.md` — save-format and storage-mode rules + Obsidian Markdown note template
- Markdown save format: one Obsidian-friendly note per day (YAML frontmatter + a section per record)
- Obsidian vault support, including access via the **Dropbox MCP** connector
  (vault inside the Dropbox `DropsyncFiles` folder) so the kit works online and on mobile
- Portable `cbt-thought-record` Claude **Skill** (`skills/cbt-thought-record/`) that works
  on claude.ai (web/Android) and Claude Desktop, bundling its own reference data

### Changed

- `record` / `checkin` / `analyze` commands now read `data/config.json` and honor the
  configured save format and storage location (previously hardcoded `records/*.json`)
- Language is now read from `data/config.json` instead of `data/language`
- Installer pulls from `internetyev/cbt-llm-kit` (branch `obsidian`) and installs the
  Claude Skill to `~/.claude/skills/`

## [1.0.0] - 2026-02-16

### Added

- 12-step thought record command (`/cbt.record`)
- Daily check-in command (`/cbt.checkin`)
- Pattern analysis command (`/cbt.analyze`)
- Schema with 13 cognitive distortions, 19 emotions, 14 physical sensations
- Core belief tracking (helplessness, unlovability, worthlessness)
- CBT cheat sheet with cognitive model, distortions table, questioning techniques
- English and Portuguese language support
