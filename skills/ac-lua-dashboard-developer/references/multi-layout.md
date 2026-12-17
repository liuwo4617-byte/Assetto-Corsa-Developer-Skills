---
id: AC-LUA-REF-0010
domain: ac-lua-dashboard-developer
checked_at: "2026-12-17"
applicability: {assetto_corsa: "1.16.4 x64（仅迁移实测）", csp_builds: ["0.3.1"], script_type: ac_car_scriptable_display}
sources: [AC-LUA-VAL-01, CSP-RELEASE-0-3-1]
evidence:
  runtime: PASS
  reports: [case-studies/valhalla-dual.md]
  build: "0.3.2-preview2 / 4305"
  scope: "仅 AC 1.16.4 x64 上 AC-LUA-EX-0002 的受测功能，非整张 SDK 表"
---

# 多布局仪表如何分离输入、状态与绘制

按目标选择[九组件组合示例](../examples/components/example.md)或下方已实测的双布局方案。前者可分别抽取页面、输入、偏好和告警模块，通用入口尚待游戏验证。

下表行号对应 [CSP 0.3.1 发行包](https://acstuff.club/patch/?get=0.3.1) 中的 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua`，摘要见[版本对照](compatibility.md)。函数声明 **SOURCE_CONFIRMED**，SDK 注释语义 **DOCUMENTED**，下表没有逐项运行验收。另见文末的实测子集。

| 任务 | 显示 SDK 声明行与使用约束 |
| --- | --- |
| 绑定与更新 | 12095–12105、14384–14387，ac.currentDisplaySize() 与整张纹理分开。script.update(dt) 的 dt 单位为秒 |
| 输入 | 3479–3483、16262–16272，ac.getCarExtraSwitchState(carIndex, switchIndex) 读布尔值，两个索引从零起。ac.accessExtraSwitchParams(index) 可返回 nil，holdMode 表示按住生效 |
| 偏好 | 7452，ac.storage(layout, keyPrefix) |
| 数据 | 4522、4635、4650–4658、4696–4697、4764、4793、4819，胎芯温度、G 值、挡位、转速、速度、连接与物理状态、里程和单圈消耗见[车辆数据](vehicle-data.md) |
| 时钟 | 4963、4966、4994、5013、5023–5027，sim.time 为毫秒，sim.frame 为渲染帧序号，sim.timestamp 为游戏日期时间秒数 |
| 图片和文本 | 12599、13831–13835，ui.drawImage 的颜色后接 UV 起止，ui.isImageReady(imageSource) 查询就绪。12810、12830–12836，ui.dwriteDrawText 与 ui.dwriteDrawTextClipped 的字号和位置分开 |
| 裁剪 | 12703–12708、12732、12748，ui.pushClipRect(p1,p2,intersectWithExisting) 与 ui.popClipRect() 配对，矩形和线段接受两端位置 |
| 多媒体 | 7224–7228，ac.currentlyPlaying() 返回 ac.MusicData |
| 导航 | 3107、3119–3122、3217、3422、3527–3531，ac.hasTrackSpline()、ac.trackProgressToWorldCoordinate(v,linear)、ac.getTrackName()、ac.getCompassAngle(dir)、ac.getTrackUpcomingTurn(carIndex)。最后一项失败可返回两分量均为 −1 |
| 模型 | 10420、9650、9664–9669、9924、9819，ac.findNodes 与 SceneReference 的 size、findNodes、findMeshes、getTransformationRaw、setVisible |
| 扩展数据 | 4455、4911，ac.getCarPhysics(index) 可空，scriptControllerInputs 有 256 项，从 0 起 |

## 新车开发顺序（工程建议）

输入源、控制重绑、回放事件、存储时机与异常恢复见[双版接口核对](timing-and-animation.md)。输入与页面提交见[组合示例](../examples/components/example.md)。

1. 沿有效 include 和 SCRIPT 追到真实入口。列出同材质网格、原生数字、模拟指针、发光和第二屏。把配置存在、模型命中、运行可见分成三项证据。
2. 每屏只构造一次状态。输入电平变成沿，目标布局与已提交布局分开，中心页用稳定 ID。覆盖层临时接管输入，退出后恢复之前页面。因断连重建输入基线，回放禁写偏好。
3. 每回调先创建一次显示快照。量程按表盘标定，红区和换挡提示另取有依据的阈值。平滑只影响视觉，故障判定看原始量。历史窗用实际有效时间，动画单独限步。缺失不能等同于 0。
4. 资源就绪后提交目标。把前后布局裁成互补区域，共享文字只画一次。灯、警告、夜间遮罩按优先级排层。缓存无关瞬时遥测的 UV 和刻度几何。加载、每帧、失败降级三段分别验证。
5. [可运行例子](../examples/layout-switch/example.md)覆盖断言与绘制调用。目标车另测冷加载、快速连按、跳帧、倒挡、中控、重启和实际可视边界。保留回退点，先定位重复图层再讨论替换。

## 双布局游戏实测

**RUNTIME_VERIFIED**　[AC-LUA-VAL-01 验收与复测方法](../case-studies/valhalla-dual.md) · 证据清单 SHA-256 `c794adf8fdf8f34f73f9db9d634fb4ba64799a503253e692c64d8f07ce874ffd`。上方 csp_builds 列出静态 SDK，实测构建为 0.3.2-preview2 / 4305。

- 车辆入口把键盘电平交给 panel.lua 做边沿检测，view.lua 在 Road 和 Track 之间用互补裁剪，中心文字保留一份。布局和信息页可以分别切换。
- 速度、挡位、转速和归一化条长通过采样对照。车机主页及倒车画面可与仪表共存。未验证原车 Extra、偏好保存、导航、媒体或模型隐藏。
- 评估动画要检查从提交到首次达到阈值的累计 dt 和最后一次步长。截图采集时间包含额外延迟，不直接作为动画计时。
