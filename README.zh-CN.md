![Assetto Corsa Developer Skills](assets/branding/banner.png)

<p align="center"><a href="releases/v0.2.0/RELEASE_NOTES.md"><img alt="Skill v0.2.0" src="assets/badges/version.svg"></a> <a href="releases/v0.2.0/README.md"><img alt="Codex" src="assets/badges/agent.svg"></a> <a href="#组件库与技术架构"><img alt="CSP Lua" src="assets/badges/runtime.svg"></a> <a href="LICENSE.md"><img alt="MIT" src="assets/badges/license.svg"></a></p>

[English](README.md) · **简体中文**　 [安装](#安装) · [画廊](docs/gallery.zh-CN.md) · [游戏实测](#final-a-游戏实测)

[v0.2.0 版本说明](releases/v0.2.0/RELEASE_NOTES.md) · [v0.1.0 存档](docs/stable.md) · [许可](LICENSE.md)

# Assetto Corsa Developer Skills

用 Codex 开发 CSP Lua 车载仪表。从一根指针开始，逐步加入页面和告警，再回放同一组输入，找出显示结果从哪里开始变化。**AC Lua Dashboard Developer** 提供车载 Scriptable Display 开发指南与示例。

![综合仪表离线演示，时长 23 秒](docs/showcase/demos/flagship.gif)

**OFFLINE SIMULATION** · 23 秒 · 所有仪表画面均使用合成数据。[查看静帧和分项演示](docs/gallery.zh-CN.md)。

## v0.2.0 新增功能

仪表现在可以在资源恢复后重新显示内容，平滑更新读数，并根据菜单焦点分配按键。行程数据、历史消息、临时页面和双视口地图可以在同一块屏幕上切换。

| 功能 | v0.1.0 稳定版 | v0.2.0 |
| --- | --- | --- |
| 组件库 | 9 个模块 | 14 个模块 |
| 启动 | 指针自检 | 首帧处理与资源恢复 |
| 动画 | 指针映射 | 动画过渡与数字平滑 |
| 操作 | 按键与切页 | 菜单焦点与布局确认 |
| 行车信息 | 当前告警 | 行车电脑与消息历史 |
| 视图 | Road 与 Sport 布局 | 只读模式、临时覆盖与地图投影 |
| 仓库检查 | 离线示例 | 回放版本记录与基线诊断 |

### 动态画廊与高清图

**OFFLINE SIMULATION** · 观察菜单焦点如何移动。点击下方双视口静帧可查看投影细节。

![菜单导航与焦点变化](docs/showcase/demos/menu-navigation.gif)

[![同一条合成路径的两个视口](docs/showcase/screens/multi-view.png)](docs/showcase/screens/multi-view.png)

[13 支专项动图与 11 张静帧](docs/gallery.zh-CN.md) · [1760 × 920 原图](docs/showcase/screens/multi-view.png) · [组件对比](docs/showcase/diagrams/capabilities.png)

## Final-A 游戏实测

**IN-GAME VERIFIED** · 仅限 AC 1.16.4 x64、CSP 0.3.2-preview2 / 4305、单车临时入口及已测分支。实际驾驶采样达到 6 挡、约 254 km/h，停车后 Trip 显示 3.043 km。实键测试覆盖单键切页与布局切换。原部署已恢复。

**IN-GAME SYNTHETIC INPUT** · 资源故障、模式切换、地图、告警抢占和断连恢复均通过注入数据观察显示端响应。真实模式与路径源仍关闭。

### 修订轮计时

全程 296.95 秒，共 8377 次回调。下表取其中九个行驶窗口，覆盖 2700 个回调间隔，包含转向、切页与短暂停车。

| 指标 | 观测值 |
| --- | --- |
| 回调间隔均值 / 最大值 | 36.16 / 93.15 ms |
| 逻辑耗时均值 | 39.69 μs |
| 绘制提交均值 | 171.73 μs |
| 窗口内逻辑与提交合计峰值 | 0.827 ms |

另一次双视口采样的合计峰值约 **4.28 ms**，原因未明。计时不含 GPU 完成时间、宿主造数、标记和日志。两轮留存日志均未见 `FA_ERR`。缺少独立 FPS、严格等时长对照及长期稳定性数据。

<details>
<summary>展开查看未验证范围和证据</summary>

未独立验证里程精度。仍缺冷启落盘、等待中取消、首帧与残影逐帧判读、回放追赶、低速抖动、四键实体绑定、消息多页、真实油耗、跨会话存储及真实低油、过热和损坏事件。

未确认真实模式 ID 与时效、真实路径、地图开放端点、换版旧线残留、真实断连、完整车机交互和其他显示区回归。标记修订仅在受测视角通过，文字缩小、转向遮挡及其他视角仍需考虑。

CSP 0.2.11、0.3.1 仅有 SDK 核对记录。Final-B 仅做离线检查，未重测官方验证器、新宿主发现、模型路由或 SDK 归档。

</details>

## 组件库与技术架构

![状态更新与绘制路径](docs/showcase/diagrams/architecture.png)

从组合示例的 `dashboard.lua` 进入，跟踪遥测信号如何更新显示状态，再查看绘制命令。

- **1N–1O** · 先检查启动和资源恢复，再调整指针动画和数字平滑。
- **1P–1Q** · 将按键分配给当前菜单，更新行程数据与消息历史。
- **1R–1S** · 只读驾驶模式，不回写车辆。可临时覆盖页面，或将同一路径投影到不同视口。

## 自动化回放与诊断

**OFFLINE SIMULATION** · 以下命令仅适用于已配置测试依赖的维护仓库。分发包不含工具和样本。

```powershell
python.exe -B tests/replay_dashboard.py
python.exe -B tests/replay_baseline.py --diagnose-baseline
```

1. **1T–1U** · 两轮回放合成输入，分别记录断言版本与实现版本，识别版本变化。
2. **1V–1W** · 对 `replay_baseline.py` 使用 `--generate` 新建候选，再用 `--compare` 定位首个差异。已有候选会保留。
3. **1X–1Y** · 只读定位正式基线的首个字段差异或结构错误。

[回放流程图](docs/showcase/diagrams/verification.png)

## 安装

请准备游戏目录之外的空白开发仓库，下载[独立安装包](releases/v0.2.0/ac-lua-dashboard-developer-v0.2.0-dist.zip)。

1. 对照可信副本核对[未签名的 SHA-256](releases/v0.2.0/ac-lua-dashboard-developer-v0.2.0-dist.zip.sha256)，按 [PowerShell 安装说明](releases/v0.2.0/README.md)操作。
2. 解压至 `.agents/skills/`。若已有 `ac-lua-dashboard-developer` 则停止，避免混装。
3. 在项目中新建 Codex 会话。安装不改动车辆，游戏显示另需有效的显示绑定。

### 在 Codex 中试用

```text
$ac-lua-dashboard-developer
只读检查 minimal-display 示例，解释限转值缺失时的显示策略。
不要访问车辆。
```

```text
$ac-lua-dashboard-developer
基于组合示例设计一次告警抢占 Trip 页的离线测试。
列出告警前、告警中、解除后各自预期的页面，不改文件。
```

## 版本与许可

[v0.2.0 版本说明](releases/v0.2.0/RELEASE_NOTES.md) · 安装包包含 46 个技能文件、两份 MIT 全文及一份复用清单。[v0.1.0](docs/stable.md) 单独保留。

项目软件及原创文档采用 MIT，新增视觉资产另有使用条件。详见[许可与署名](LICENSE.md)。
