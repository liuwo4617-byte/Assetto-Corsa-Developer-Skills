# Working with the dashboard skill

## Read-only smoke test

```text
$ac-lua-dashboard-developer Read examples/minimal-display/dashboard.lua.
Explain how reverse gear and missing rpmLimiter are displayed. Do not edit files.
```

Expect a reference to [dashboard.lua](../skills/ac-lua-dashboard-developer/examples/minimal-display/dashboard.lua), reverse shown as R and a missing scale shown as RPM SCALE --. Numeric RPM can remain valid.

## Review your own code

```text
$ac-lua-dashboard-developer Review my attached Scriptable Display for CSP 0.3.1.
Keep script.update. Propose a startup sweep and a low-fuel overlay.
List required signals, failure cases and a rollback plan. Wait before editing.
```

Provide the script type, target build, canvas size, permitted files and expected behaviour. Ask for the smallest reproducible change. Check static evidence separately from game observations. A button mapping or RPM scale from one car needs independent validation on another.

## 中文示例

```text
$ac-lua-dashboard-developer 请只读分析我提供的仪表脚本，检查按键切页、
转速量程和缺失数据处理。区分 SDK 声明、离线测试与游戏实测。
```
