# evidence: a definition of done, and proof for it

This folder goes with the post [Evidence or it didn't happen](https://bjorntocode.com/posts/20261110_evidence_or_it_didnt_happen). It holds the skill every code change starts with, its two playbooks for a bug and a feature, the skill that says where to check a change, and a script that puts screenshots and videos on a pull request.

## How to use it

1. Copy [skills/work](skills/work/SKILL.md) to `.claude/skills/work/` and [skills/verify](skills/verify/SKILL.md) to `.claude/skills/verify/`. The `work` folder has three files: the skill and its two playbooks.
2. Open `work/SKILL.md` and read the done-contract. It is four lines. Change them until they say what "done" means in your project.
3. Open `verify/SKILL.md` and fill in the "where to check" table: your start command, your local test mailbox, your languages, your seeded users.
4. Add one line to your rules file: every task that changes code starts with the `work` skill. [../map/AGENTS.md](../map/AGENTS.md) has that line.
5. Copy [scripts/evidence.sh](scripts/evidence.sh) to `scripts/evidence.sh`. It needs the GitHub CLI (`gh`), signed in, and its extension for artifacts: `gh extension install github/gh-pr-artifact`.
6. Give the agent a task and read its last message. It should show each of the four lines with a command and its output, a screenshot or a value read back.

If you take one thing, take the done-contract in [skills/work/SKILL.md](skills/work/SKILL.md). It is four lines, and it changes what the agent's "done" means.

## What's in the folder

| File | What it is |
|---|---|
| [skills/work/SKILL.md](skills/work/SKILL.md) | Picks a playbook, holds the done-contract, says what counts as evidence, and has the brief for a sub-agent. |
| [skills/work/bug.md](skills/work/bug.md) | The bug playbook: a failing test first, three to five possible causes, the failing test committed on its own, red then green in the reply. |
| [skills/work/feature.md](skills/work/feature.md) | The feature playbook: the intent and a goal first, thin slices behind a feature flag, then verify and review. |
| [skills/verify/SKILL.md](skills/verify/SKILL.md) | Where to check each kind of change, how to set the check up, and what to do when a check fails or can't run. |
| [scripts/evidence.sh](scripts/evidence.sh) | Puts screenshots and videos on a pull request, as an artifact on its Artifacts tab. |

## How the skills fit together

`work` is the entry point. It restates the task, picks a playbook and holds the contract. The playbooks call `verify` for the first line of the contract and the review skill from [../review](../review/README.md) for the second.

The post lists four playbooks: feature, bug, refactor and ship. This folder has files for the first two. A refactor is three lines in `work/SKILL.md`. Shipping is a script, and it is in [../shipping](../shipping/README.md).

A sub-agent is a second agent that the first one starts for a part of the work. It starts with no knowledge of the task, so `work` has a short brief for it. The brief asks for the command that was run and its output. The first agent doesn't pass a sub-agent's "I checked it" on as evidence.

## The evidence script

A code branch is the wrong place for screenshots. The script puts them on the pull request itself, as a [pull request artifact](https://docs.github.com/pull-requests/how-tos/review-pull-requests/adding-artifacts-to-a-pull-request): a Markdown page on the Artifacts tab, with the images shown and the videos playable.

```bash
gh extension install github/gh-pr-artifact   # once
scripts/evidence.sh <folder with screenshots and videos> <pull request number or URL>
```

What it does:

1. It collects the images and videos from the top level of your folder, sorted by name.
2. It writes a Markdown page with a heading per file.
3. It uploads the files and publishes the page as an artifact called "Verification", tied to the pull request's latest commit.
4. It prints the link to the artifact.

Run it again and the artifact gets a new version. The earlier ones stay in its history.

[../shipping/scripts/ship.sh](../shipping/scripts/ship.sh) calls it for you when you set `EVIDENCE=<folder>`: after it opens the pull request, and before it moves main. If the upload fails, the ship stops.

Four things to know:

- Pull request artifacts are in public preview, so GitHub can still change them. Everyone who wants to see the Artifacts tab has to turn it on: profile picture, Feature preview, Pull Request Artifacts.
- The pull request has to exist first. Until then the files stay in a folder on your machine.
- It picks up `png`, `jpg`, `jpeg`, `gif`, `webp`, `webm`, `mp4` and `mov` files. The extension accepts up to 50 files at a time, 10 MB per image and 100 MB per video.
- You need write access to the repository to upload files.

## Upgrading from the earlier version

The earlier script pushed the files to a branch called `evidence`. If you copied it, replace these files and put your own changes back in:

| File in this repo | What changed |
|---|---|
| [scripts/evidence.sh](scripts/evidence.sh) | Publishes an artifact, and takes the pull request as its second argument. |
| [skills/verify/SKILL.md](skills/verify/SKILL.md) | Step 4 keeps the files in a folder and says when to publish them. |
| [../shipping/scripts/ship.sh](../shipping/scripts/ship.sh) | `EVIDENCE=<folder>` publishes the folder. It calls `scripts/evidence.sh`, so keep the script at that path. |
| [../shipping/pr-template.md](../shipping/pr-template.md) | "Verification" points to the Artifacts tab. |

Keep the old `evidence` branch while pull requests still link to it.
