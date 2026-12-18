![Assetto Corsa Developer Skills](assets/branding/banner.png)

<p align="center"><a href="releases/v0.2.0/RELEASE_NOTES.md"><img alt="Skill v0.2.0" src="assets/badges/version.svg"></a> <a href="releases/v0.2.0/README.md"><img alt="Codex" src="assets/badges/agent.svg"></a> <a href="#component-library-and-architecture"><img alt="CSP Lua" src="assets/badges/runtime.svg"></a> <a href="LICENSE.md"><img alt="MIT" src="assets/badges/license.svg"></a></p>

**English** · [简体中文](README.zh-CN.md)　 [Installation](#installation) · [Gallery](docs/gallery.md) · [Test results](#final-a-in-game-results)

[v0.2.0 Release Notes](releases/v0.2.0/RELEASE_NOTES.md) · [v0.1.0 archive](docs/stable.md) · [License](LICENSE.md)

# Assetto Corsa Developer Skills

Build a CSP Lua instrument cluster with Codex. Start with a single gauge, add pages and alerts, then replay the same inputs to find where the display changed. **AC Lua Dashboard Developer** provides guidance and examples for vehicle Scriptable Displays.

![23-second offline cluster demonstration](docs/showcase/demos/flagship.gif)

**OFFLINE SIMULATION** · 23 seconds · All dashboard visuals use synthetic data. [Browse the stills and individual loops](docs/gallery.md).

## What's New in v0.2.0

The cluster can now recover missing resources, smooth a changing readout and keep track of which menu owns a button press. Trip data and message history share the display with temporary pages and two map views.

| Area | v0.1.0 stable | v0.2.0 |
| --- | --- | --- |
| Components | 9 modules | 14 modules |
| Startup | Needle sweep | First frame and resource recovery |
| Motion | Needle mapping | Animated transitions and numeric smoothing |
| Controls | Buttons and page switching | Menu focus and layout confirmation |
| Driver information | Active alerts | Trip computer and message history |
| Views | Road and Sport layouts | Read-only mode input, overlays and map projection |
| Repository checks | Offline examples | Versioned replay and baseline diagnostics |

### Dashboard gallery

**OFFLINE SIMULATION** · Watch the menu selection move, then inspect the dual viewport at full resolution.

![Menu navigation and focus](docs/showcase/demos/menu-navigation.gif)

[![Two projected views of a synthetic route](docs/showcase/screens/multi-view.png)](docs/showcase/screens/multi-view.png)

[13 feature loops and 11 stills](docs/gallery.md) · [1760 × 920 original](docs/showcase/screens/multi-view.png) · [Component comparison](docs/showcase/diagrams/capabilities.png)

## Final-A in-game results

**IN-GAME VERIFIED** · One car, a temporary entry point, AC 1.16.4 x64 and CSP 0.3.2-preview2 / 4305. Driving samples reached sixth gear and about 254 km/h. Trip showed 3.043 km after stopping. Physical button tests covered single-button paging and layout changes. The original deployment was restored.

**IN-GAME SYNTHETIC INPUT** · Injected resource faults, mode changes, maps, alert preemption and disconnect recovery tested display responses. Live mode and route sources remain disabled.

### Timing during the revised run

The run lasted 296.95 s with 8,377 callbacks. Nine driving windows included turns, page changes and brief stops. The following measurements cover 2,700 callback intervals.

| Measurement | Observed |
| --- | --- |
| Callback interval, mean / max | 36.16 / 93.15 ms |
| Mean logic time | 39.69 μs |
| Mean draw submission | 171.73 μs |
| Peak logic + submission in these windows | 0.827 ms |

A separate dual-viewport sample peaked at **4.28 ms** combined. The cause remains unknown. Timing excludes GPU completion, host input generation, markers and logging. Neither run logged `FA_ERR`. Independent FPS, matched-duration comparisons and long-term stability remain unmeasured.

<details>
<summary>Coverage limits and evidence</summary>

No mileage accuracy claim. Open items include cold-start persistence, cancellation while waiting, frame-by-frame startup and ghosting, replay catch-up, low-speed jitter, four physical controls, multipage history, real consumption, cross-session storage and real low-fuel, overheating or damage events.

Mode IDs and freshness, real routes, open endpoints, stale lines after revisions, real disconnects, full infotainment interaction and other display regions remain unverified. The revised marker passed in the tested view only. Smaller text and steering occlusion remain concerns.

CSP 0.2.11 and 0.3.1 have SDK evidence only. Final-B used offline checks. The official validator, fresh host discovery, model routing and SDK archive were not rechecked.

</details>

## Component library and architecture

![State updates and drawing paths](docs/showcase/diagrams/architecture.png)

Start with `dashboard.lua` in the combined example. Follow a signal from telemetry to display state, then inspect the drawing commands.

- **1N–1O** · Check startup and resource recovery before tuning needle motion and numeric smoothing.
- **1P–1Q** · Route input to the active menu, then update trip data and message history.
- **1R–1S** · Read a mode without writing to the vehicle. Show a temporary page or project a route into separate viewports.

## Replay and diagnostics

**OFFLINE SIMULATION** · These commands require the separate maintenance repository and its test dependencies. The distribution omits the tools and fixtures.

```powershell
python.exe -B tests/replay_dashboard.py
python.exe -B tests/replay_baseline.py --diagnose-baseline
```

1. **1T–1U** · Replay synthetic inputs twice. Track assertion and implementation versions separately to identify drift.
2. **1V–1W** · Use `--generate` on `replay_baseline.py` to create a new candidate, then `--compare` to locate the first mismatch. Existing candidates are preserved.
3. **1X–1Y** · Diagnose the first differing field or a malformed baseline without writing to the official file.

[Replay workflow](docs/showcase/diagrams/verification.png)

## Installation

The skill is packaged separately in this tree. For a separate, empty development repository outside the game directory, use the [installation ZIP](releases/v0.2.0/ac-lua-dashboard-developer-v0.2.0-dist.zip).

1. Verify the [unsigned SHA-256](releases/v0.2.0/ac-lua-dashboard-developer-v0.2.0-dist.zip.sha256) against a trusted copy. Follow the [PowerShell instructions](releases/v0.2.0/README.md).
2. Extract into `.agents/skills/`. Stop if `ac-lua-dashboard-developer` already exists. Keep versions separate.
3. Start a fresh Codex session in the project. Installation leaves the car untouched. A working display binding is required for in-game output.

### Try it in Codex

```text
$ac-lua-dashboard-developer
Review minimal-display read-only. Explain what happens
when the rev limit is missing. Do not access a car.
```

```text
$ac-lua-dashboard-developer
Use the combined example to plan an offline test for
an alert interrupting Trip. List the expected page
before, during and after the alert. Leave files unchanged.
```

## Release and license

[v0.2.0 release notes](releases/v0.2.0/RELEASE_NOTES.md) · The installer contains 46 skill files, two MIT licenses and a reuse notice. [v0.1.0](docs/stable.md) remains separate.

Project software and original documentation use MIT. New visuals have separate terms. See [license and credits](LICENSE.md).
