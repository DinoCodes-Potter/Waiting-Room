# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.2.8] - 2026-12-18

### Changed
- Smoother motion throughout: cards, the settings page and the check ring use gentler, non-bouncy curves
- The finished toast eases in without overshoot and fades out; a new toast fades the old one instead of cutting it
- Region brackets fade in and out and pulse with an eased curve

### Website
- Button hover and the demo parallax now follow the pointer with frame-by-frame smoothing instead of restarting an animation on every mouse move

### Docs
- README and website now describe the welcome window, the adjustable check rate and that no restart is needed after allowing Screen Recording
- Demo GIF re-recorded from the current website demo

## [0.2.7] - 2026-12

### Fixed
- Short, separate blips of activity (a cursor, a tooltip) no longer add up over time to a "finished" alert. A watch drops back to waiting if the activity never lasted a second
- Checking for Screen Recording access after it was allowed is a little gentler on the system

## [0.2.6] - 2026-12

### Added
- A Settings page in the menu. The check rate, shortcut, chime, frames, open at login and the new options below all live there
- Keep watching after an alert, on by default: a finished watch starts again a few seconds later so the next change is caught too
- The list of recent alerts is hidden by default and can be turned on in Settings
- A new watch starts with the settings you used last

### Fixed
- Switching Desktops, opening Mission Control and changing displays no longer cause false alerts
- Checking faster than once a second caused extra false alerts. Changes are now measured against what the region looked like about half a second and a second ago, so a blinking cursor is not read as activity at any check rate
- A brief flash is no longer treated as the end of a task: activity has to last about a second

### Website
- Added jagged rift transitions between page blocks that tear open as you scroll past

## [0.2.5] - 2026-12

### Added
- Choose how often Waiting Room looks at the screen, from 0.1s to 10s (1s by default). Lower values catch changes sooner and use more battery and processing power
- A settle time of 0 means Instant: the alert fires the moment the region stops changing
- Record your own keyboard shortcut for drawing a region, with a reset to Control-Option-W

### Changed
- The alert now says Task Finished with what the screen shows, without emoji or icons
- Rounder corners on the region selection, cards, previews and alert
- Previews in the menu refresh at most about once a second, so fast checking does not make the menu stutter

## [0.2.4] - 2026-12

### Added
- A welcome window on first launch says that Waiting Room lives in the menu bar, walks through the three steps and has a button to allow Screen Recording

### Fixed
- The menu kept asking to grant Screen Recording after it had been allowed. The app now checks with ScreenCaptureKit and updates by itself, with no relaunch. If the system prompt has already been shown, the button opens the right page in System Settings

## [0.2.3] - 2026-12

### Changed
- The menu bar hourglass animation lets macOS group its timer with others, which saves a little energy while a watch is running

### Website
- Rebuilt with anime.js 4.5 (bundled, MIT, no external requests). The hero is a guided Mac: open the menu, choose Watch a region, drag around a build, pick a mode and get the alert, or press Show me to watch it play itself
- Calmer look: soft off-white page, a centered headline over a large Mac on a colorful field, pill buttons, and a bright gradient footer. The header, progress bar and logo take the color of the section you are in
- Footer wordmark made of dots that scatter from the cursor and spring back, a purple logo, a circular reveal when switching to dark mode, a tilting Mac, floating shapes and a ticker that leans as you scroll
- Scroll-drawn timeline with animated scenes, a live scanning chart for the four modes, a Desktops demo with a scripted run, a privacy pipeline that shows each step, a marquee, sand hourglasses, magnetic buttons and a confetti burst on download
- Fixed floating shapes that jumped when you moved the mouse over the footer, made all background shapes drift with CSS so they stay smooth when the page changes, and made the FAQ close with a smooth slide

## [0.2.2] - 2026-11

### Added
- Alerts say how long the job took, for example "done after 12m 04s", and the watch card shows the running time
- Unit tests for the detection logic, run on every push

### Changed
- The website deploy is split into build and deploy jobs, which fixes its occasional "artifact not found" failure
- Link previews now show an image card, and there is a 404 page

## [0.2.1] - 2026-11

### Fixed
- A window watch keeps working when you switch to another Desktop or minimize the window. macOS stops drawing such windows, so ScreenCaptureKit returned a black picture (and a false "stopped"); Waiting Room now reads those windows straight from WindowServer
- Blank captures of a window are ignored instead of being treated as a change
- The watch card says "On another Desktop. Still watching." while this is in use

## [0.2] - 2026-11

### Added
- Watches capture the window under the selection, so they keep working when another window covers it, and follow the window if it moves
- *Text* alert mode: alert when a phrase appears in the region
- *Build*, *Download* and *AI agent* presets
- On-screen corner brackets around watched regions that pulse while the region changes and turn green when done
- Live activity line and a quiet-time ring on every watch card
- Global shortcut (Control-Option-W) to start a selection from any app
- Pause all watches, chime toggle, and open at login
- Animated menu bar hourglass, animated alert banner with a countdown bar, and a size readout while selecting
- `scripts/make-dmg.sh` and a Release workflow that builds the DMG on a macOS runner

### Changed
- The website now serves the newest GitHub Release and shows its version, size and checksum

## [Unreleased]

### Added
- Project website in `website/`, deployed with GitHub Pages
- `Package.swift` so the app builds with `swift build`
- Continuous integration, issue templates, `CONTRIBUTING.md` and `SECURITY.md`

### Changed
- README rewritten to match the app's actual behavior, including the third alert mode (*Any change*) and the macOS 14 requirement

## [0.1] - 2026-10

### Added
- Menu bar app that watches any region of any connected display
- Multiple simultaneous watches
- Alert modes: *Stops*, *Starts* and *Any change*
- Pixel-level change detection that ignores blinking elements
- Adjustable settle time and sensitivity
- On-device text recognition with a success or error summary
- On-screen banner, macOS notification and chime
- Capture pauses while the screen sleeps or the session is locked
