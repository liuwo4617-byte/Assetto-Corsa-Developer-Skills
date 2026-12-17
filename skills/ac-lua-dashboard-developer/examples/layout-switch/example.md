# AC-LUA-EX-0002 · 双布局和驻车覆盖

2026-12-17。示例分离输入、状态更新和绘制。[CSP 0.3.1](../../references/multi-layout.md) 为 SDK 声明依据。[Valhalla 实测 AC-LUA-VAL-01](../../case-studies/valhalla-dual.md) 在 AC 1.16.4 x64、CSP 0.3.2-preview2 / 4305 上将两个模块与专车入口组合验证，布局、信息页、裁剪转场、数据映射及车机共存为 **RUNTIME_VERIFIED**。异常与驻车完整流程仅 **STATIC_TESTED**。通用适配器仅离线验证。

## 如何接入

[panel.lua](panel.lua) 返回工厂，每个显示实例构造一次。调用返回状态快照。[view.lua](view.lua) 返回绘制函数，接收快照和局部宽高。两种布局只改变转速线的上下位置和配色，中心在挡位与转速之间切换。满足驻车条件后暂时覆盖中心。示例不设置车辆快捷键，不读写偏好，不控制物理，也不依赖任何图片。

## 通用接线 · 2026-12-18

[adapter.lua](adapter.lua) 串联采样、更新和绘制。每屏传入一次本车的 readKeys 函数。它接收零基车辆索引，返回 style、page 两个布尔电平和对应的 styleHold、pageHold，不可用时返回 nil。按[输入说明](../../references/multi-layout.md)先查快捷键占用和按键类型。不要把事件脉冲当作翻转式电平。

```lua
-- After defining the vehicle-specific readKeys function:
local drawDashboard = require('adapter')(readKeys)

-- Inside the existing script.update(dt):
drawDashboard(dt, car, sim, ac.currentDisplaySize())
```

按实际部署调整模块路径，保留原有回调。示例独占局部画布。先查清屏与资源所有权，引入图片后须将 ready 常量换成真实就绪状态。车辆断开或索引改变时重建状态。暂停、回放或缺失会话时冻结交互和动画，继续刷新遥测。无有效尺寸时只更新状态。手刹大于 0.1、0.32 秒切换、低于 0.5 km/h 持续 1.5 秒等均为示例策略。

**SOURCE_CONFIRMED**　[CSP 0.3.1 发行包](https://acstuff.club/patch/?get=0.3.1) 的车辆显示 lib.lua 第 4574、4591、4696–4697 行声明 ac.StateCar 的 index、isActive、isConnected。另见[手刹](../../references/vehicle-data.md)、[会话计时](../../references/timing-and-animation.md)和[画布](../../references/drawing-and-layout.md)。**STATIC_TESTED** 仅覆盖模拟对象和绘制调用。目标车的输入函数、模块加载、实际重连和显示像素均待实测。

## 复测

在示例目录用 LuaJIT 运行 [check.lua](check.lua)。只执行本例，绘制由测试替身记录。检查首次输入、保持与翻转、延迟就绪、暂停、驻车关闭、缺失数据、半程互补裁剪和出错恢复。适配器另测双屏隔离、回放期间车速变化、无效宽度、换车、断线重连、无输入与手刹缺失。再把目标车的实际采样逐条传给 update，核对速度绝对值四舍五入、R/N/前进挡、转速与条长。稀疏采样不能还原连续转场时间，单独使用固定步长测试。
