![Assetto Corsa Developer Skills](assets/branding/banner.png)

<p align="center"><a href="skills/ac-lua-dashboard-developer/SKILL.md"><img alt="Skill v0.1.0" src="assets/badges/version.svg"></a> <a href="docs/INSTALLATION.md"><img alt="Codex" src="assets/badges/agent.svg"></a> <a href="skills/ac-lua-dashboard-developer/references/compatibility.md"><img alt="CSP Lua" src="assets/badges/runtime.svg"></a> <a href="LICENSE"><img alt="MIT" src="assets/badges/license.svg"></a></p>

[English](README.md) · [**简体中文**](README.zh-CN.md) · [安装](#在-codex-中试用) · [组件库](#组件库) · [实测](#游戏实测) · [路线图](#路线图)

**用 Codex 开发和排查 Assetto Corsa 车载数字仪表。** [AC Lua Dashboard Developer](skills/ac-lua-dashboard-developer/SKILL.md) 帮你把车辆信号接入 Custom Shaders Patch（CSP）的 Scriptable Display。可以从一个车速读数开始，也可以给现有 Lua 脚本加上页面、动态指针和告警。

将技能装在开发工作区，供 AI 助手查阅技术资料和代码示例。安装过程不向游戏加载插件，也不改动车辆。

![模拟车速与转速持续刷新，仪表从 Road 切换到 Sport 再返回](assets/demos/layout-switch.gif)

**离线演示** · Road 和 Sport 共用同一转速量程。切换布局时，转速升高，指针仍沿顺时针前进。本页仪表图均使用模拟数据与替代字体。可[查看静态对比](#仪表图集)或[阅读游戏实测](#游戏实测)。

## 在 Codex 中试用

**1. 复制技能目录。** 下载并解压仓库，在解压后的仓库根目录打开 PowerShell。把 `$project` 改为游戏安装目录之外的现有 Git 工作区。若已安装同名技能，命令会停止。

<details>
<summary>展开 PowerShell 安装命令</summary>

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

**2. 检查是否被发现。** 在目标工作区打开 Codex CLI，输入 `/skills`，查找 `ac-lua-dashboard-developer`。入口应位于 `.agents/skills/ac-lua-dashboard-developer/SKILL.md`。[安装与回退](docs/INSTALLATION.md) · [Codex 技能指南](https://learn.chatgpt.com/docs/build-skills)

**3. 试一次只读调用。**

```text
$ac-lua-dashboard-developer 只读检查包内的 minimal-display 示例。
说明倒挡如何显示，以及缺少 rpmLimiter 时如何处理。不要修改文件。
```

可以对照 [dashboard.lua](skills/ac-lua-dashboard-developer/examples/minimal-display/dashboard.lua) 核实答案。倒挡显示 `R`。缺少限转值时显示 `RPM SCALE --`，有效的转速数字仍会保留。

## 仪表图集

- **读取实时数据**。显示车速、挡位和转速，单项信号缺失时保留其他有效读数。
- **切换页面**。组合示例中，接好按键后可短按切换驾驶、燃油和行程页，长按切换布局。
- **排查故障**。先确认脚本是否运行，再检查画布、资源加载及[计时窗口](skills/ac-lua-dashboard-developer/references/performance-and-diagnostics.md)。

| Road · 128 km/h | Sport · 182 km/h |
| --- | --- |
| ![Road](assets/previews/dashboard-road.png) | ![Sport](assets/previews/dashboard-sport.png) |
| 5,200 rpm · 四挡 | 7,280 rpm · 四挡 |

| 启动扫描 | 告警优先级 |
| --- | --- |
| ![启动亮弧与怠速指针](assets/demos/startup-sweep.gif) | ![低油量、水温、发动机故障与解除](assets/demos/warning-system.gif) |
| 亮弧结束后由实时转速针接管。[启动逻辑](skills/ac-lua-dashboard-developer/examples/components/sequence.lua) | 高优先级告警接管显示，解除后恢复。[告警逻辑](skills/ac-lua-dashboard-developer/examples/components/alerts.lua) |

<details>
<summary>展开查看单文件基础仪表</summary>

![分段转速条、速度、挡位与转速](assets/previews/minimal-dashboard.png)

从[最小示例](skills/ac-lua-dashboard-developer/examples/minimal-display/example.md)开始，先核对画布和数据，再接入多页面。

</details>

## 组件库

从[九组件组合示例](skills/ac-lua-dashboard-developer/examples/components/example.md)中按需选用模块。如果已有 `script.update`，请保留原回调。每块屏幕只初始化一次，每次回调只推进一次状态，绘制复用同一份数据快照。

| 模块 | 用途 |
| --- | --- |
| [`needle.lua`](skills/ac-lua-dashboard-developer/examples/components/needle.lua) | 将转速映射到角度与指针三角形的三个顶点。 |
| [`scale.lua`](skills/ac-lua-dashboard-developer/examples/components/scale.lua) | 生成主次刻度，计算当前进度弧。 |
| [`atlas.lua`](skills/ac-lua-dashboard-developer/examples/components/atlas.lua) | 按字符查找数字和符号的贴图坐标。 |
| [`sequence.lua`](skills/ac-lua-dashboard-developer/examples/components/sequence.lua) | 控制启动扫描、实时指针接管与关机渐隐。 |
| [`pages.lua`](skills/ac-lua-dashboard-developer/examples/components/pages.lua) | 等待资源就绪，再一起应用布局和页面变更。 |
| [`button.lua`](skills/ac-lua-dashboard-developer/examples/components/button.lua) | 区分短按和长按，失焦时取消未完成的操作。 |
| [`alerts.lua`](skills/ac-lua-dashboard-developer/examples/components/alerts.lua) | 按优先级显示告警，为触发和解除分别设置阈值。 |
| [`telemetry.lua`](skills/ac-lua-dashboard-developer/examples/components/telemetry.lua) | 统一车辆读数的表达，数据中断后重建油耗窗口。 |
| [`preferences.lua`](skills/ac-lua-dashboard-developer/examples/components/preferences.lua) | 校验保存的选项，写入失败时允许调用方重试。 |

[独立调用示例](skills/ac-lua-dashboard-developer/examples/components/recipes.lua) · [布局切换与驻车覆盖](skills/ac-lua-dashboard-developer/examples/layout-switch/example.md) · [计时探针](skills/ac-lua-dashboard-developer/examples/diagnostics/example.md)

## 开发流程

![检查显示区域、绑定信号、绘制、验证](assets/diagrams/workflow.svg)

1. **检查** [显示配置](skills/ac-lua-dashboard-developer/references/configuration.md)，确认驾驶员仪表、画布范围和实际执行的脚本。
2. **绑定** [车辆数据](skills/ac-lua-dashboard-developer/references/vehicle-data.md)，核对单位和缺失值。按目标车重新确认按键、阈值和转速标定。
3. **绘制** 同一份数据快照。按[绘制指南](skills/ac-lua-dashboard-developer/references/drawing-and-layout.md)先验证文字回退，再接入图集。
4. **验证**。先做[离线检查](skills/ac-lua-dashboard-developer/examples/components/check.lua)，再用获授权的车辆副本进游戏测试。记录改动和回退方法。

<details>
<summary>Codex 如何使用技能资料</summary>

![入口、参考、示例与案例](assets/diagrams/architecture.svg)

助手读取 `SKILL.md`，按任务选择 `references/`、`examples/` 和 `case-studies/` 下的资料。公开包包含 11 篇技术参考、4 套示例和 2 篇车辆实测记录。使用技能无需额外自动化脚本。

</details>

## 游戏实测

[Valhalla 综合仪表报告](skills/ac-lua-dashboard-developer/case-studies/valhalla-integrated.md)记录了 **AC 1.16.4 x64 · CSP 0.3.2-preview2 / 4305** 下 Magione 单车练习中的专车接线。下列数据仅取最终采样区间。

| 测量项 | 实测值 |
| --- | ---: |
| 记录时长 | 1,108.385 s |
| 成功的仪表回调 | 31,720 |
| 101 个稳定窗口的回调频率 | 28.604 Hz |
| 平均更新耗时 | 18.645 μs |
| 平均绘制提交耗时 | 69.866 μs |
| 4 次布局切换耗时 | 325.533–330.179 ms |

驾驶员仪表与 Android Auto 同时运行。告警测试只向显示层注入模拟值，没有触发真实车辆故障。回调频率反映仪表更新节奏，不能据此推算游戏帧率、GPU 开销或长期稳定性。

[SDK 对照表](skills/ac-lua-dashboard-developer/references/compatibility.md)覆盖 CSP 0.2.11 与 0.3.1 的接口声明。通用入口模板仅经过离线验证。其他构建、车辆和 AI 助手需单独核验。

## 常见问题

**安装技能后，为什么车里没有出现仪表？** 安装后 Codex 可以读取示例。要让示例在车里运行，还需要配置 Scriptable Display。先备份原有文件，再核对目标网格和脚本路径。

**能直接沿用测试车的按键吗？** 通用模板默认没有绑定键盘。先检查目标车的按键占用，再按[输入与时序说明](skills/ac-lua-dashboard-developer/references/timing-and-animation.md)区分持续按压和翻转开关。

## 路线图

**已提供** · AC Lua Dashboard Developer v0.1.0。

**规划中** · 下列五项尚未随当前版本提供。

| 规划技能 | 计划范围 |
| --- | --- |
| AC CSP Material Developer | 材质匹配与发光表现 |
| AC Mod Debugger | 跨模块故障定位 |
| AC 3D Asset Workflow | 模型层级、UV 与导出检查 |
| AC Vehicle Physics Engineer | 物理参数和遥测核验 |
| AC OEM Dashboard Recreation | 原厂仪表量测与视觉对比 |

## 文档与许可

[使用指南](docs/USAGE.md) · [架构说明](docs/ARCHITECTURE.md) · [变更记录](CHANGELOG.md) · [贡献指南](CONTRIBUTING.md)

项目原创内容采用 [MIT 许可证](LICENSE)。[第三方内容](docs/ARCHITECTURE.md#sources-and-rights)保留各自的授权条件。

<p align="center"><a href="assets/branding/logo.svg"><img src="assets/branding/logo.png" width="64" alt="ACDS"></a></p>
