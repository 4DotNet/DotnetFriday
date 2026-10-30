---
name: update-agenda
description: Update the DotnetFriday home page for an edition from Sessionize — rewrites the sessions section, hero date and Eventbrite registration link in dotnet-friday/config.yaml. Use when asked to update the agenda, sessions, speakers or next edition of DotnetFriday.
argument-hint: <date yyyy-mm-dd> [eventbrite-url]
---

# Update the DotnetFriday agenda

Arguments: `$ARGUMENTS`. Expected: an edition date (`yyyy-mm-dd`) and, optionally, an Eventbrite registration URL.

All edits go into `dotnet-friday/config.yaml` (relative to the repository root), under `params`.

## 1. Collect the inputs

- **Date.** If no date was given, run `pwsh -NoProfile -File .claude/skills/update-agenda/get-edition.ps1` (without `-Date`) to list the edition dates in Sessionize. Then ask the user which one to use, suggesting the first date on or after today. Accept other date notations ("27 november") and normalise them to `yyyy-mm-dd`.
- **Eventbrite URL.** If no `https://www.eventbrite.*` URL was given, ask the user for the registration link of this edition. Ask in the same question as the date when both are missing. Check that it looks like an Eventbrite event URL. If the user has no link yet, leave `params.hero.button.url` unchanged and mention that in the summary.

## 2. Fetch the edition

```
pwsh -NoProfile -File .claude/skills/update-agenda/get-edition.ps1 -Date <yyyy-mm-dd>
```

The script reads both Sessionize endpoints and prints JSON with `date` and `sessions[]`. It joins sessions to speakers, drops service sessions (dinner and other breaks), sorts the sessions by start time, normalises line endings, and converts the times from UTC to Dutch local time. Each session has `schedule` (`"HH:mm - HH:mm"`), `title`, `description`, `status` and `speakers[]` (`fullName`, `tagLine`, `bio`). If the date isn't in Sessionize, the script fails and lists the dates that are. Report that to the user and stop.

The endpoints, in case the script needs fixing:
- `https://sessionize.com/api/v2/l1ueluvh/view/GridSmart`
- `https://sessionize.com/api/v2/l1ueluvh/view/Speakers`

## 3. Rewrite `params.sessions.items`

Replace the entire existing `items:` list under `params.sessions`. Leave `enable`, `title` and `index` as they are, and leave the commented-out legacy block that follows the list alone. Write one item per session, in the order the script returns them:

```yaml
    items:
      - speaker:
          name: "<fullName>"
          jobTitle: <tagLine>
          url: "<url>"
          biography: |-
            <bio>
        schedule: "<schedule>"
        session:
          title: "<title>"
          abstract: |-
            <description>
```

- Write `biography` and `abstract` as `|-` block scalars, indented at the level shown, and keep blank lines between paragraphs. They are rendered with `markdownify`, so Markdown in them works.
- Quote `name`, `title` and `schedule`. Escape any `"` inside them, or switch to single quotes.
- If `jobTitle` contains `: `, `#` or starts with a special character, quote it too.
- **`url`** is not available from Sessionize. If a speaker with the same name is in the current `items`, keep their existing `url`. Otherwise, use `https://sessionize.com/<firstname-lastname>` in lowercase with hyphens. That is the existing convention; mention in the summary which URLs you derived.
- **Several speakers on one session:** the template supports only one speaker. Join the names with " & ", use the first speaker's `tagLine`, and put each bio under its own `**Name**` paragraph in `biography`.
- Omit a field when its source value is empty. The template skips `jobTitle`, `url` and `biography` when they are absent.
- If a session's `status` is not `Accepted`, include it but point it out to the user.
- Sessions in the current config that are not in Sessionize for this date will disappear. Before writing, tell the user which ones those are.

## 4. Update the hero section

- `params.hero.subtitle`: `"Join us the <ordinal day> of <Month>"`, e.g. `"Join us the 27th of November"`. Use the correct ordinal suffix (1st, 2nd, 3rd, 11th–13th → th, 21st, 22nd, 23rd, 31st).
- `params.hero.button.url`: the Eventbrite URL from step 1, if there is one.

Don't touch any other part of the file.

## 5. Verify and report

- If `hugo` is on the PATH, run `hugo --quiet` from `dotnet-friday/` to make sure the YAML still parses. Remove the generated `public/` folder afterwards only if it did not exist before.
- Summarise for the user: the edition date, the sessions with their times and speakers, the hero subtitle and link, and anything that needs their attention (derived speaker URLs, a missing Eventbrite link, non-accepted sessions, removed sessions).
- Don't commit. A push to `main` deploys the site straight to production, so leave committing to the user.
