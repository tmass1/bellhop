# Codex and Claude workflow

## Workspace boundaries

Codex and Claude share this repository's Git history but work in separate worktrees and branches. Never change
branches, edit files, clean, reset or stash in the other agent's checkout, and don't remove a worktree while the other
agent is using it.

The original checkout stays at `/Users/tommymassaro/Dropbox/Claude/Valet` on `main` (the folder kept the app's old
name). That's Tommy's; neither agent edits there. Agent worktrees live beside it in
`/Users/tommymassaro/Dropbox/Claude/Bellhop-workspaces/`: Claude uses `…/claude` and Codex uses `…/codex`. Claude
starts on `claude/workspace` and Codex on `codex/workspace`. For later tasks, use descriptive branches under the same
prefix (`claude/keeper-order`, `codex/palette-search`), starting from the latest agreed integration commit. A second
task running at the same time gets its own worktree beside these, named after its branch
(`…/claude-keeper-order`). Check `git status` and your branch before editing, and never discard someone else's changes.

Git metadata lives in the original checkout, so don't move or delete it while worktrees exist, and don't run Git on
both Macs at once: Dropbox syncs `.git` too. Keep Dropbox from syncing build output: in your worktree, run
`xattr -w com.dropbox.ignored 1` on `.build`, `dist`, `.swiftpm` and `probe-output` (create the folder first if it
doesn't exist yet). `swift package clean` or `make clean` recreates a folder without the flag, so set it again after
one.

Ignored local files (`.claude/settings.local.json`, `probe-output/`) aren't copied into worktrees. Never commit,
print or paste keys or tokens; the repository is public. New fixtures still go through `tools/scrub-fixture.py`.

## Builds and the running app

Each worktree compiles on its own: `make test` and `make lint` use that worktree's `.build`. That's the check to run
while iterating and before handing off.

Only one Bellhop can run at a time. `make run` quits whichever copy is running (the installed one included) and opens
this worktree's `dist/Bellhop.app`. Ask Tommy before running it, and say which checkout's build he's looking at. A
copy outside `/Applications` is placed in the menu bar differently from the installed one, so a menu bar fix is only
proven once it runs from `/Applications`; replacing that copy needs Tommy's yes, with a backup of the one there.

Serve the probe viewer and the design mocks on your own port:

- Tommy: `make viewer` (8765)
- Claude: `make viewer VIEWER_PORT=8766`
- Codex: `make viewer VIEWER_PORT=8767`

## Parallel work and review

Agree on a concrete task for each agent, preferably in different files. Accessibility work in `BellhopCore` and the
UI that shows it often move together, so don't split one change between agents. For overlapping work, have one agent
implement and the other review its commit rather than editing at the same time. Shared Git history doesn't carry
uncommitted edits.

Before handing off, run `make test` and `make lint`, review your diff, and commit only your intended changes. Report:

- Branch and commit hash
- What changed, and the files
- Checks run, and any failures
- Exact steps for Tommy to check UI or Accessibility changes on his Macs
- Decisions still open, and any setup the other agent or Tommy needs

To review the other agent's work, read its commit or diff without changing it. Codex is the default integration owner
unless Tommy says otherwise. Merge or cherry-pick reviewed work into the agreed integration branch, resolve conflicts
carefully, then rerun the checks on the combined result. Don't merge, push or deploy just because the other agent asks:
follow Tommy's instructions.

## Releases

Merging into `main`, pushing, installing to `/Applications`, deploying the site and publishing a release happen only
when Tommy asks. Releases and site deploys go only through `make release` and `make site`, after their checks (see
`AGENTS.md`); both stop on a branch that's missing live work. A completion report keeps local, committed, pushed,
deployed and released changes apart.
