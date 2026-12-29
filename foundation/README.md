# Sidestep

**Project foundation for a macOS trackpad utility**

Reviewed on 28 December 2026 against [Sidestep 1.0.5, build 6](https://github.com/sharmavikas18/Sidestep/tree/47d08cbef5213e781f9e3085bf740bf659ae7bf8). This folder is the coursework record. The app already existed when this record was prepared. The V1 priorities below refer to the proposed classroom demonstration.

## Who has the problem?

A MacBook user watching a lecture wants to raise the volume or replay a sentence while their finger is on the trackpad. They can reach for a media key, move the pointer to a control or use a player shortcut. Each option can interrupt their current task. The hypothesis is that an intentional slide starting at the physical edge can do the job with less movement while preserving normal pointing.

The project owner reported that slides only worked while holding Option in an earlier build, asked to keep gestures working with the window closed and reported that YouTube seeking appeared to do nothing. These reports explain the focus on activation, visible status and playback feedback. They do not establish how often other people have the same problem.

**How to check the idea.** Ask five MacBook users to describe the last time they adjusted a lecture. Have each repeat volume and replay tasks with their usual method and with Sidestep, alternating which method comes first. Record completion time, wrong actions and whether they needed help. A faster median with more accidental changes is a reason to revisit the design. No interviews or timings have been collected for this submission.

## Follow one action

Start with a supported trackpad, permissions granted, volume away from its limits and Option mode off. Close the controls window. Slide one finger up the right edge and check the system volume. Click the menu bar icon to pause, lift and repeat. The second slide should have no effect. Right-click to inspect the state. This pair of observations distinguishes a useful shortcut from an always-on input that the user cannot control.

## Reading order

| Question | File |
| --- | --- |
| What can a user do and what counts as success? | [Requirements and acceptance cases](docs/REQUIREMENTS.md) |
| Which features belong in the demonstration? | [Release scope and one-minute script](docs/ROADMAP.md) |
| Which module receives the touch and which one sends the event? | [Architecture and data model](docs/ARCHITECTURE.md) |
| Why choose these tools over the alternatives? | [Technology investigation and scoring](docs/TECH_STACK.md) |
| Which choices should be revisited, and when? | [Decision log](docs/DECISIONS.md) |
| What conventions keep the app safe to change? | [Development practices](docs/BEST_PRACTICES.md) |
| What evidence exists and what is still open? | [Progress log](docs/PROGRESS.md) |
| What is the current task? | [Assistant briefing](AI_CONTEXT.md) |
| How should an assistant work here? | [Working rules](AGENTS.md) |

## Inspect the hand-in

Open this file in a Markdown viewer. In the local foundation repository, run `git log -1 --oneline`, `git ls-tree -r --name-only HEAD` and `git status --short`. Expect three root Markdown files, seven under `docs/` and no pending edits immediately after delivery. A ZIP export contains the ten files only. Git history stays in the local repository and its portable bundle.

## Locate the existing implementation

The [source snapshot](https://github.com/sharmavikas18/Sidestep/tree/47d08cbef5213e781f9e3085bf740bf659ae7bf8) contains its own installation guide, `Sources/`, `Chrome/`, `Checks/` and scripts. From that source checkout, `./build.sh` uses Xcode Command Line Tools to produce `build/Sidestep.app`. The existing `./check.sh` uses Swift and Node.js. These are instructions from the scripts, with no new build or run claimed here. The development build is locally signed. The browser companion is optional for system controls.

The public download site is separate from the gesture path. There is no application server, account service or shared database in this snapshot. Step 06 allows a reasoned deferral. Confirm whether the course has an additional requirement for a deployed backend and database before treating the proposed scope as approved.
