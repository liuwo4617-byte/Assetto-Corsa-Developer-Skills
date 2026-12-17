---
id: AC-LUA-REF-0004
domain: ac-lua-dashboard-developer
checked_at: "2026-12-18"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, AC-LUA-VAL-01]
evidence: {runtime: NOT_RUN, scope: "逐项证据与修订见正文"}
---

# 动画时钟、按键、页面状态与异常恢复

复用启停、按键、页面、覆盖层和偏好时，按[组件说明](../examples/components/example.md)选择单个模块。[独立用例](../examples/components/recipes.lua)与[组合控制器](../examples/components/dashboard.lua)均只做过离线验证。

核查于 2026-12-17。下表两列为 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 发行包中 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua` 的行号。仅覆盖[登记的两个文件摘要](compatibility.md)，AC 版本未知。除单列状态外，每行名称、类型及签名为 **SOURCE_CONFIRMED**，注释语义为 **DOCUMENTED**，游戏行为均未测试。

| 结论 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| script.update(dt) 的 dt 为距上次调用的秒数。回调注释称每帧调用，但脚本计时说明明确考虑跨多帧运行，不能据此保证每个图形帧都执行 | 13711–13714、2885–2888 | 14384–14387、3504–3506 |
| ac.getDeltaT() 是 UI 秒差，暂停时仍可推进；ac.getGameDeltaT() 是模拟秒差，暂停时为零 | 2877–2883 | 3496–3502 |
| ac.getScriptDeltaT() 描述脚本自身间隔，跨帧运行时可大于模拟单帧间隔。未证明与回调参数在所有条件下恒等 | 2885–2888 | 3504–3506 |
| sim.dt 以秒计，受暂停和回放速度影响；sim.time 以毫秒计。sim.isPaused、sim.isReplayActive 可用于区分状态 | 4165、4206、4225–4232 | 4915、4963、4987–4994 |

**待测设计**　明确动画应该跟随模拟时间还是界面时间。跨帧时只累加被调用那一帧的 sim.dt 可能丢失经过时间。用暂停、慢放和跳帧三组场景分别记录更新次数、绘制次数与计时值，避免先假定固定帧率。

## 复核顺序

开机扫表查看[启动组件](../examples/components/sequence.lua)和[综合实测](../case-studies/valhalla-integrated.md)，核对跳过条件及动画与实时指针的交接。

先约定暂停时哪些元素应冻结。对同一段动画，分别在连续更新、间隔更新和回放变速下记录回调 dt、模拟时间差及累计进度。时间单位只转换一次。计时突变时按需求重置或限制进度，记录选择，避免用固定帧数推断持续时间。不要把脚本时间、UI 时间与模拟时间相加。

## Phase 1H · 输入、持久化与恢复

2026-12-18。行号继续对应上方两版车辆显示 lib.lua。声明 **SOURCE_CONFIRMED**，注释语义 **DOCUMENTED**。未检出仅表示按完整函数声明检索未命中（**STATIC_TESTED**）。各回调在具体车辆中的触发、顺序和跨版本替代行为仍为 **UNVERIFIED**。

| 任务及接口 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| ac.isKeyDown(keyIndex) 为按住状态。isKeyPressed / isKeyReleased 只看对应帧的变化，跳帧显示可能漏读 | 2956–2973 | 3573–3590 |
| ac.getCarExtraSwitchState(carIndex,switchIndex) 取布尔电平，两个索引从 0 起 | 未检出 | 3479–3483 |
| ac.isExtraSwitchAvailable(index,availableToCarControl) 检查可用性。ac.accessExtraSwitchParams(index) 可空，核对 unavailable、holdMode、stationaryOnly、neutralGearOnly、requiresBrake | 13656–13660、15387–15397 | 14328–14332、16262–16272 |
| ac.ControlButton(id,defaults) 自定义控件应使用唯一 ID。同一会话重复构造通常只接纳首次默认配置。车辆脚本输入要求用户控制且非回放 | 15406–15409、15413–15422 | 15952–15955、15959–15968 |
| 控件 :configured()、:disabled()、:holdMode()；:pressed()、:released()、:down()；:onPressed()、:onReleased() 返回 ac.Disposable。:setAlwaysActive() 可影响暂停及维修区菜单输入 | 15425–15463 | 15971–16009 |
| ac.onControlSettingsChanged(callback) 用于控制设置实时变化 | 3230–3233 | 3832–3835 |
| ac.storage(layout,keyPrefix) 按默认表读写，改变后延迟落盘。storageHasKey 检查键，storageChanged 表示自上次调用以来有存储变化 | 6557–6559、6580–6588、6592–6600 | 7421–7423、7444–7452、7456–7464 |
| ac.onSessionStart(callback) 收到会话索引与重启标志。脚本装入时首场已经开始，不能只靠此回调初始化 | 3200–3204 | 3809–3813 |
| ac.onCarJumped(carIndex,callback) 对应传送或重置。旧版索引标整数，新版可选。跨版显式传关联车索引 | 3421–3425 | 4055–4059 |
| ac.onReplay(callback) 提供 start、stop、jump；ac.onCarSwap(carIndex,callback) 监听实时换车 | 两者未检出 | 4028–4031、4049–4053 |
| ac.onRelease(callback,item) 卸载通知返回禁用函数，重载时预期可调用，崩溃或快速退出时不保证发生 | 4539–4546 | 5310–5317 |
| ui.isImageReady 首次可触发加载。ui.pushClipRect / popClipRect 成对使用；旧版 pop 有 boolean 返回注释，新版没有相同返回注释 | 13182–13187、12055–12064 | 13830–13835、12700–12708 |

**输入歧义**　Extra 的 holdMode 描述只在按住时开启。ControlButton 的同名模式另有约定，注释提示按下和释放均可能触发 pressed、released 及对应订阅，down 在该模式下也有特殊语义。注册 onPressed 时已经按住还可能在下一帧触发。两类输入不能共用未经校验的沿判断。默认配置中的 period 还可能引入重复。不要仅凭注释里提到的方法名调用未定位的接口。

### 输入选择与仲裁（建议，目标车待验）

1. 从真实接线选输入。车辆已有 Extra 时先查占用、索引与约束；新增可配置操作时核对 ControlButton；键盘电平适合明确的隔离测试。记录按下、持续、释放、再次按下四段原始值，同一逻辑动作只从一条路径进入。
2. 连续布尔电平首次仅建立基线。保持式识别 false → true，翻转式识别两个变化方向。通道失效、重新绑定或切车后重新采样。电平采样不能找回两次回调之间已完成的短按。需要捕获短按时先实测事件订阅，记录回调次数、时序与重复，别同时计入轮询结果。
3. 一个按键从按下到释放只属于同一前台操作。短按在释放确认，长按达到阈值只执行一次并消费释放。焦点变化或转入不可交互状态时取消未完成动作。连续调节单独定义首次延时和重复间隔。
4. 分开存储请求、当前值、过渡来源、覆盖层和偏好。资源就绪再提交。过渡途中选择排队、保留最新目标或立即反向之一。记录转场开始、资源就绪、最终提交和保存，检查连按后停在哪一页。偏好只保存已校验的稳定 ID，不保存半程进度、按键历史或告警。
5. 统一选择时间基准。启动可按有效步长推进，布局可按实际间隔或限步推进。长帧会导致不同结果；不要用限步后的动画秒数代替真实持续时间。按暂停和回放分别决定是否采样、是否执行、是否推进、是否保存。

### 恢复检查表（建议，目标车待验）

| 事件 | 处理原则 | 复测观察 |
| --- | --- | --- |
| 冷加载、重载、失效偏好 | 构造默认状态，再校验偏好与资源；未确认写入时保留可读默认页 | 已按住的键不误触发；缺图不会永久阻断基础读数 |
| 回放开始、跳转、退出 | 取消陈旧输入，重建差分和动画起点，隔离持久化。无事件声明时按[车辆字段](vehicle-data.md)检查回放状态和时间跳变 | 暂停期间无重复动作，退出时不覆盖正常偏好。布尔状态本身不能识别所有回放内跳转 |
| 断连、重启、同索引重置 | 核对车索引、连接状态、resetCounter、会话变化与重置通知。复位临时覆盖、输入历史和采样缓存，保留允许恢复的偏好 | 同索引复位不能只依赖索引变化。接收回调和轮询同时命中时避免双重初始化 |
| 绘制异常、资源失败 | 每层负责恢复自己的裁剪或字体栈。回退路径减少对同一故障资源和字段的依赖。按错误来源独立限频 | 故障后下一次绘制可恢复，无重复中心内容，正常提示不被旧裁剪遮住 |
| 控制设置变化或脚本卸载 | 重查绑定、清除持有状态，管理订阅生命周期。重要偏好在稳定提交时更新，不能等到卸载才写 | 重复重载后一次按下仍只引发一次预期动作 |

**证据对照**　[双布局示例](../examples/layout-switch/example.md)中 adapter 在暂停和回放冻结输入动作与转场，panel 仍跟踪电平和遥测，布局每步至多 0.1 秒。（SOURCE_CONFIRMED）。[Valhalla 记录](../case-studies/valhalla-dual.md)仅对 AC 1.16.4 x64、CSP 0.3.2-preview2 / 4305 下的专车入口、键盘切换和记录的绘制行为有效，不能证明本页其他回调、长按或存储已在游戏中验证。
