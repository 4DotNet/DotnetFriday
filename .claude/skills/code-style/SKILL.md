---
name: code-style
description: Code style for the DotnetFriday Hugo site - naming, formatting and idioms of config.yaml, Hugo templates, Markdown content and PowerShell scripts as they are in the code. Use when writing or reviewing any change.
---

# Code style

## config.yaml (`dotnet-friday/config.yaml`)

- Two-space indentation. Parameter keys are camelCase (`jobTitle`, `useBootstrapCDN`, `disableSearch`, `teammembers` is the exception kept for the theme).
- Every home-page section under `params` has `enable` and usually `title`; switch a section off with `enable: false` instead of removing it.
- Multi-line text uses `|-` block scalars with blank lines between paragraphs; it is rendered with `markdownify`, so Markdown works.
- Quote strings that hold `: `, `#`, or start with a special character; quote names, titles and schedules in session items.
- Commented-out examples and legacy blocks stay in place; do not delete them in unrelated changes.
- Session items follow the shape in `.claude/skills/update-agenda/SKILL.md`; `schedule` is `"HH:mm - HH:mm"` in Dutch local time.

## Hugo templates (`dotnet-friday/themes/hugo-profile/layouts/`)

- Each home-page section is a partial in `layouts/partials/sections/<name>.html`, wrapped in `{{ if .Site.Params.<name>.enable | default false }} ... {{ end }}`.
- Titles fall back with `| default "Title"`; user text goes through `markdownify`.
- Markup uses Bootstrap grid and utility classes (`container`, `row`, `col-md-9`, `card`, `py-5`).
- Four-space indentation in HTML.

## Content (`dotnet-friday/content/`)

- Markdown with YAML front matter: `title`, `date`, `draft` and the keys from `dotnet-friday/archetypes/default.md` (`author`, `tags`, `image`, `description`, `toc`).
- File names are lowercase with hyphens.

## PowerShell (`.claude/skills/update-agenda/get-edition.ps1`)

- Comment-based help at the top, a `param()` block, `$ErrorActionPreference = 'Stop'`.
- Approved Verb-Noun function names (`ConvertTo-Utc`), camelCase variables, single-quoted literals, four-space indentation.
- Output objects as `[pscustomobject]` and serialise with `ConvertTo-Json`.
