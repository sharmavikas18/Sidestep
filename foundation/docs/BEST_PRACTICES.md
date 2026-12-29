# Development and review practices

These conventions are proposed for future Sidestep work. The foundation milestone supplies a written plan, so only document and Git review apply now.

## Before changing behavior

1. Identify the requirement, its priority and a reproducible success and rejection case from [the register](REQUIREMENTS.md). Read the current source and related checks before proposing a change.
2. Follow existing Swift indentation, focused types and descriptive names. Prefer explicit state transitions and early returns for invalid input. Keep raw device access inside the trackpad adapter, UI state in the controller, presentation in the panel and player checks in the extension.
3. Use a narrowly scoped change. Explain the cost and alternatives for any added component. Update the relevant decision and progress records when evidence changes.

## Interaction and recovery rules

- Perform work on contact frames promptly. Keep file or network I/O out of the gesture path. Route UI changes to the main thread. Stop existing callbacks when replacing a device.
- Treat touch-down, movement and lift separately. Respect the start edge, direction and stable path ID. Release pointer suppression on cancel, pause, sleep or quit. A changed mapping should require a fresh contact.
- Use bounded values. Do not assume every keyboard or display implements the same keys. Show a recovery action for missing access and describe an unconfirmed request as such.
- Keep browser access narrowly scoped. Validate focus conditions, player, ads, seekability, modifiers and repeated events before changing playback. A failed command must never be silently converted into a different action.
- Keep all preferences nonsensitive. Store no raw input, titles or browsing history. When debugging, record the affected requirement, environment, state and outcome. Remove identifying details from shared evidence.

## Proposed checks for future changes

| Change | First evidence | Additional evidence needed |
| --- | --- | --- |
| Recognition | Existing `Checks/main.swift` models direction, touch identity, hover, cancellation and corner taps. | Use controlled real slides, center-origin gestures and two-finger scrolling on target hardware. |
| Browser integration | The 13 fixture cases in `Checks/seek.test.mjs` cover seek direction, clamping and ignored events. | Observe a real timestamp in each target browser with the companion present, disabled and focused away. |
| Launch and panel | Inspect `Sources/main.swift` and `Panel.swift` for separate click paths and lifecycle rules. | Record close, reopen, pause, quit and a second launch. Test with keyboard navigation and VoiceOver. |
| Packaging | Read `build.sh` and `Info.plist` for targets and signing. | Check the actual bundle and record results on each intended CPU and OS. |

The existing app checkout provides `./check.sh` and `./build.sh`. Its executable also exposes `build/Sidestep.app/Contents/MacOS/Sidestep --self-check` for device and permission diagnostics. The diagnostic starts and stops a trackpad stream. Use these only in a planned application verification session. No equivalent executable belongs in this document-only repository.

## Triage a report of “nothing happens”

Ask what the user did and what changed. Check paused state, trackpad availability and posting permission separately. With Option disabled, compare one fresh right-edge slide against a center-origin slide. If volume works but video does not, inspect browser identity, bottom mode, companion setup, page visibility and the timestamp. Change one variable at a time. A panel message alone cannot demonstrate a successful seek.

## Evidence and handover

Record date, revision, device, starting condition, intended result, observed result, pass/fail/untested and next owner. For latency, include the sample count and qualification point. Avoid claims based on an average when the target is a pass count.

Check all relative links, compare staged content with the ten-file list and read the diff before a local commit. Keep app changes separate. Use [progress](PROGRESS.md) for what happened and the [roadmap](ROADMAP.md) for what is planned.
