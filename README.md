# Assetto Corsa Developer Skills

Build and troubleshoot in-car dashboards with an AI coding agent. This repository provides instructions, technical references and small Lua examples. It does not install a game plugin or a vehicle mod.

**Current skill · [AC Lua Dashboard Developer v0.1.0](skills/ac-lua-dashboard-developer/SKILL.md)**

The English guides below explain setup and usage. The skill and most technical notes are in Chinese. You can ask Codex to explain them in English. Other agents have not been tested.

## Try it in Codex

Download and extract this repository. Open PowerShell at the extracted root. Set `$project` to an existing Git development workspace outside the game installation.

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

Start Codex in the target workspace. In the [Codex CLI](https://learn.chatgpt.com/docs/developer-commands?surface=cli), type `/skills` and look for `ac-lua-dashboard-developer`. Try this read-only prompt.

```text
$ac-lua-dashboard-developer Review the bundled minimal-display example.
Explain reverse gear and the missing RPM limit in English. Do not edit files.
```

Use the full identifier above. `$ac-lua-dashboard` is not a registered alias. The source directory `skills/` is for distribution. See [installation and rollback](docs/INSTALLATION.md) for repository and user paths from the [OpenAI skills guide](https://learn.chatgpt.com/docs/build-skills).

## What you can build

| Task | Starting point |
| --- | --- |
| Read speed, RPM and gear, handle missing data | [Minimal display](skills/ac-lua-dashboard-developer/examples/minimal-display/example.md) |
| Switch layouts and preserve shared information | [Layout switching](skills/ac-lua-dashboard-developer/examples/layout-switch/example.md) |
| Combine a dial, startup sweep, input, pages and alerts | [Nine components](skills/ac-lua-dashboard-developer/examples/components/example.md) |
| Diagnose timing and recovery | [Measurement probe](skills/ac-lua-dashboard-developer/examples/diagnostics/example.md) |

Codex reads `SKILL.md` for decisions, then loads relevant `references/`, `examples/` and `case-studies/`. Optional `scripts/` would contain automation. This version needs none. See [usage](docs/USAGE.md) and [architecture](docs/ARCHITECTURE.md).

## Evidence and limits

SDK checks cover vehicle Scriptable Display declarations in CSP 0.2.11 and 0.3.1. [In-game evidence](skills/ac-lua-dashboard-developer/case-studies/valhalla-integrated.md) covers a specific integration on AC 1.16.4 x64 with CSP 0.3.2-preview2 build 4305. Observed startup, layout changes, live data and Android Auto coexistence were specific to that test car. Alerts used simulated display inputs. Generic entry templates have only been exercised offline. Recheck each car's bindings, calibration and resources. No guarantee of pixel-perfect OEM reproduction, GPU performance or compatibility across builds.

## 中文介绍

这是面向 Assetto Corsa 模组开发者的 AI Agent 技能库。当前仅提供车载 CSP Lua 仪表开发技能，支持数据读取、绘制、动画、按键、页面管理和故障排查。请把技能目录复制到开发仓库的 `.agents/skills/` 下，在 Codex 中输入 `/skills` 检查，再用 `$ac-lua-dashboard-developer` 调用。不要将技能包安装到游戏或车辆目录。实测范围见上方记录。

## Roadmap

CSP materials, general mod diagnosis, 3D assets, vehicle physics and OEM dashboard reconstruction are planned topics. No additional skill ships in this version.

[Changes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Sources and rights](docs/ARCHITECTURE.md#sources-and-rights)

## License

[MIT](LICENSE) covers original project materials. Third-party works remain under their own terms.
