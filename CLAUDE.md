# DotnetFriday

Static website for the DotnetFriday meetup (https://dotnetfriday.nl/), built with Hugo. The site lives in `dotnet-friday/`.

## Architecture

- `dotnet-friday/config.yaml`: site settings, menus and all home-page data under `params`.
- `dotnet-friday/themes/hugo-profile/`: vendored, customised hugo-profile theme; home-page sections are partials in `layouts/partials/sections/`.
- `dotnet-friday/content/`: Markdown pages and the previous-editions blog.
- `.claude/skills/update-agenda/`: imports an edition from Sessionize into `config.yaml`.

Templates hold no event data; data lives in `config.yaml`. Details: the `architecture-patterns` skill.

## Libraries and tools

In use:

- Hugo (the theme declares `min_version = "0.68.0"` in `dotnet-friday/themes/hugo-profile/theme.toml`) with Goldmark markup.
- hugo-profile theme (MIT), vendored in the repository, not a submodule.
- Bootstrap 5, served locally from `dotnet-friday/themes/hugo-profile/static/bootstrap-5/` (`useBootstrapCDN: false`). Templates use Bootstrap grid and utility classes.
- PowerShell 7 (`pwsh`) for `.claude/skills/update-agenda/get-edition.ps1`, which reads the Sessionize API.
- OpenSpec for change proposals (`openspec/`, `openspec-*` skills).

Not wanted without a maintainer's decision:

- Extra third-party scripts, trackers or CDN resources in the templates beyond those already in `layouts/partials/head.html`.
- Switching Bootstrap to the CDN, upgrading or replacing the theme wholesale, or turning it into a submodule.
- A Node or npm build pipeline, CSS frameworks other than Bootstrap, or other site generators.

## Build and verify

From `dotnet-friday/`: `hugo --quiet` (must pass) and `hugo server` for a visual check. Output in `dotnet-friday/public/` is never committed. See the `testing` skill.

## Skills

- `testing`: how changes are verified (no automated test suite).
- `code-style`: conventions for YAML, templates, content and PowerShell.
- `architecture-patterns`: layout, patterns and dependency direction.
- `update-agenda`: refresh sessions and the hero from Sessionize.
- `git-workflow` and `issue-sync`: branches, commits, pull requests and GitHub issues.
- `openspec-*`: propose, explore, apply, sync, update and archive OpenSpec changes.

## Critic agents

Read-only reviewers in `.claude/agents/`: `security-critic` and `code-style-critic`. Run them after changing config, templates, content or scripts.
