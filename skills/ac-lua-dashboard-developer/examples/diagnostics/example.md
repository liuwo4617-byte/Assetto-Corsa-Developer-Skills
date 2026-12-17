# AC-LUA-EX-0004 · 回调节奏与分段计时

2026-12-18 · 车辆 ac_car_scriptable_display。依据[双版 SDK 与诊断边界](../../references/performance-and-diagnostics.md)中 CSP 0.2.11、0.3.1 的 sim.time、sim.frame 和 ac.perfBegin/End。采样算法为本项目原创。签名 **SOURCE_CONFIRMED**，计时语义 **DOCUMENTED**，本例合成输入 **STATIC_TESTED**。[Valhalla 实测](../../case-studies/valhalla-integrated.md)仅确认专车入口的 300 间隔窗口与计时包装运行，未核验调试器读数。

[probe.lua](probe.lua) 不注册回调，不写日志和存储。仅在获准诊断时接入已有更新函数。以下为接线示意，模块路径与宿主输出需单独核验。每个屏幕持有自己的采样器，标记也应区分屏幕。

```lua
local probe = require('probe')
local observe = probe.window(120)

-- Call after an existing update. Pass nil for excluded samples.
local function cadence(frame, sim, reset)
  if not sim then return observe(nil) end
  local group
  if not reset and frame and frame.animation.state == 'live'
      and not frame.nav.old and not frame.alert and not sim.isPaused
      and not sim.isReplayActive then
    group = frame.nav.layout .. '/' .. frame.nav.page
  end
  return observe(group, sim.time, sim.frame)
end

-- Replace the original call for a short run. Never update twice.
local function timedUpdate(update, dt, car, sim, button, power)
  return probe.measured(ac, 'cluster.update', update, dt, car, sim, button, power)
end
```

- 每次回调均向 observe 传样，包括暂停、过渡与断连。按车辆、重置或会话变化传 reset=true，缺少 sim 直接调用 observe(nil)。首次采样只设基线。布局或页面变更、毫秒值或帧号不递增也重新设基线。非法值或空组清窗。高频下相同毫秒样本会使窗口重新开始，需报告舍弃原因。120 是示例间隔数。
- 返回第二值为 baseline、reset、collecting 或 complete。只有 complete 的第一值是报告。累计 N 个间隔，回调 Hz = 1000 × N / elapsedMs，meanMs = elapsedMs / N。frameSpan 累加渲染帧索引差，gapIntervals 统计差大于 1 的间隔数量，maxMs 保留最长间隔。相邻窗口共用边界样本。不要从间隔推断丢帧原因。测转场另开组，稳定窗口不含转场。
- measured 只保留首个返回值。缺少任一计时函数时直接调用原函数，不能将缺计时读成零。被测函数抛错时结束同名标记并继续抛出，宿主计时函数本身失败不在保护范围内。绘制可同理使用另一固定键。避免嵌套重名、每帧拼接键或输出每帧日志。对照移除计时代码的运行，结束时还原原调用。
- [check.lua](check.lua) 以虚拟毫秒 1000、1020、1060、1100 与帧号 100、101、103、105 验证三个间隔得到 30 Hz、帧跨度 5、两个跨帧间隔。另测暂停、换组、倒退、异常时间、重新稳定到 50 Hz 和计时配对。只在 LuaJIT 2.1 下验证模拟输入，未验证 Lua App Debug 显示或游戏内性能。
