# Technology investigation

## How to read the evidence

The [source snapshot](https://github.com/sharmavikas18/Sidestep/tree/47d08cbef5213e781f9e3085bf740bf659ae7bf8) establishes what the project uses. Platform documentation describes public interfaces. The comparisons, effort estimates and weights below are a retrospective assessment for the classroom scope. No historical selection meeting, performance trial or benchmark is implied. Sources were consulted on 28 December 2026.

The decision criteria are physical edge recognition with the controls closed, minimal setup, permission clarity, operation without a network for local controls and maintenance by one developer. The core path must work without a web account. A browser-only interface cannot satisfy the required native input and system output path on its own, so it is excluded from the native UI score.

## Compare each responsibility

| Need | Current or proposed choice and reason | Alternative and cost of the choice | When to reopen |
| --- | --- | --- | --- |
| UI and lifecycle, FR-09/10/12 | Swift with AppKit [NSStatusItem](https://developer.apple.com/documentation/appkit/nsstatusitem) and [NSHostingController](https://developer.apple.com/documentation/swiftui/nshostingcontroller) for a SwiftUI panel. The existing delegate routes clicks and owns a reusable window. Moderate handoff complexity. | A SwiftUI [MenuBarExtra](https://developer.apple.com/documentation/swiftui/menubarextra) could simplify a standard menu. Demonstrate distinct left and right click behavior before committing to it. Pure AppKit can do both but needs more manual control binding. | Switch if a simpler scene passes both click paths, close/reopen and accessibility checks. |
| Touch positions, FR-01/02/11 | Private MultitouchSupport supplies positions to the current reader. It keeps tracking independent of the panel. High maintenance risk from raw layout and symbol changes. | AppKit [NSTouch.normalizedPosition](https://developer.apple.com/documentation/appkit/nstouch/normalizedposition) supplies coordinates for delivered touches. Background coverage must be demonstrated. Pointer coordinates alone cannot locate a finger on the physical surface. | Prefer a supported public path if a test demonstrates global delivery with controls closed. |
| Local rules, FR-01/09/13 | Swift controller plus a separate state machine. One process can check permission and contact state before posting. Low deployment effort. | A local helper adds startup and message handling. A web API adds availability and hosting work yet still needs a device client. No shared rule currently requires either. | Reconsider a helper for measured isolation needs or an API for confirmed shared state. |
| Outputs, FR-01/02/03 | Media keys for common controls, direct keyboard-light adjustment with key fallback. Works within a local app, with device-specific behavior to verify. | Only media keys simplify the adapter but may lose fine adjustment on some keyboards. Separate per-device adapters add hardware testing and maintenance. | Replace private paths if a supported equivalent meets the hardware matrix. |
| Preferences, FR-07/11/16 | [UserDefaults](https://developer.apple.com/documentation/foundation/userdefaults) fits seven nonsensitive settings. Low setup, no separate service. Writes to disk are asynchronous. | [SQLite](https://www.sqlite.org/whentouse.html) adds a schema and migrations in return for stronger relational queries and transactions. A JSON file supports export but requires custom validation and replacement logic. | Revisit for searchable profiles, related records or an explicit portable settings file. |
| Access and login, FR-13/19 | Use the current macOS user, OS permission checks and [SMAppService](https://developer.apple.com/documentation/servicemanagement/smappservice) for optional login registration. macOS 13 is the declared minimum. | Adding password accounts creates identity and recovery work without granting device permission. Manual startup is simpler and remains available. | Reconsider identity if a real shared service or managed deployment is approved. |
| Playback, FR-04/15 | A [Chrome content script](https://developer.chrome.com/docs/extensions/develop/concepts/content-scripts) handles two function keys targeted to Chrome or Brave. It checks the page before touching the video. Moderate setup, no host daemon. | [Native messaging](https://developer.chrome.com/docs/extensions/develop/concepts/native-messaging) could return a receipt, but adds a host manifest, installation and lifecycle. Ordinary player shortcuts are easier to send and harder to scope around focus and ads. | Trial a confirmed channel if users need reliable installation state or positive seek acknowledgment. |
| Verification, NFR-02/10 | The existing Swift checks run against modeled contacts. The [Node test runner](https://nodejs.org/api/test.html) exercises the script against a fixture. Small toolchain, no browser required for these checks. | XCTest and a browser integration harness improve isolation and live coverage at higher setup cost. Current fixtures cannot prove physical device output. | Add targeted integration coverage if regressions recur across browser or OS versions. |
| Packaging and observation, NFR-04/09 | `build.sh` compiles for arm64 and x86_64 and signs locally. The status panel and `--self-check` expose local diagnostics. No hosted monitoring service in the gesture path. | [Developer ID and notarization](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) add release work for direct distribution. App Store guideline [2.5.1](https://developer.apple.com/app-store/review/guidelines/#software-requirements) requires public APIs, a conflict for this private-framework design. | Revisit signing, API eligibility and distribution before a public release. Local signing is insufficient evidence of distribution readiness. |

## The same panel in four states

The panel is private to the local Mac session. Its main tasks are to show readiness, explain the edges, allow pausing and offer recovery. The existing download page is public and separate. Server rendering and search discovery do not help a person looking at a local permission error.

| State | Header and body sketch | Next action |
| --- | --- | --- |
| Starting | Sidestep, Starting… above the edge diagram | Wait for the local device and permission checks. |
| Ready, no action yet | Gestures active above “Slide along an edge” | Start a fresh slide or open Settings. |
| Recognized action | Gestures active above “Volume up” | Check actual volume, then lift or continue. |
| Blocked | Media key access required above the diagram, with Allow Media Keys below | Inspect the permission for the intended app copy, then retry. |

These states come from the panel and controller. A separate paused state has an explicit way to resume. There is no network loading step for the local controls. If a video cannot load, playback must be checked in the browser.

## A weighted comparison for the panel

Treat a candidate that fails required behavior as ineligible. Both native choices are scored provisionally for planning. The SwiftUI-only candidate still needs a click-routing trial. Ratings run from 1 (weak fit) to 5 (strong fit). Multiply each score by its weight divided by 100 and sum.

| Criterion | Weight | AppKit + SwiftUI | SwiftUI scene | Reason for relative ratings |
| --- | ---: | ---: | ---: | --- |
| Direct click routing | 35% | 5 | 3 | Two click paths are visible in the current delegate. Scene behavior needs proof. |
| Independent window lifetime | 25% | 5 | 4 | The existing delegate explicitly retains controls and handles reopen. |
| Settings and bindings | 20% | 4 | 5 | Both use SwiftUI. The mixed approach crosses a hosting boundary. |
| Ongoing UI changes | 10% | 4 | 5 | One UI framework reduces integration knowledge for routine changes. |
| Initial setup simplicity | 10% | 3 | 5 | Fewer lifecycle objects for a standard scene. |
| **Weighted fit out of 5** | **100%** | **4.50** | **4.05** | Keep the current solution for the specified click behavior. |

The mixed score is 1.75 + 1.25 + 0.80 + 0.40 + 0.30. The competing score is 1.05 + 1.00 + 1.00 + 0.50 + 0.50. If direct routing weighs 15% and initial simplicity rises to 30%, the scores become **4.10 and 4.45**. The ranking reverses. First verify that the simplified design can still meet FR-09/10. The weights express a preference, and the code provides evidence only for the existing design.

## What would settle the uncertain choices?

| Proposed trial | Evidence to retain and rejection rule | Result |
| --- | --- | --- |
| Compare public and current trackpad delivery across 20 slides with another app in front and 20 center movements. | Count eligible contacts and unintended actions per path. Reject a replacement if it loses background delivery or turns pointing into output. | Unrun |
| Reproduce pause, right-click, window close and reopen on the two UI designs. | A left-click must toggle once. Right-click must leave state unchanged and show controls. Reject any failing design regardless of score. | Unrun |
| Check preference restoration across a normal quit, an unknown bottom value and an out-of-range width. | Record only the seven expected settings and resulting modes. Revisit storage if required multi-value updates cannot preserve a valid configuration. | Unrun |
| Compare visible, hidden, missing-extension and ad playback in each target browser. | Record the change in seconds, never the URL. Revisit the bridge if confirming success is mandatory and the one-way design cannot provide it. | Unrun |

## Extra tools and costs

No repeated shared query, live multi-user update or replayable stream is required. Defer Redis, WebSockets and Kafka until a measured need for caching, remote communication or event replay appears. SQL servers, an ORM and search services add operational work to a seven-key local store. Reconsider them only if new relational or search requirements justify them. A container cannot substitute for a Mac hardware check. Start with documented build commands. No classifier is justified for explicit edge and distance rules.

The gesture path has no dedicated server hosting requirement. Hardware access, maintenance across OS changes, distribution and the separate website have their own potential costs. No price or fixed hosting budget has been assumed. See [decision history](DECISIONS.md) for acceptance status.
