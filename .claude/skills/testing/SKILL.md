---
name: testing
description: How changes to the DotnetFriday Hugo site are tested and verified. The repository has no automated test suite; use this skill to build the site with Hugo, check the YAML and templates, and run the agenda script before handing a change over.
---

# Testing and verifying changes

The repository has no unit tests or test project. A change is verified by building the Hugo site and checking the result.

## Build check (every change)

Run from `dotnet-friday/`:

```
hugo --quiet
```

- It must finish without errors. A YAML mistake in `config.yaml` or a template error in `themes/hugo-profile/layouts/` fails the build.
- The build writes `dotnet-friday/public/`, which is ignored by `.gitignore`. Remove it afterwards only if it did not exist before, and never commit it.

## Visual check (template, style or content changes)

```
hugo server
```

Open the local URL Hugo prints and check the home page sections (hero, about, program, sessions, team members, speaking), the `/blogs` list and `/coc`.

## Agenda script

`.claude/skills/update-agenda/get-edition.ps1` needs PowerShell 7 and network access to Sessionize:

```
pwsh -NoProfile -File .claude/skills/update-agenda/get-edition.ps1
pwsh -NoProfile -File .claude/skills/update-agenda/get-edition.ps1 -Date <yyyy-mm-dd>
```

The first lists edition dates; the second prints one edition as JSON. Check that times are in Dutch local time and service sessions are left out.

## Writing tests

There is no test framework to add tests to. When a change needs a regression check, describe the manual verification steps (build, page and section to look at) in the pull request.
