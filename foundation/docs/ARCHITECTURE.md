# Architecture and local data model

The design uses one macOS process for system controls and one optional content script for YouTube. The source references below are relative to [the application snapshot](https://github.com/sharmavikas18/Sidestep/tree/47d08cbef5213e781f9e3085bf740bf659ae7bf8). The website distributes information and downloads. No website request occurs during a volume slide.

## System context

```mermaid
flowchart TD
    U[Mac user] -->|one finger| T[Trackpad.swift]
    U -->|click or setting| P[AppKit status item and SwiftUI panel]
    T -->|TouchFrame| C[Controller.swift]
    P -->|enable and preferences| C
    C <-->|seven preference keys| D[(UserDefaults)]
    C -->|frame, width, mode and gates| G[GestureEngine]
    G -->|step, mute or no action| C
    C -->|permitted action| S[SystemControls.swift]
    S -->|media keys or keyboard level| M[macOS and device]
    S -->|F18 or F19| B[Chrome or Brave]
    B -->|eligible page key event| E[Chrome/seek.js]
    E -->|bounded currentTime| V[Visible YouTube player]
    C -->|status and last requested action| P
    P -->|status| U
    M -->|actual volume or brightness| U
    V -->|visible playback position| U
```

The user can see the actual output. The app receives no acknowledgment from the player. In a plain text viewer, follow the numbered path below.

## Responsibilities and boundaries

| Component | Owns | Must delegate |
| --- | --- | --- |
| `Sources/main.swift` and `SidestepIcon.swift` | App lifetime, status item, clicks, controls window and icon appearance | Device checks and actions go to the controller. |
| `Sources/Panel.swift` | Bindings, permission buttons, settings and setup instructions | Reads controller state instead of recognizing gestures. |
| `Sources/Trackpad.swift` | Loads the device interface, selects a surface, decodes touch phases and routes current frames to the main queue | Leaves edge classification and output to other modules. |
| `Sources/Gesture.swift` | Chooses an edge and tracks contact identity, direction, distance and tap timing | Returns a value. It does not post a system event. |
| `Sources/Controller.swift` | Preferences, permission status, sleep/wake, activation rules, pointer state and routing | Delegates media effects to the output adapter and haptics to macOS. |
| `Sources/SystemControls.swift` | Media key pairs, keyboard light adjustment, pointer event tap and browser-targeted keys | Cannot inspect the page or confirm video movement. |
| `Chrome/manifest.json` and `Chrome/seek.js` | Restrict page scope, validate the player and move playback | Cannot change the native preference store or authenticate app state. |

## Trace a volume request in both directions

1. Start enabled, Option off and width 0.09. A contact with normalized coordinates (0.98, 0.25) lies 0.02 from the right edge. The trackpad reader ignores hovering contacts and queues a frame from the selected device.
2. The controller checks enablement and the modifier rule. The engine moves from idle to tracking for the matching device and contact. The first frame alone emits nothing.
3. The same finger reaches (0.98, 0.36). Vertical travel is 0.11 and horizontal drift is zero. The engine takes the whole part of 0.11 / 0.045, producing two upward steps. The anchor advances to 0.34, preserving 0.02 for continued motion. This example matches the first case in `Checks/main.swift`.
4. The controller checks posting access. If permitted, the adapter posts two volume-up key pairs. The panel receives “Volume up” and the controller may request a haptic. A valid slide can temporarily hold the pointer. The user checks macOS volume for the actual result.
5. Lift ends the slide and releases hold. A second finger cancels tracking until lift. The controller also resets stale input after more than 0.25 seconds without a frame on a timer tick. No gesture history is saved.

**Two failure checks for the same rule.** If the modifier is required and missing, inspect the Option switch and first frame. There should be no recognized action. If a qualifying action is recognized but posting is denied, inspect the access status and panel message. There should be no event at the output adapter. This locates failure before or after recognition without logging personal input.

## Trace a seek and a lost confirmation

The bottom edge in YouTube mode is eligible when the foreground app is Chrome or Brave. A qualifying 0.085 step sends one F19 key pair forward or F18 backward to the browser. The script runs on `https://www.youtube.com/*`. It ignores untrusted, repeated or modified key events, hidden documents, ads, missing players and empty ranges. It clamps the target between the first seekable start and last seekable end, then changes `currentTime` for a finite result.

A missing companion and a rejected page event can look identical to the Mac app. There is no receipt to distinguish the two. First observe the timestamp, then check setup, focus and eligibility. Repeating an already successful request would add another five seconds. A future verified connection could report readiness. See [D05](DECISIONS.md#d05-browser-bridge).

## Persistent and temporary data

One macOS user’s app domain holds one set of preferences. A set contains one value per key. The current bottom mode selects one of three values. A selected device supplies many frames, with at most one contact tracked by this engine at a time.

| Unique key | Type and initial value | Integrity and use |
| --- | --- | --- |
| `enabled` | Boolean, true | Pausing persists across a restart. |
| `width` | Double, 0.09 | Clamp stored values to 0.045–0.17 at load. This is a fraction of surface width or height. |
| `bottom` | String, YouTube | Valid values are YouTube, Media tracks and Off. Unknown values fall back to YouTube. |
| `optionRequired` | Boolean, false | Missing key yields false. |
| `haptics` | Boolean, true | Requests feedback on supported hardware. |
| `holdPointer` | Boolean, true | Permits pointer hold only with an installed event tap and valid slide. |
| `muteCorner` | Boolean, true | Controls the independent double-tap shortcut. |

For example, `enabled = true`, `width = 0.07`, `bottom = "Media tracks"` and `optionRequired = false` represent a narrower band with one skip per bottom swipe. Unspecified keys use defaults.

- **Three common reads.** On launch, restore enabled and width. On first contact, apply the loaded modifier rule. For a bottom gesture, read the selected mode and current foreground app. The last two use controller state without a disk query per frame.
- **Ownership and deletion.** Only local preferences are necessary. Removing a stored override should restore its default on the next load. This is a data rule, with no general reset screen in the snapshot. macOS owns login registration and privacy grants. They are separate from the seven settings.
- **Transient fields.** Device ID, contact path, count, x, y and time comprise a frame. The in-memory contact, last tap, last action and window state may be absent. Discard transient data on reset or termination. Avoid persisting identifiers or a watch history.
- **Consistency.** The current bottom choice is one value. Changing it should clear the old gesture and pointer hold together. For proposed FR-07/08, validate all four assignments and save one complete value with a schema version. A failed migration must preserve the previous valid set. This migration is future work.

## Failures worth designing for

| Risk | Visible effect | Recovery or decision |
| --- | --- | --- |
| Private device format changes | Missing or misread touches | Stop relying on the affected path, identify the OS/device and recheck compatibility before extending support. |
| Multiple app copies | A slide can produce double output | Use a single copy for the demo. FR-20 requires separate launch coordination. |
| Device ignores a posted command | Last action updates but the setting does not | Check the actual device, supported output and permission. Avoid automatic retries. |
| Setting changes during a touch | Resetting to idle can let the same touch start again | Proposed rule for remapping is to wait for lift before accepting the new assignment. |
| Browser page structure changes | The player is missing and seeking has no effect | Check the player selector and page fixtures. Other system gestures should remain usable. |

Acceptance cases J1 and R1–R5 are in [requirements](REQUIREMENTS.md).
