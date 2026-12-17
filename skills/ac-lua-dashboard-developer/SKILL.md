---
name: ac-lua-dashboard-developer
description: Develop, review or fix Assetto Corsa CSP in-car Lua dashboards and Scriptable Displays (车载仪表、转速条、挡位、车速、显示脚本). Use for vehicle display code, timing and data binding. Exclude standalone Lua apps, physics tuning, material-only work and OEM research alone.
---

# AC Lua Dashboard Developer

## 确认范围

1. 区分新建、局部修复与只读审查。保留现有脚本结构、坐标系、资源和用户改动。只修改获授权的目标，示例不得自动安装或覆盖车辆文件。
2. 从配置段、入口及调用关系确认是车辆 Scriptable Display。跨环境或入口不明时查[运行环境](references/runtime-environment.md)。黑屏原因不明时先收集加载证据，不能直接认定 Lua 出错。
3. 记录目标 CSP 构建、显示区域、单位和验收场景。缺资料时先做能独立验证的部分，列出影响实现的未知项。

## 按任务工作

- 增改 API 前按[核查方法](references/api-verification.md)确认目标类型、签名、单位和适用条件。跨版本或目标不明时查[版本对照](references/compatibility.md)。未确认的接口不得当作可用事实。
- 处理绑定或脚本参数时查[配置](references/configuration.md)。先确认脚本执行，再区分绘制、模型和材质问题。
- 处理初始化、页面状态和刷新时查[生命周期](references/display-lifecycle.md)。动画、暂停或跳帧问题另查[计时](references/timing-and-animation.md)。
- 遇到仪表卡顿、贴图迟到、状态丢失或绘制异常时查[性能与专项排障](references/performance-and-diagnostics.md)。分开记录回调节奏、逻辑开销和画面证据。对照正常、故障和恢复三种状态。
- 处理转速、挡位、车速或警告时查[车辆数据](references/vehicle-data.md)。区分缺失与零值，明确换挡和限转策略。
- 处理布局与字体时查[绘制](references/drawing-and-layout.md)。先验证显示区，再排查文字和资源。遇到冲突查[已知限制](references/known-limitations.md)。
- 多布局、驻车覆盖或迁移既有项目时查[多布局与 API](references/multi-layout.md)。沿有效配置追踪加载链，分开记录运行入口、未接入模块和备份。参考[双布局示例](examples/layout-switch/example.md)，先用目标车数据回放，再核对目标车的绑定、量程和按键。按[Valhalla 实测](case-studies/valhalla-dual.md)分别验收双向转场、共享信息、车机回归和可视性。不得继承原车的隐藏名单或验证等级。
- 从零开发可参考[最小仪表说明](examples/minimal-display/example.md)及[脚本](examples/minimal-display/dashboard.lua)。已有工程只借用必要逻辑。
- 需要扫表、告警或多页组合时按[九组件与接线](examples/components/example.md)选取模块。保留已有回调，每屏只推进一次状态。按[综合实测案例](case-studies/valhalla-integrated.md)区分专车入口和通用模板，按键、量程与告警阈值需在目标车核实。测性能时另接[诊断探针](examples/diagnostics/example.md)，分开报告回调频率、提交开销和游戏帧率。

## 验证与交付

复现基线，做最小修改，复查正常、边界和缺失数据。离线检查可参考[模拟测试](examples/minimal-display/check.lua)。有授权的隔离游戏环境时再检查实际加载、画面和刷新。

交付改动范围、选用依据、适用版本、实际检查及结果、未验证项与回退方法。明确区分声明、模拟测试和游戏实测。只读审查给出文件位置、影响和修复建议，不直接写入。
