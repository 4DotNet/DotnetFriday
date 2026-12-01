# DotnetFriday

Static website for the DotnetFriday meetup (https://dotnetfriday.nl/), built with Hugo. Repository `4DotNet/DotnetFriday`, default branch `main`. A push to `main` deploys the site to production.

## Layout

- `dotnet-friday/config.yaml` - site settings, menus and all home-page data under `params` (hero, about, program, sessions, teammembers, speaking, footer).
- `dotnet-friday/themes/hugo-profile/` - vendored, customised hugo-profile theme; home-page section partials in `layouts/partials/sections/`.
- `dotnet-friday/content/` - Markdown pages (for example `coc.md`); `dotnet-friday/archetypes/default.md` for new pages.
- `dotnet-friday/public/` - build output, ignored by git.

Event data belongs in `config.yaml`, never in templates. Details: `.claude/skills/architecture-patterns/SKILL.md`.

## Tools and libraries

- Hugo (the theme declares `min_version = "0.68.0"`), hugo-profile theme with Bootstrap (`useBootstrapCDN: false`, assets served locally) and Font Awesome 5.15.4.
- Goldmark with `unsafe: true`, so raw HTML in Markdown is rendered.
- PowerShell 7 (`pwsh`) for `.claude/skills/update-agenda/get-edition.ps1`, which reads the Sessionize API.
- No package manager, no test framework.

## Commands

Run from `dotnet-friday/`:

- `hugo --quiet` - build and validate the site.
- `hugo server` - local preview.

## Skills

- `update-agenda` - update the sessions, hero date and registration link for an edition.
- `testing` - how to verify a change.
- `code-style` - conventions for YAML, templates, content and PowerShell.
- `architecture-patterns` - structure and patterns of the site.
- `git-workflow` and `issue-sync` - branching, pull requests and issue tracking.

## Critic agents

Ask for a review from `security-critic` and `code-style-critic` (in `.claude/agents/`) before handing over a change. Both are read-only.
