# Sidestep

Sidestep is a macOS menu bar app that turns the edges of a trackpad into physical controls. It runs on macOS 13 or later and includes builds for Apple silicon and Intel.

## Install on your Mac

1. Unzip Sidestep, drag **Sidestep.app** into Applications, then open it.
2. If shown, click **Allow Media Keys**. In **System Settings → Privacy & Security**, enable Sidestep under **Accessibility** (called **Device Control and Data Access** on some macOS versions). If an older Sidestep copy is already listed, use **+** to select the current app in **Applications**.
3. If Sidestep asks for **Input Monitoring**, turn it on for Sidestep there too, then quit and reopen the app.
4. Close the controls window with the red button to leave Sidestep running in the menu bar. Click its trackpad icon to pause or resume gestures. Right-click the icon or reopen **Sidestep.app** to show the controls, where **Quit** closes Sidestep completely. Use the copy in Applications if you also have an extracted copy in Downloads.

This build is locally signed. If macOS blocks it after it has been transferred to another Mac, use **System Settings → Privacy & Security → Open Anyway** for this build.

## Customize gestures

Right-click the menu bar icon and click an edge on the trackpad diagram or use its dropdown. Each edge can control volume, screen brightness, keyboard light, YouTube seeking, or media tracks. Choose **Off** to disable a slide. You can assign the same action to multiple edges. Changes are saved immediately. **Reset edges** restores the defaults below.

Slide up or right to increase, seek forward, or skip to the next track. Slide down or left to reverse. Media tracks change once per swipe. Double-tap mute works independently of the slide assignments.

### Default gestures

| Where to start | Gesture |
| --- | --- |
| Right edge | Slide up or down for volume. |
| Left edge | Slide up or down for screen brightness. |
| Top edge | Slide right or left for keyboard backlight. |
| Bottom edge | Slide right or left to move through the active YouTube video in Chrome or Brave by five seconds per step. |
| Top-right corner | Double-tap to mute or unmute. |

Use one finger and begin inside the edge. In **Settings**, adjust the edge width, require the Option key, or toggle haptics, pointer hold, and corner mute.

## Enable YouTube scrubbing in Chrome or Brave

1. Open `brave://extensions` in Brave or `chrome://extensions` in Google Chrome.
2. Turn on **Developer mode**, click **Load unpacked**, and select the **Sidestep for Chrome** folder from the zip. The folder works in both browsers. Keep it on your Mac.
3. Reload the YouTube tab and click into it. In Sidestep, set any edge to **YouTube**.
4. With the video tab in front, slide along that edge.

The companion runs on `www.youtube.com`. It seeks through the current video and skips over gesture handling during ads. Its two function-key shortcuts are F18 and F19.

## Build from source

With the Xcode Command Line Tools installed, run `./build.sh`. The signed app appears in `build/Sidestep.app`. To build for one architecture, set `SIDESTEP_ARCHS=arm64` or `SIDESTEP_ARCHS=x86_64`.

Sidestep uses macOS’s private MultitouchSupport framework for trackpad positions and CoreBrightness for keyboard backlight. macOS updates can change either interface, and some displays, audio outputs, and keyboard hardware handle system media controls differently.

## Checks

Run `./check.sh` with the Xcode Command Line Tools and Node.js installed.
