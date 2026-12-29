# Decision log

The record date for D01–D10 is **28 December 2026**. The owner for each is **Vikas Sharma, project maintainer**. “In source” identifies a choice found in the pinned version. Reasons below are reconstructed from its behavior and requirements, without claiming the original author compared these options at development time. “Proposed” awaits review. Technology evidence is in [the comparison](TECH_STACK.md).

## D01 Scope of the submission

**Adopted for the hand-in.** The assignment ends with ten documents in a first local commit. A new documentation repository preserves that shape while the existing application keeps its development history. Adding documents directly to the app repository would be easier to maintain in one place but its first commit already exists. The separate copy can drift. Reconcile the pinned revision after any scope change or if the professor wants one combined repository.

## D02 Native controls and lifecycle

**In source, FR-09/10/12.** Keep AppKit for the status item and window lifetime, and SwiftUI for the settings panel. A plain menu has fewer moving parts but the owner requested direct toggling plus a separate controls action. All-AppKit would require more manual view updates. The mixed design needs a hosting controller. Revisit if a single SwiftUI scene satisfies the same clicks and reopening flow.

## D03 Physical edge detection

**In source, FR-01/02/11.** Use physical touch positions and a state machine. Screen-edge hot zones would depend on pointer location. A view-scoped touch solution must first prove delivery in other foreground apps. The selected reader depends on private interfaces and hard-coded contact offsets. Reconsider on OS changes, public API availability or a requirement to distribute through the App Store.

## D04 Local preference storage

**In source, FR-11/16.** Keep simple choices in UserDefaults. A relational schema adds migration work for seven settings and a file needs explicit write and recovery logic. Individual key changes offer no designed all-four reset transaction. If FR-07/08 is selected, consider one validated configuration value with legacy import before adopting a database.

## D05 Browser bridge

**In source, FR-04/15.** Send F18/F19 to a supported foreground browser. Let a scoped script decide whether the player can seek. A normal shortcut depends on focus. Native messaging supports replies but requires additional host installation. The current app cannot confirm playback. Reopen this decision if a user needs explicit readiness, failure feedback or broader browser support.

## D06 Local processing and access

**In source, FR-13 and NFR-08.** Keep input and system actions on the Mac and rely on macOS grants. A remote service or extra account would still require a local device client. Local choices do not follow the user to other machines. Reconsider if a shared workflow is validated or the course mandates a separate backend. Confirm the requirement before redesigning.

## D07 Output fallback

**In source, FR-03/17.** The keyboard adapter tries a bounded level change, then a media key when that fails. Using only a key would be simpler but gives up the explicit level path. The fallback cannot guarantee a hardware change. Prefer a single supported route when evidence covers the target keyboards.

## D08 Verification and distribution

**In source, NFR-04/10.** Separate fast, synthetic checks from physical acceptance work and use a local build script. A larger test harness and a signed public distribution process increase setup and maintenance. The current scripts cannot establish notarization, permission behavior or real gestures. Revisit when preparing a wider release or repeatedly debugging integration failures.

## D09 Configurable edges

**Proposed, FR-05–08.** Keep the fixed default layout and bottom picker for the core demonstration. Full mapping is valuable for handedness and preference, but it adds selection, conflict, migration and reset behavior. The fixed design limits personalization. Reconsider when users report a consistent mismatch and the latest contribution demonstrates a safe change during an active touch, legacy restoration and a complete reset.

## D10 Duplicate launches

**Proposed, FR-20.** Prefer one active handler per user. For the supervised demo, start one copy and use the existing reopen handler. That convention cannot coordinate separate processes. Compare a stable per-user lock plus a confirmed reopen path against relying on process enumeration alone, which can race at startup. Require simultaneous-launch, interrupted-handoff and closed-window evidence before accepting a design.

When a decision changes, append a dated ID with its owner, status, evidence, drawback and trigger. Link it to the entry it supersedes. Keep earlier entries for comparison.
