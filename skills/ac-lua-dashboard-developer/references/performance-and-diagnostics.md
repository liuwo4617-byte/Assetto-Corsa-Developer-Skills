---
id: AC-LUA-REF-0011
domain: ac-lua-dashboard-developer
checked_at: "2026-12-18"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, AC-LUA-VAL-01, AC-LUA-VAL-02]
evidence:
  runtime: PASS
  reports: [case-studies/valhalla-integrated.md]
  build: "0.3.2-preview2 / 4305"
  scope: "仅 Valhalla 组合显示、仪表自检及计时窗口，未验证全部接口和物理故障"
---

# 仪表性能与专项排障

[Valhalla 综合仪表记录](../case-studies/valhalla-integrated.md) · AC-LUA-VAL-02，清单 SHA-256 `8952eeda07011d65901ad78b7f420f67db07c20260b70f0b393d2e9cef01ca85`。**RUNTIME_VERIFIED** 仅限该报告中的专车入口和受测分支。下方 SDK 表和八项离线故障保持原证据范围。

先记录车与脚本修订、CSP 构建、显示段、屏幕尺寸、页面、车速、暂停和回放状态。先复现正常画面，再只改变一个条件，最后撤销该条件复查。保留首条异常、时间、操作、预期和实际结果。新车接入前先与[最小显示](../examples/minimal-display/example.md)和[组合示例](../examples/components/example.md)的同类行为比较。未授权时只使用隔离样本。

## 先确定要测什么

- **回调间隔**。用[节奏探针](../examples/diagnostics/example.md)分别记录冷启动、各稳定布局、切换和恢复。记录有效间隔数、总毫秒、最长间隔与渲染帧跨度。排除暂停与回放，断连、换车、重置及切换时切断原窗口。保留排除原因和长间隔。脚本 dt、回调频率、屏幕内容变化和游戏 FPS 分开记录。
- **脚本区段耗时**。在同一场景分测数据更新、动画和画面提交。先保留无计时基线，再加固定键，最后移除复测。多次调用的单次均值无法直接代表整帧累计。用本节下表核实接口，记录实际显示单位。缺失采样不记零。画面提交计时不能据此归因为 GPU 像素开销。
- **画面问题**。固定照明、机位、分辨率、车速和布局，对照静态数字及连续变化数字的录帧。同步记录回调、输入、提交值和显示层。如果提交稳定仍有残影，转查材质、重叠图层、抗锯齿或摄像条件，原因均先记 UNVERIFIED。禁止据此直接调整物理或隐藏其他屏幕。
- **比较规则**。固定同一代码、数据和采样设置，基线与候选交替采样，先预热，冷启动另存。保留原始样本、重复次数、统计口径、异常和回退结果。只有结果一致且同条件改善可重复时才考虑保留优化。不要用单机微秒值设通用合格线。

## 车辆显示 SDK

[版本和哈希](compatibility.md)中 CSP-RELEASE-0-2-11 与 CSP-RELEASE-0-3-1，文件 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua`。表中行为来自注释 **DOCUMENTED**，名称和类型 **SOURCE_CONFIRMED**。末列为本项目核验建议或限制，游戏效果 **UNVERIFIED**。行号从 1 开始。

| 接口和约定 | 0.2.11 | 0.3.1 | 排查时注意 |
| --- | --- | --- | --- |
| script.update(dt) 的 dt 是上次调用以来的秒数，ac.getScriptDeltaT() 考虑跨帧 | 13711–13714、2885–2888 | 14384–14387、3504–3506 | 不从回调次数直接估算游戏 FPS |
| sim.time 为 AC 启动以来毫秒，sim.frame 为渲染帧索引，后者标注从 integer 变为 number | 4206–4209 | 4963–4966 | 不混用秒和毫秒。帧差大于 1 只说明两次采样跨帧 |
| ac.perfBegin(value) / ac.perfEnd(value) 匹配同名字符串，Lua App Debug 显示按调用移动平均 | 2736–2746 | 3353–3363 | 在所有正常和异常路径闭合，不能从移动平均恢复尖峰 |
| ac.perfFrameBegin(value) / ac.perfFrameEnd(value) 用整数键，帧内累加后移动平均 | 2748–2760 | 3365–3377 | 适于同帧重复运行的区段，勿与字符串键互换 |
| ac.getPerformanceCPUAndGPUTime() 声明两个 number | 3303–3304 | 3905–3906 | 单位、统计范围和归属未由此声明确认，禁止作为仪表专属毫秒值 |
| ac.skipFrame()、ac.boostFrameRate()、ac.isSkippingFrame() | 11484–11495 | 12107–12118 | 跳过要在绘制前决定，先画可能累积。boost 请求下帧更新。无纹理 SCRIPT 段的跳帧标志有特殊约定，见[生命周期](display-lifecycle.md) |
| ui.isImageReady(imageSource) 返回布尔，首次查询可启动加载。ui.imageState(imageSource) 标注 ready、loading、missing | 13182–13187、13488–13491 | 13830–13835、14164–14167 | 只把后者用于已核实的路径。特殊纹理或未来状态需保留未知分支 |
| ui.onImageReady(imageSource, callback) 对已就绪图片可同步回调 | 14270–14276 | 15084–15090 | 先建状态再注册，避免每帧重复注册。晚到回调应复核当前页面和资源代次 |
| ui.setAsynchronousImagesLoading(value) 与 ui.setForcedImagesCaching(value) | 13189–13199 | 13837–13847 | 注释首句与正文有歧义。正文和就绪检查说明本地默认同步、true 可启用异步。目标车效果待测。后者针对远程图片 HTTP 缓存 |
| ui.unloadImage(imageSource) 尝试卸载并返回布尔，支持类型有限 | 13462–13465 | 14138–14141 | 加载注释警告常驻，不能保证自动释放或每类都能卸载。优先限制唯一资源数，避免反复卸载再加载 |
| ac.onRelease(callback, item) 清理回调可能不执行，item 是弱引用，返回取消函数 | 4539–4546 | 5310–5317 | 关键信息在有效提交点处理，勿依赖退出时唯一一次保存 |

## 资源与热点的取舍

以下为工程排查建议。按[诊断示例](../examples/diagnostics/example.md)记录实际测量，不预设性能收益。

| 关注点 | 迁移检查 |
| --- | --- |
| 计时 | 按窗口限量汇总，启动和过渡另测。不要逐帧刷日志 |
| 缓存 | 按信号成本分频。速度、告警和按键单独采样，勿套用媒体频率。检查缓存依赖、换会话失效和缓冲上限 |
| 资源 | 登记路径、所有者、必需性、首次请求、就绪时间、降级与重试。优先保证车速和挡位。延迟资源先保留已就绪页。未见直接引用不足以支持删除 |
| 转场 | 每次只采样一次状态。互补裁剪内只画变化部分。保留提示的层级，检查异常清栈，退出转场后调用应恢复 |
| 错误处理 | 分开记录加载、资源、绘制首错与恢复。回退读数也要验证数据。保护调用不能替代栈清理 |

**STATIC_TESTED** · AC-LUA-EX-0003、LuaJIT 2.1、800×320 模拟 UI。查看[绘制](../examples/components/paint.lua)、[刻度构造](../examples/components/scale.lua)与[组合更新](../examples/components/dashboard.lua)。128 km/h、5200 rpm 的 Road 有 41 条刻度和 1 条分隔线，转场中点为 82 条刻度和 1 条分隔线。图集检查仍为 1 次，速度仍画 3 格。缓存与重建的 41 点抽样和一致。缓存仅复用几何，每帧依然提交线条。量程、方向或几何变化时重建对应表盘。模拟计数无法推出 GPU draw call、显存、帧率或实际节省值。

## 从症状到恢复条件

下表前八项为 AC-LUA-EX-0003 合成故障 **STATIC_TESTED**。仅确认注入条件下的处理。实际车辆同症状的原因 **UNVERIFIED**。复查正常、故障、恢复三段，无法恢复时回退本次改动并保留首错。

| 症状 | 隔离变量与定位依据 | 预期降级与恢复 |
| --- | --- | --- |
| 车速贴图不见 | 固定数值，改变 [paint](../examples/components/paint.lua) 的图片就绪结果。核查路径、UV 与文字回退 | 图集调用 3→0→3，期间出现文字 128。就绪为假不能区分缺图和等待 |
| 擦除转场后缺半屏 | 仅让第二裁剪区画针抛错，检查 push/pop 和错误传播 | 退出深度恢复为 0，错误仍向上传递。下次调用重绘两片，宿主是否继续调用待测 |
| 指针消失 | [遥测](../examples/components/telemetry.lua)注入 NaN rpm，车速保持 | 指针 1→0→1，期间 RPM 显示占位符，速度保留 |
| 断连后旧数字留屏 | 保持有效画布，断开 isConnected，再恢复 | 更新返回 nil 时画背景并停止图集访问，重连重新建立状态。无有效画布另查尺寸与绑定 |
| 暂停后误切页 | 按住时暂停，暂停中松开，恢复后再完整短按。查[输入焦点](../examples/components/button.lua) | 旧按压取消，恢复后完整短按仅切一页 |
| 已请求但页面不切换 | 固定按键序列，只改变 [ready](../examples/components/pages.lua) 结果，比较 requested 和 page | 保留 drive，资源就绪后提交 fuel。示例没有超时自动放行，永久等待需显式取消或降级 |
| 偏好丢失 | 令[存储回调](../examples/components/preferences.lua)抛错，再显式重试 | failed 不污染已提交缓存，重试得到 accepted。组合入口未自动重试，磁盘持久性待测 |
| 油耗短时为空 | 固定里程油差，采样间隔由 1 s 改为 3 s 再恢复，门限 2 s | 丢弃跨间断数据，重新形成窗口后恢复。不要用 0 填空或放宽所有车型门限 |

黑屏时先按[配置核对](configuration.md)查显示段、绑定、入口是否加载与首次错误，再看回调、有效画布、资源和图层。开机缺失核对[组合示例](../examples/components/example.md)的速度、回放与跳过条件。文字漂移见[已知限制](known-limitations.md)。[Valhalla 记录](../case-studies/valhalla-dual.md)仅在 AC 1.16.4 x64、CSP 0.3.2-preview2 / 4305 的 AC-LUA-EX-0002 上 **RUNTIME_VERIFIED** 观察到反光、遮挡和残影，未确认根因，更不能推断本组件或其他版本有同样表现。
