---
name: git-workflow
description: The git branching, worktree, commit, push and pull-request workflow for this repository. Use whenever you create, apply or archive an OpenSpec change, before committing, branching, pushing or opening a pull request, or when someone asks how branches and worktrees are organised here.
---

How work moves through git in this repository. Follow it for every OpenSpec change: proposing, applying and archiving.

Repository: `4DotNet/DotnetFriday`. Default branch: `main`.

A Nightbyte worker run follows the worker's own branch rule (`agent/*` branches) instead of this flow and does not push by itself because of this skill.

## Branches and worktrees

| Branch | Purpose | Who changes it |
|---|---|---|
| `main` | Production | Nobody in this workflow. Never commit to, merge into, rebase, reset or push it. Promotion from `development` is a human release decision. |
| `development` | Integration branch. Changes land here through merged pull requests. | Reviewers merging pull requests |
| `feature/<change-name>` | Implementation of one OpenSpec change | The agent applying the change |

Rules:

- `main` and `development` live in the primary worktree (the repository folder itself). Never check either of them out in a linked worktree.
- Implementation work never happens in the primary worktree. It happens in a linked worktree next to the repository, outside it, so worktrees never show up as untracked files:

  ```text
  <parent>/
    <repo>/                          primary worktree
    <repo>-worktrees/
      <change-name>/                 linked worktree: feature/<change-name>
  ```

- Pull requests always target `development`, never `main`.
- Never merge a pull request yourself, never force-push, never skip hooks (`--no-verify`), never rewrite history that has been pushed.

## Step 0: ensure `development` exists

Run this from the primary worktree before the flows below:

```bash
git fetch origin
git show-ref --verify --quiet refs/heads/development \
  || git show-ref --verify --quiet refs/remotes/origin/development \
  || git branch development origin/main
```

Creating `development` reads `main`; it does not change it.

## Applying a change

1. Create a worktree and a feature branch from `development`, one per change:

   ```bash
   root=$(git rev-parse --show-toplevel)
   wt="$(dirname "$root")/$(basename "$root")-worktrees/<change-name>"
   git worktree add -b feature/<change-name> "$wt" development
   ```

   When the worktree already exists, reuse it and continue where it left off.
2. Every file read, edit, build, test and git command for the change runs inside the worktree (`git -C "$wt" ...`). Do not touch files in the primary worktree while applying.
3. Commit early and often: at least one commit per completed task in `tasks.md`, and more when a task has separable steps. Commit as soon as a task is done, before starting the next one. Each commit builds, and the tests that exist for it pass. Tick the task in `tasks.md` in the same commit as the work.
4. Stage explicit paths (`git add <paths>`), never `git add -A` blindly, and never commit secrets, `.env` files or build output.
5. Message format: a conventional prefix plus the change name in scope, in the imperative mood, for example `feat(<change-name>): add the registration endpoint` or `test(<change-name>): cover the handler edge cases`.

## Finishing: push and open the pull request

When all tasks are done and the build and tests pass:

1. Push every commit of the feature branch: `git -C "$wt" push -u origin feature/<change-name>`.
2. Open the pull request from the feature branch to `development`:

   ```bash
   gh pr create --repo 4DotNet/DotnetFriday --base development --head feature/<change-name> \
     --title "<change-name>: <short summary>" --body-file <file>
   ```

   The body has a summary of what changed, a link to `openspec/changes/<change-name>/`, the completed tasks and how it was tested. When `proposal.md` has a `source-issue` marker, add `Refs #<n>` (see the `issue-sync` skill).
3. Report the pull request URL. A human reviews and merges it.
4. Leave the worktree in place until the pull request is merged, so review feedback can be addressed with new commits.

## When something does not fit

- Uncommitted work that is not yours: stop and ask; do not stash or discard it.
- A step that would touch `main`, force-push or merge a pull request: stop and ask; this workflow never does those.
- Pushing or opening the pull request fails (authentication, protection rules): report the error and leave the commits in place.
