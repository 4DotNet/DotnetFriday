# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

The DotnetFriday meetup website (https://dotnetfriday.nl), a static Hugo site. There is no application code, test suite or linter. Changes are almost always content edits.

All work happens in `dotnet-friday/`, the Hugo site root.

## Commands

Run from `dotnet-friday/`. CI uses **Hugo extended 0.128.0**.

```sh
hugo server            # local dev server with live reload
hugo --minify          # production build into dotnet-friday/public (gitignored)
hugo new blogs/<name>.md   # new post from archetypes/default.md (draft: true)
```

## Deployment

`.github/workflows/az-static-web-deploy.yml` builds with `hugo --minify` and uploads `dotnet-friday/public` to Azure Static Web Apps. It runs on every push to `main`, so a commit to `main` goes live. Pull requests get a preview environment, which is torn down when the PR closes.

## How the site is put together

- **The home page is driven entirely by `dotnet-friday/config.yaml` → `params`.** Each home-page section (hero, about, program, sessions, teammembers, speaking) is a partial in `themes/hugo-profile/layouts/partials/sections/` that reads `.Site.Params.<section>` and renders only when `enable: true`. The order is fixed in `themes/hugo-profile/layouts/index.html`.
- **Announcing a new edition** means editing `config.yaml`:
  - `params.hero.subtitle` holds the date text, e.g. "Join us the 18th of September".
  - `params.hero.button.url` holds the Eventbrite registration link.
  - `params.sessions.items` holds the speakers. Each item has `speaker` (`name`, `jobTitle`, `url`, `biography`), `schedule`, and `session` (`title`, `abstract`). `biography` and `abstract` go through `markdownify`, so use `|-` block scalars for multi-paragraph Markdown.
- **The theme is vendored and customized.** `themes/hugo-profile` is a copy of the upstream theme, not a git submodule. The `sessions`, `program`, `speaking` and `teammembers` partials are DotnetFriday-specific additions. Edit the theme in place. Leftover upstream sections such as `experience` and `projects` still hold sample data and are disabled through `enable: false`.
- **Previous editions** are Markdown posts in `content/blogs/` named `YYYY-MM-dotnetfriday.md`. Their front matter sets `image`/`images` to a photo in `static/images/` (named `dnf-YYYYMMDD.jpg`), plus `tags`, a `description` and `toc`.
- Static assets: team photos are in `static/team/`, site images in `static/images/`, and the favicon is `static/fav.png`. Goldmark has `unsafe: true`, so raw HTML in Markdown is rendered.

## Updating the agenda from Sessionize

Sessionize is the source of truth for the agenda, and it is updated whenever a new edition is planned. It has two public JSON endpoints that need no authentication:

- **Agenda:** `https://sessionize.com/api/v2/l1ueluvh/view/GridSmart` returns an array with one entry per event day, covering **every edition since 2022**. Each entry has a `date`, and `rooms[].sessions[]` lists that day's sessions with `title`, `description`, `startsAt`, `endsAt`, `isServiceSession` and `speakers[]` (`id`, `name`). The `timeSlots` array repeats the same data and can be ignored.
- **Speakers:** `https://sessionize.com/api/v2/l1ueluvh/view/Speakers` returns every speaker across all editions. Each speaker has `id`, `fullName`, `tagLine`, `bio`, `profilePicture` and `sessions[]`. `links` is usually empty.

Fetch them with `curl -s <url>` in Bash or `Invoke-RestMethod <url>` in PowerShell. Python is not installed on this machine.

To update the home page for an edition, use the `/update-agenda <yyyy-mm-dd> [eventbrite-url]` skill (`.claude/skills/update-agenda/`). It rewrites `params.sessions.items`, the hero date and the registration link. Its helper script `get-edition.ps1` outputs one edition as JSON, joined to the speaker details and with breaks removed.

Two things to know about the data:
- `startsAt` and `endsAt` are real UTC. Dutch local time is +2h in summer (CEST) and +1h in winter (CET); the script handles this conversion.
- Sessionize contains neither the Eventbrite link nor the speakers' website URLs.
