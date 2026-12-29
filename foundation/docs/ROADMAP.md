# Release plan and demonstration

## Two milestones

The **foundation hand-in** is the ten reviewed Markdown files and their first local commit. It documents an existing implementation. The **classroom V1** below is a proposed demonstration and acceptance plan for that implementation. The version in the app’s Info.plist remains 1.0.5. No deadline was supplied.

## MoSCoW for the classroom release

This prioritization is a proposal for review. An existing convenience can be a Could and an absent safeguard can be a Should. Implementation status lives in the [requirements register](REQUIREMENTS.md).

| Must | What fails without it |
| --- | --- |
| FR-01 Volume | The core lecture-volume task cannot be demonstrated. |
| FR-02 Screen brightness | The second primary system adjustment and opposite-edge discrimination are missing. |
| FR-09 Pause and resume | The user has to quit the app to prevent unwanted commands. |
| FR-10 Background operation | The lecture cannot remain in front with the controls closed. |
| FR-11 Width and activation | Users cannot adjust the touch band or recover from unintended modifier dependence. |
| FR-12 Status | Paused and blocked gestures look identical to a broken app. |
| FR-13 Permission help | A first launch with blocked access has no guided route to a working gesture. |
| NFR-01 Response | Slow feedback invites an extra step and overshoot. |
| NFR-02 Reliability | Ordinary pointing could change system settings. |
| NFR-03 Stability | Closing or waking could stop the utility or leave the pointer stuck. |
| NFR-04 Compatibility | The audience cannot rely on the stated minimum system and processor targets. |
| NFR-08 Privacy | Raw input or viewing activity would exceed the purpose of a local shortcut. |

| Priority | Items | Reason and fallback |
| --- | --- | --- |
| Should | FR-03 keyboard, FR-04 seek, FR-14 mute, FR-15 playback rules, FR-16 bottom modes | Useful media controls. Keyboard light depends on hardware and playback on the companion. Use the system or player controls when unavailable. Treat FR-04 and FR-15 as a pair for a playback demonstration. |
| Should | FR-17 feedback, FR-18 recovery, FR-20 duplicate handling | Improve confidence and reduce interruptions. For a supervised demonstration, use one copy, turn off pointer hold if needed and reopen after a device failure. |
| Should | NFR-05, NFR-06, NFR-07, NFR-09, NFR-10 | Assess unsupported devices, setup, accessibility, resource use and maintainability before recommending broader use. Record any gap openly. |
| Could | FR-05 through FR-08, FR-19 | Flexible assignments require coherent save, migration and reset behavior. The fixed layout and manual launch are viable for the first demo. |
| Won’t this release | Accounts, cloud sync, usage history, a remote API, a hosted database, Windows, Safari, automatic updates and store release | None is needed for the local journey. Revisit when the course, distribution plan or observed user need changes. |

## Proposed four-week sequence

Four weeks is a planning assumption for one developer. Start after foundation review. Dates depend on the course calendar. Each row ends in an observable decision.

| When | Work and dependency | Evidence to produce |
| --- | --- | --- |
| Week 1 | Confirm local-project eligibility, interview users and identify available Mac models. Establish the previous workflow. | Course scope answer, anonymized observations and a test matrix. Revise assumptions if the fallback is already faster. |
| Week 2 | With scope settled, verify the existing permission, modifier, pause, brightness and volume paths, including wrong starts. | Record build, hardware, expected and observed outcomes for Must actions, including failed cases. |
| Week 3 | Check the companion in both browsers, exercise sleep/wake and observe CPU, memory and latency. Review the latest contribution revisions before any decision. | Timings, counts, playback observations and a list of unresolved defects. Keep missing hardware marked untested. |
| Week 4 | Repeat failed cases after any separately authorized fixes. Check privacy and accessibility, rehearse and update the records. | Demonstration log, supporting evidence, known limitations and a decision on each Must. |

## One-minute demonstration

Prepare one supported Mac, one running copy, output volume and screen brightness near the middle, Option off and access granted. Establish the starting values. This is a script to perform, with no claim of a recorded demonstration.

| Time | Demonstrator action | What the audience should see |
| --- | --- | --- |
| 0–10 s | Name the lecture problem. Show active status, width and the Option switch. | The keyboard modifier is optional. |
| 10–22 s | Close the panel. Slide up on the right with one finger and lift. | The window disappears, the menu icon stays and volume rises. |
| 22–32 s | Start at the left edge and slide down. | Screen dims while volume stays unchanged. |
| 32–45 s | Click the icon, lift and repeat the first gesture. | Paused state and no change to volume. |
| 45–55 s | Resume and repeat on a fresh contact. | One valid volume change. |
| 55–60 s | Right-click the icon. Point out the access guidance if a permission is missing. | The controls return and explain the current state. |

**Optional playback extension.** Use one visible, focused, non-ad video at 30 seconds. Try a single forward step, observe 35 seconds and return by one step. If playback does not move, use recovery R4. Do not improvise a success claim from the panel label.

**Release decision.** Call the proposed core ready when every Must has documented passing evidence under its stated conditions, and the normal journey and recovery paths are demonstrated. Record Should/Could gaps explicitly. A missed target means revise the plan or fix the issue and repeat the check before claiming readiness.
