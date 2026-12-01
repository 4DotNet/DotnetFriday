---
name: architecture-patterns
description: Architecture and patterns of the DotnetFriday Hugo site - how configuration, the vendored hugo-profile theme, content and the agenda script fit together and what may depend on what. Use before changing the site structure, adding a home-page section or touching the theme.
---

# Architecture and patterns

DotnetFriday is a static website built with Hugo. Everything lives in `dotnet-friday/`.

## Layout

| Path | Role |
|---|---|
| `dotnet-friday/config.yaml` | Site settings, menus and all home-page data under `params` (hero, about, program, sessions, teammembers, speaking, footer). |
| `dotnet-friday/themes/hugo-profile/` | Vendored and customised hugo-profile theme (MIT). Layouts, partials and static assets. |
| `dotnet-friday/themes/hugo-profile/layouts/index.html` | Home page: renders the section partials in order. |
| `dotnet-friday/themes/hugo-profile/layouts/partials/sections/` | One partial per home-page section, for example `sessions.html` and `program.html`. |
| `dotnet-friday/content/` | Markdown pages such as `coc.md` and the previous-editions blog under `/blogs`. |
| `dotnet-friday/archetypes/default.md` | Front matter template for new content. |
| `.claude/skills/update-agenda/` | Skill and PowerShell script that pull an edition from Sessionize into `config.yaml`. |

## Patterns

- **Data-driven home page.** Templates hold no event data; every speaker, session, team member and date comes from `params` in `config.yaml`. Changing an edition means changing data, not templates.
- **Section toggle.** Each section partial checks `.Site.Params.<section>.enable`; adding a section means a new partial, a call in `layouts/index.html` and a `params.<section>` block with `enable`.
- **Theme customisations live in the theme folder.** The theme is not a submodule; DotnetFriday-specific partials (sessions, program, teammembers, speaking) are edited directly in `themes/hugo-profile/`.
- **Agenda import.** Sessionize is the source of truth for sessions; `get-edition.ps1` produces JSON and the `update-agenda` skill maps it onto `params.sessions.items`.
- **Build output** goes to `dotnet-friday/public/`, which is ignored by git.

## Dependency direction

Content and `config.yaml` depend on the theme's parameter names; the theme depends only on Hugo and its own assets. Keep event data out of templates and keep scripts writing only to `config.yaml`.
