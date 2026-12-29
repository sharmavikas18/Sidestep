# Briefing for a new Sidestep session

Sidestep gives a MacBook user one-finger trackpad shortcuts while other apps are in front. The immediate goal is a dependable right-edge volume slide, a clear way to pause it and an explanation when a permission prevents it. The wider demonstration covers brightness and an optional YouTube companion.

## Current position on 28 December 2026

- This is a ten-document foundation repository for an existing app. The [source revision](https://github.com/sharmavikas18/Sidestep/tree/47d08cbef5213e781f9e3085bf740bf659ae7bf8) is separate. Use [progress](docs/PROGRESS.md) to distinguish source inspection from measured outcomes.
- SwiftUI supplies controls inside an AppKit window. A Swift controller coordinates a device reader, a gesture state machine and macOS actions. UserDefaults stores settings. A browser content script handles YouTube. See [the event path](docs/ARCHITECTURE.md).
- The current code fixes left, right and top actions. Only the bottom choice can be changed. Independent mappings and duplicate prevention are proposals relative to this revision. Never count a pull request as evidence of inclusion in that revision.
- The first classroom release and all numerical quality thresholds are proposals. The course’s acceptance of a local architecture is open. See [scope](docs/ROADMAP.md), [decisions](docs/DECISIONS.md) and [requirements](docs/REQUIREMENTS.md).

## Next task

Review FR-01, FR-09 and FR-13 against the normal journey and recovery cases. Identify the evidence the owner should gather on a real Mac and ask whether the course requires a remote service. Return findings and file references. A review does not authorize implementation, app installation, changing permissions, merging contributions or publishing this repository.

For the next handover, update the task and the dated progress entry. Keep technical comparisons in [the technology record](docs/TECH_STACK.md) and read [the working agreement](AGENTS.md) first.
