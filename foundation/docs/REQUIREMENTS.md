# Requirements and acceptance criteria

## Problem and actors

The user wants to change a setting while watching or working without leaving the trackpad or accidentally changing something during ordinary pointing. A prior report that gestures required Option makes the unmodified path a first-class requirement. The [project brief](../README.md) describes the evidence still needed.

| Actor | Responsibility and authority |
| --- | --- |
| Mac user | Chooses settings, grants or declines access, slides, pauses and quits. The same person manages this local installation. |
| macOS and the trackpad | Supply contacts and permission state. macOS controls what can actually be posted to an output device. |
| Chrome or Brave with the companion | Receives the seek key and checks the current YouTube player. The browser controls whether the script runs on that page. |

There is one human role. The other actors are systems. No remote administrator or account is needed for this journey.

## Reading the register

The first 15 IDs preserve the original list. FR-16 through FR-20 capture additional behavior found during review or proposed in a contribution. **Owner** means requested or reported by the project owner. **Derived** means inferred from the source or needed to make a request precise. **Proposed** means an extension awaiting a scope decision. M, S, C and W mean Must, Should, Could and Won’t for the proposed classroom release. [Roadmap](ROADMAP.md) explains each priority.

**Present** means there is an implementation path in the [reviewed source](https://github.com/sharmavikas18/Sidestep/tree/47d08cbef5213e781f9e3085bf740bf659ae7bf8). **Partial** identifies a specific gap. **Absent** means the complete capability is missing from this revision. These are inspection results. All acceptance scenarios below still require execution.

## Functional requirements

Unless a row changes a condition, use a supported Mac, one running copy, active gestures, granted permissions, default width, Option mode off and a device away from its upper or lower limit. Lift between distinct gestures.

| ID and priority | Action and origin | Success criterion | Failure or rejection criterion | Source status |
| --- | --- | --- | --- | --- |
| FR-01 M | Change volume on the right edge. Owner | A one-step upward slide raises system volume. A downward slide lowers it. | A slide starting in the center and entering the edge produces no media key. | Present |
| FR-02 M | Adjust screen brightness on the left. Owner | Up brightens and down dims the supported built-in display. | An initial sideways departure across the edge produces no brightness command. | Present |
| FR-03 S | Adjust keyboard backlight on top. Owner | Right raises and left lowers the level on a supported keyboard. | If a direct adjustment fails, try the corresponding light key. Other controls stay usable even if neither path works. | Present |
| FR-04 S | Seek through YouTube. Owner | With the companion active in a focused, visible, seekable video, one bottom step right moves 30 s to 35 s and one left moves 30 s to 25 s. | From 2 s, seeking back stops at 0 s on a 0–60 s video. A non-browser foreground app receives no seek key. | Present |
| FR-05 C | Assign any supported action to each edge. Proposed | Map left to volume and verify the right and top selections stay unchanged. | Reject an unknown choice without changing a valid mapping. | Absent |
| FR-06 C | Disable any edge or duplicate an assignment. Proposed | Both side edges can adjust volume. Turning one off leaves the other working. | The disabled slide emits no action. Corner mute still respects its own switch. | Absent for arbitrary edges |
| FR-07 C | Restore all four custom assignments on launch. Proposed | Save a distinct layout, quit and reopen. Each edge retains its choice. | A legacy bottom value of Media tracks survives migration. An invalid entry falls back to a valid default. | Partial. Only bottom mode persists among assignments. |
| FR-08 C | Reset the four assignments. Proposed | A single reset restores left display, right volume, top keyboard and bottom YouTube after relaunch. | Resetting again changes nothing and preserves unrelated preferences. | Absent |
| FR-09 M | Pause and resume with a menu bar click. Owner | Click once to pause. Click again and make a new slide to resume output. | While paused, valid slides and corner taps send no commands. | Present |
| FR-10 M | Keep running with the window closed. Owner | Close the window and adjust volume. Right-click or Control-click the icon to reopen controls. | Quit removes the icon and subsequent slides have no effect. Closing the window alone must not quit. | Present |
| FR-11 M | Set width and optional Option activation. Owner | With Option off, a normal slide works. With it on, hold Option before contact. A start 7% from the edge qualifies at 9% width and fails at 5%. | Starting without the required modifier or releasing it during motion cancels the slide. Pressing it later requires a fresh touch. | Present |
| FR-12 M | Show status. Derived | Panel text and the icon’s help distinguish active, paused and blocked states. | With posting denied, never show “Gestures active” after the permission refresh. | Present |
| FR-13 M | Guide permission setup. Derived | “Allow Media Keys” opens the relevant settings. Offer Input Monitoring when the device reports it is required. Recheck after access changes. | Declining access leaves a usable panel and prevents blocked output. Give a way to retry or reopen. | Present |
| FR-14 S | Double-tap the upper-right corner to mute. Derived | Two short, stationary taps about 0.15 s apart toggle mute once. Another valid pair reverses it. | A single tap, a pair 0.5 s apart or a disabled shortcut sends no mute action. | Present |
| FR-15 S | Restrict seeking to eligible playback. Derived | Only a supported foreground browser and eligible page should change the video. Distinguish a sent request from confirmed playback. | Hidden tab, ad, missing player, unseekable media or missing companion must leave playback untouched. A missing companion must not be reported as confirmed success. | Partial. Page guards exist. The app has no companion readiness or completion signal. |
| FR-16 S | Select the bottom mode. Derived | Media tracks emits a single next or previous command per swipe. YouTube restores seeking. | Off sends no bottom action. Continued travel in tracks mode cannot skip a second track before lift. | Present |
| FR-17 S | Control haptics and pointer hold. Derived | A recognized continuous volume slide holds the cursor and provides feedback when enabled and available. Lift releases it. | With both options off, no feedback or pointer suppression is requested. A center movement never engages hold. | Present |
| FR-18 S | Recover after sleep or rescan. Derived | Wake or “Rescan trackpad” reconnects an available device. A fresh gesture then works. | Discard stale frames from before restart. If disconnected, show the unavailable state and retain preferences. | Present |
| FR-19 C | Open at login. Derived | On an eligible installation, register the choice and reflect the system’s reported state. | If approval is pending, direct the user to Login Items. A failed registration must not show enabled. | Present |
| FR-20 S | Prevent duplicate running copies. Proposed | Opening a second copy brings up the original controls, with one active gesture handler. | Concurrent launches must not double events. If the first process exits during handoff, a subsequent launch can recover. | Absent. Normal reopen handling alone does not coordinate processes. |

## Rules that apply across actions

1. **BR-01.** Begin with one actual contact in the eligible edge band. Select the nearest eligible edge at touch-down. A second finger or a new contact identity cancels the current gesture. Center-origin pointing must remain ordinary pointing.
2. **BR-02.** Normal operation requires no modifier. When the user opts in, Option must already be held at touch-down and remain held during the slide. Permission and pause checks still apply.
3. **BR-03.** Continuous controls may issue multiple steps as distance increases. A track change is a single action per contact. The slide must end before another track change.
4. **BR-04.** A YouTube request is scoped to a supported browser. The companion checks page visibility, the player, ads, available ranges and valid keys. Do not treat a dispatched event as proof of a device or page change.
5. **BR-05.** Closing controls, pausing and quitting have separate meanings. Preferences survive relaunch. Raw contacts, viewed videos and gesture history have no persistence requirement.

## Non-functional requirements

These are **proposed acceptance targets**, except for the existing deployment target in NFR-04. No row reports a measured pass. Confirm the numbers with the owner before using them as release gates. Record hardware, operating system, app build, permissions and browser where applicable.

| ID and priority | Why it matters | Target and conditions | Planned check |
| --- | --- | --- | --- |
| NFR-01 M | Delayed feedback invites overshooting. | At least 95 of 100 one-step volume gestures dispatch within 100 ms of receipt of the first qualifying frame on an idle reference Mac. | Compare monotonic times at input and dispatch. Report the pass count and slowest case. Separately observe actual volume. |
| NFR-02 M | Ordinary use must not change settings. | Zero commands in 100 center-origin pointer movements and 50 two-finger scrolls. Exactly one track change in each of 20 qualifying track swipes. | Replay controlled inputs, then repeat on hardware and tally unexpected effects. |
| NFR-03 M | A closed panel should not disrupt work. | In a two-hour session with 20 close/reopen cycles and five sleep/wake cycles, zero crashes or stuck pointer holds. All five first fresh slides after wake work. | Log each cycle, outcome and any recovery needed. |
| NFR-04 M | Users need an honest support boundary. | Target macOS 13+, arm64 and x86_64. Require launch, pause, resume and volume on a macOS 13 machine and a newer supported version, covering both CPUs across the sample. | Inspect bundle architectures and record machine-by-machine results. Untested combinations remain unknown. |
| NFR-05 S | Unsupported hardware must not disable the app. | In 10 attempts per unavailable device or denied-permission case, zero crashes or unrelated actions. Rescan or settings must remain reachable in all attempts. | Try missing trackpad, unavailable backlight and revoked posting access separately. |
| NFR-06 S | Setup should be understandable. | At least four of five first-time Mac users can enable volume and pause it within three minutes after opening the app, without coaching. | Observe consenting participants on comparable machines. Record time and where help was needed. |
| NFR-07 S | Controls must be usable without sight or a pointer. | With keyboard navigation and VoiceOver, all six tasks have an announced label/state and can be completed. | Navigate enable, width, Option, bottom mode, rescan and quit. Record each outcome and any reliance on color alone. |
| NFR-08 M | Touches and viewing history are sensitive. | During a 15-minute mixed session, zero raw contact records, typed text or video identifiers saved or transmitted by Sidestep or its companion. | Compare app preferences, logs and attributed network activity before and after. Separate normal YouTube traffic. |
| NFR-09 S | A resident utility competes for battery and memory. | After two minutes of warm-up, average CPU below 1% of one core and resident memory below 100 MiB across ten idle minutes with controls closed. | Take 60 samples ten seconds apart. Record mean CPU and peak resident memory for active and paused modes separately. |
| NFR-10 S | Gesture rules should be independently reviewable. | A change confined to the volume threshold requires no edits to the panel, browser script or OS output adapter. All affected recognition checks must be runnable without a physical touch. | Review a proposed diff and the isolated Swift checks. Record any extra module required. |

## One normal journey and recovery cases

**J1.** With posted-event access, a ready trackpad and Option off, close the panel. Slide up one step on the right. Verify system volume rises once. Lift, pause, repeat and observe no change. Resume and try a new slide. Reopen the panel and verify the status. Only the enable preference changes during the toggles.

| Case | What happens | Safe next action and evidence |
| --- | --- | --- |
| R1. Access denied | A valid motion cannot post a key. The panel indicates blocked access. | Choose Allow Media Keys, grant the intended app access if desired, then retry a fresh slide. Record status and volume. |
| R2. Option missing | A movement that begins without a required modifier is ignored. | Lift, hold Option and start again, or turn the option off. Check that the original motion had no effect. |
| R3. No valid trackpad | No eligible input stream starts. The panel shows the device state. | Reconnect or use the built-in surface, rescan and start a new touch. Confirm that no stale motion is replayed. |
| R4. Playback unchanged | A missing extension, ad or inactive tab can leave the playhead unchanged despite a seek request. | Check setup, reload and focus an eligible video, then observe the timestamp before attempting another step. Avoid a blind retry. |
| R5. Contact interrupted | A second finger ends recognition and releases active pointer hold. | Lift all fingers. Verify normal pointing, then begin a new single-finger slide. |

## Constraints, assumptions and open questions

The project is a local Mac utility with an optional browser extension. The source calls private frameworks and uses local signing. Course acceptance of this architecture, available test hardware, target thresholds and actual users’ preference for edge gestures are unconfirmed. A one-month plan is an estimate taken from the exercise context. Accounts, cloud sync, additional platforms and store distribution are [outside this release](ROADMAP.md). See [progress](PROGRESS.md) for owners and evidence still needed.
