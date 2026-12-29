# Progress and evidence

## 28 December 2026 — foundation review

**Goal.** Turn the existing Sidestep prototype into a defensible project plan. The assignment snapshot and the application history are separate. The recorded date describes this review. It does not imply that the requirements were written before the prototype.

### Evidence collected

| Completed work | Evidence and limits |
| --- | --- |
| Identified the source | [GitHub main at 47d08cb](https://github.com/sharmavikas18/Sidestep/tree/47d08cbef5213e781f9e3085bf740bf659ae7bf8) and local commit baf1989 have the same Git tree, `b138af86f1799c16747e5776f8631d62cf19ca0b`. The two commit histories differ. `Info.plist` declares 1.0.5, build 6. |
| Mapped the reported issues | The owner reported Option-dependent slides, wanted operation with controls closed and experienced unsuccessful YouTube seeking. These observations define acceptance scenarios. No cause or user-study result is inferred. |
| Classified existing behavior | [Requirements](REQUIREMENTS.md) preserve FR-01–15 and add FR-16–20. Of the original 15, ten have implementation paths, two are partial (07 and 15), and three are absent (05, 06 and 08). Across 20, the counts are 14 present, two partial and four absent. |
| Traced how the app works | [Architecture](ARCHITECTURE.md) covers two event paths and seven preference keys. `Controller.swift` and `SystemControls.swift` show that the native app cannot verify the extension’s response. |
| Compared alternatives | [Technology investigation](TECH_STACK.md) contains platform evidence, provisional scores and four unrun trials. [Decisions](DECISIONS.md) records what could change the choices. |
| Prepared the submission | [README](../README.md) links the other nine files. Use `git log -1 --oneline` and `git ls-tree -r --name-only HEAD` in the foundation repository to identify the submitted revision. |

### Code evidence by requirement

| Requirement | Source to inspect in the application repository |
| --- | --- |
| FR-01–04, FR-14, FR-16 | `Sources/Gesture.swift` and `Sources/Controller.swift` define thresholds and dispatch. `Sources/SystemControls.swift` handles outputs. |
| FR-05–08 | `Sources/Panel.swift` has only a bottom picker. `Sources/Controller.swift` stores bottom mode. [PR 2](https://github.com/sharmavikas18/Sidestep/pull/2) is separate from the pinned tree. |
| FR-09–13, FR-17–19 | `Sources/main.swift`, `Panel.swift`, `Controller.swift` and `Trackpad.swift` cover status, preferences, access, device life cycle and login. |
| FR-15 | `Chrome/manifest.json` and `Chrome/seek.js` scope and guard the video change. The native route has no acknowledgment. |
| FR-20 | `Sources/main.swift` handles a normal reopen but contains no cross-process lock. [PR 4](https://github.com/sharmavikas18/Sidestep/pull/4) is separate from the pinned tree. |

The two contribution branch tips had changed since the earlier review. Their earlier review comments are historical context. This record makes no claim about unresolved defects in the new revisions.

### Pending checks and open decisions

| Who and when | Question or evidence needed | Update afterwards |
| --- | --- | --- |
| Project owner, before scope approval | Ask the professor whether the local Mac app and companion satisfy the course. Is a separately deployed API and database compulsory? Confirm deadline and submission channel. | D06 and [roadmap](ROADMAP.md) |
| Project owner, first planning week | Ask users how often they interrupt their work for these adjustments. Compare their existing method. Identify test machines and agree on numerical quality thresholds. | Problem statement and NFR-01–10 |
| Project owner, weeks 2–3 if approved | Run the planned checks on real hardware. Inspect companion behavior, accessibility, sleep/wake, idle use and latency. Check the latest contributions separately. | Acceptance evidence and D05, D09, D10 |
| Project owner, before presentation | Have a reader locate FR-01 and explain one failure, one deferred feature and one decision from these files. Record confusion or missing evidence. | Relevant documents and a dated follow-up |

**Untested in this milestone.** No app build, hardware session, browser execution, participant study, fresh-agent exercise or timing benchmark was performed. None of the ten NFRs has a new measured result. Script inspection alone cannot certify the app. The source and distribution package may differ. Check the version on the demo Mac.

**Next action.** Vikas Sharma should confirm the course’s architecture requirement and show the proposed successful and blocked volume journeys. This question affects any redesign. It does not prevent review of the current documentation.
