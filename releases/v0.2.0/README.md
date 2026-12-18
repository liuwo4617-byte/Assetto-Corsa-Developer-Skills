# AC Lua Dashboard Developer v0.2.0

[Release Notes / 版本说明](RELEASE_NOTES.md) · [License / 许可](../../LICENSE.md)

For CSP vehicle Scriptable Displays. In PowerShell, set `$project` to an empty development repository outside the game. Run the commands below from this directory. Check the unsigned digest against a trusted copy first. Stop if the skill already exists. Start a new Codex session after installation.

## 相对 v0.1.0 的变化

- 首帧与资源恢复、动画与数字平滑、菜单焦点、行车电脑与消息历史。组合示例现提供 14 个独立模块。
- 增加只读驾驶模式与临时页面覆盖、导航投影与双视口示例。真实模式与地图数据源保持关闭。模板的按键、存储和目标车接线仍需单独确认。
- 安装包只含一个技能目录，49 个文件（原 46 项、两份 MIT 全文及 NOTICE.md）。保留通用参考、四组示例和原创数字图集，移除车型案例及相关研究引用。仓库的合成回放、基线工具、验收材料和私有证据均不随包安装。

## 校验与隔离安装

从可信副本核对 [ZIP](ac-lua-dashboard-developer-v0.2.0-dist.zip)、[SHA-256](ac-lua-dashboard-developer-v0.2.0-dist.zip.sha256) 和[逐文件清单](manifest.json)。摘要用于检测变化，未做数字签名。

进入本说明所在目录，在 PowerShell 中预先将 `$project` 设为获准使用的空白开发仓库根目录。不要选择游戏或车辆目录。遇到同名安装时停止，保留旧版及自定义修改。

```powershell
$zip = Get-Item -LiteralPath './ac-lua-dashboard-developer-v0.2.0-dist.zip' -ErrorAction Stop
$expected = 'c31d4b78cfb069ddddbf337f55adefebd5db86488cab34b616bddb3804f89268'
if ((Get-FileHash -LiteralPath $zip.FullName -Algorithm SHA256).Hash -ne $expected) { throw 'SHA-256 mismatch' }
if (!$project -or !(Test-Path -LiteralPath $project -PathType Container)) { throw 'Project missing' }
$parent = Join-Path $project '.agents/skills'
$skill = Join-Path $parent 'ac-lua-dashboard-developer'
if (Test-Path -LiteralPath $skill) { throw 'Skill already exists' }
Expand-Archive -LiteralPath $zip.FullName -DestinationPath $parent -ErrorAction Stop
Get-Item -LiteralPath (Join-Path $skill 'SKILL.md') -ErrorAction Stop
```

在该仓库的新会话试用 `$ac-lua-dashboard-developer 只读检查包内 minimal-display 示例，解释限转值缺失时的显示策略，不访问车辆。` 回退时保留修改，将此次新增目录移出发现范围，再开会话复查。勿将两个版本合并解压。

## 验证边界

CSP 0.2.11、0.3.1 仅沿用 SDK 核对。既有游戏观察限于 AC 1.16.4 x64、CSP 0.3.2-preview2 / 4305 的指定单车、专用入口及受测分支。模式、地图、告警抢占与断连恢复仅有显示端合成证据。Final-B 仅做离线验证。[中文实测摘要](../../README.zh-CN.md#final-a-游戏实测) · [English results](../../README.md#final-a-in-game-results)。完整验收报告保留在维护仓库。

