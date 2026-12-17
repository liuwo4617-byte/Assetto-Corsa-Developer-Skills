![Assetto Corsa Developer Skills](assets/branding/banner.png)

<p align="center"><a href="skills/ac-lua-dashboard-developer/SKILL.md"><img alt="Skill v0.1.0" src="assets/badges/version.svg"></a> <a href="docs/INSTALLATION.md"><img alt="Codex" src="assets/badges/agent.svg"></a> <a href="skills/ac-lua-dashboard-developer/references/compatibility.md"><img alt="CSP Lua" src="assets/badges/runtime.svg"></a> <a href="LICENSE"><img alt="MIT" src="assets/badges/license.svg"></a></p>

[**English**](README.md) · [简体中文](README.zh-CN.md) · [Install](#try-it-in-codex) · [Components](#component-library) · [Game tests](#in-game-results) · [Roadmap](#roadmap)

**Build and debug Assetto Corsa dashboards with Codex.** [AC Lua Dashboard Developer](skills/ac-lua-dashboard-developer/SKILL.md) helps you connect vehicle signals to a Custom Shaders Patch (CSP) Scriptable Display. Start with a speed readout or add pages, animated gauges and warnings to an existing script.

Install the skill in a development workspace. It gives the agent guidance and examples without installing a plugin or changing a car.

![Live simulated speed and RPM as the display switches from Road to Sport and back](assets/demos/layout-switch.gif)

**Offline demo** · Road and Sport share one RPM scale. Watch the needle continue clockwise as RPM rises through a layout change. All dashboard images here use synthetic inputs and substitute fonts. [Compare stills](#dashboard-gallery) or [read the in-game results](#in-game-results).

## Try it in Codex

**1. Copy one folder.** Download and extract the repository. Run PowerShell at the extracted root. Set `$project` to an existing Git workspace outside the game installation. The command stops if the skill is already there.

<details>
<summary>Show PowerShell installation commands</summary>

```powershell
$project = 'D:\Projects\DashboardLab'
$src = Get-Item -LiteralPath './skills/ac-lua-dashboard-developer' -ErrorAction Stop
if (!(Test-Path -LiteralPath $project -PathType Container)) { throw 'Project missing' }
$parent = Join-Path $project '.agents/skills'
$dest = Join-Path $parent $src.Name
if (Test-Path -LiteralPath $dest) { throw 'Skill already exists' }
New-Item -ItemType Directory -Path $parent -Force -ErrorAction Stop | Out-Null
Copy-Item -LiteralPath $src.FullName -Destination $dest -Recurse -ErrorAction Stop
Get-Item -LiteralPath (Join-Path $dest 'SKILL.md') -ErrorAction Stop
```

</details>

**2. Check discovery.** Open Codex CLI in the target workspace. Type `/skills` and look for `ac-lua-dashboard-developer`. The entry should be at `.agents/skills/ac-lua-dashboard-developer/SKILL.md`. [Installation and rollback](docs/INSTALLATION.md) · [Codex skills guide](https://learn.chatgpt.com/docs/build-skills)

**3. Try a read-only request.**

```text
$ac-lua-dashboard-developer Review the bundled minimal-display example.
Explain reverse gear and missing rpmLimiter in English. Do not edit files.
```

Check the answer against [dashboard.lua](skills/ac-lua-dashboard-developer/examples/minimal-display/dashboard.lua). Reverse shows `R`. A missing limit shows `RPM SCALE --` while a valid RPM reading remains visible. Most technical notes are in Chinese. Ask Codex for an English explanation when needed.

## Dashboard gallery

- **Read live data** · Show speed, gear and RPM without hiding valid readings when one signal drops out.
- **Switch pages** · After binding a button, tap to cycle through drive, fuel and trip views. Hold to change layouts.
- **Trace a fault** · Check whether the script runs, then inspect the canvas, missing resources and [timing windows](skills/ac-lua-dashboard-developer/references/performance-and-diagnostics.md).

| Road · 128 km/h | Sport · 182 km/h |
| --- | --- |
| ![Road](assets/previews/dashboard-road.png) | ![Sport](assets/previews/dashboard-sport.png) |
| 5,200 rpm · fourth gear | 7,280 rpm · fourth gear |

| Startup sweep | Warning priority |
| --- | --- |
| ![Boot arc and idle needle](assets/demos/startup-sweep.gif) | ![Fuel, coolant, engine, clear](assets/demos/warning-system.gif) |
| The arc hands over to the RPM needle. [Sequence code](skills/ac-lua-dashboard-developer/examples/components/sequence.lua) | Higher-priority alerts take over, then clear. [Alert code](skills/ac-lua-dashboard-developer/examples/components/alerts.lua) |

<details>
<summary>See the single-file starter display</summary>

![Segmented RPM bar with speed, gear and RPM](assets/previews/minimal-dashboard.png)

Start with the [minimal example](skills/ac-lua-dashboard-developer/examples/minimal-display/example.md) to isolate data and canvas issues before adding multiple pages.

</details>

## Component library

Pick just the modules you need from the [nine-component example](skills/ac-lua-dashboard-developer/examples/components/example.md). If your car already has `script.update`, keep it. Create state once per display, update once per callback and pass the same snapshot to the renderer.

| Module | What it does |
| --- | --- |
| [`needle.lua`](skills/ac-lua-dashboard-developer/examples/components/needle.lua) | Map RPM to an angle and three needle vertices. |
| [`scale.lua`](skills/ac-lua-dashboard-developer/examples/components/scale.lua) | Generate major and minor ticks and the visible arc. |
| [`atlas.lua`](skills/ac-lua-dashboard-developer/examples/components/atlas.lua) | Look up UV coordinates for digits and symbols. |
| [`sequence.lua`](skills/ac-lua-dashboard-developer/examples/components/sequence.lua) | Time the startup sweep, handover and shutdown fade. |
| [`pages.lua`](skills/ac-lua-dashboard-developer/examples/components/pages.lua) | Wait for resources and commit layout and page changes together. |
| [`button.lua`](skills/ac-lua-dashboard-developer/examples/components/button.lua) | Separate taps from holds and cancel input on focus loss. |
| [`alerts.lua`](skills/ac-lua-dashboard-developer/examples/components/alerts.lua) | Prioritize warnings and give each a separate clearing threshold. |
| [`telemetry.lua`](skills/ac-lua-dashboard-developer/examples/components/telemetry.lua) | Normalize readings and restart fuel estimates after interruptions. |
| [`preferences.lua`](skills/ac-lua-dashboard-developer/examples/components/preferences.lua) | Validate saved choices and retry rejected writes explicitly. |

[Standalone recipes](skills/ac-lua-dashboard-developer/examples/components/recipes.lua) · [Layout and parking overlay](skills/ac-lua-dashboard-developer/examples/layout-switch/example.md) · [Timing probe](skills/ac-lua-dashboard-developer/examples/diagnostics/example.md)

## Development workflow

![Inspect, bind, render and verify](assets/diagrams/workflow.svg)

1. **Inspect** the [display configuration](skills/ac-lua-dashboard-developer/references/configuration.md). Identify the driver display, its canvas and the script that actually runs.
2. **Bind** [vehicle data](skills/ac-lua-dashboard-developer/references/vehicle-data.md) with explicit units and missing-value handling. Recheck keys, thresholds and RPM calibration for each car.
3. **Render** the snapshot using the [drawing guide](skills/ac-lua-dashboard-developer/references/drawing-and-layout.md). Test fallback text before depending on an atlas.
4. **Verify** with [offline checks](skills/ac-lua-dashboard-developer/examples/components/check.lua), then test in an authorized vehicle copy. Record changes and a rollback path.

<details>
<summary>How Codex uses the skill</summary>

![Entry file, references, examples and case studies](assets/diagrams/architecture.svg)

The agent reads `SKILL.md` and follows relevant links into `references/`, `examples/` and `case-studies/`. The package includes 11 reference articles, four example suites and two vehicle reports. No separate automation scripts are required.

</details>

## In-game results

The [Valhalla integration report](skills/ac-lua-dashboard-developer/case-studies/valhalla-integrated.md) covers one vehicle-specific integration in solo practice at Magione on **AC 1.16.4 x64 · CSP 0.3.2-preview2 / 4305**. These figures come from the final recording interval.

| Measurement | Observed |
| --- | ---: |
| Recorded duration | 1,108.385 s |
| Successful display callbacks | 31,720 |
| Callback rate across 101 stable windows | 28.604 Hz |
| Mean update time | 18.645 μs |
| Mean draw submission time | 69.866 μs |
| Four layout transitions | 325.533–330.179 ms |

The driver display and Android Auto ran together. The warning test injected simulated values into the display only. Callback rate measures display updates. These measurements do not establish game FPS, GPU cost or long-term stability.

The [SDK comparison](skills/ac-lua-dashboard-developer/references/compatibility.md) covers declarations in CSP 0.2.11 and 0.3.1. Generic entry templates have only been tested offline. Other builds, cars and agents need separate checks.

## FAQ

**Why is the screen still blank after installing the skill?** Installation gives Codex access to the examples. To display one in a car, you still need a working Scriptable Display binding. Start by checking the configured mesh and script path. Keep the existing car files backed up.

**Can I use the same keys on every car?** The generic template ships with no keyboard binding. Check existing controls first. [Input and timing](skills/ac-lua-dashboard-developer/references/timing-and-animation.md) explains how to distinguish a held button from a toggle.

## Roadmap

**Available** · AC Lua Dashboard Developer v0.1.0.

**Planned** · Five additional skills are under consideration. None ships in this version.

| Planned skill | Proposed scope |
| --- | --- |
| AC CSP Material Developer | Material matching and emissive surfaces |
| AC Mod Debugger | Fault isolation across mod systems |
| AC 3D Asset Workflow | Mesh hierarchy, UVs and export checks |
| AC Vehicle Physics Engineer | Physics parameters and telemetry checks |
| AC OEM Dashboard Recreation | Reference measurement and visual comparison |

## Documentation and license

[Usage](docs/USAGE.md) · [Architecture](docs/ARCHITECTURE.md) · [Changes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md)

Original project materials are covered by the [MIT license](LICENSE). [Third-party works](docs/ARCHITECTURE.md#sources-and-rights) retain their own terms.

<p align="center"><a href="assets/branding/logo.svg"><img src="assets/branding/logo.png" width="64" alt="ACDS"></a></p>
