---
id: AC-LUA-REF-0006
domain: ac-lua-dashboard-developer
checked_at: "2026-12-18"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, CSP-LUA-SDK, AC-LUA-VAL-01]
evidence: {runtime: NOT_RUN, scope: "逐项证据与修订见正文"}
---

# 仪表数据选择与版本差异

常用信号、油耗窗口和优先级告警可按[九组件用法](../examples/components/example.md)单独加载 [telemetry.lua](../examples/components/telemetry.lua) 或 [alerts.lua](../examples/components/alerts.lua)。示例标定只供离线演示。

核查于 2026-12-17。下表两列为 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 发行包中 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua` 的行号。仅覆盖[登记的两个文件摘要](compatibility.md)，AC 版本未知。除单列状态外，每行名称、类型及签名为 **SOURCE_CONFIRMED**，注释语义为 **DOCUMENTED**，游戏行为均未测试。

## 关联车辆的数据

下表字段均属于 `ac.StateCar`（0.2.11 第 3837 行、0.3.1 第 4574 行）。绑定方式见[运行环境](runtime-environment.md)。表中“仅物理”沿用 SDK 的 physics-only 标记，指数据可用性，不表示必须改写为物理脚本。

| 字段与含义 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| speedKmh、speedMs 均为 number，分别用 km/h 与 m/s 表示速度 | 3914–3915 | 4656–4657 |
| rpm 是发动机转速；rpmLimiter 描述存在限转器时的阈值。rpmMinimum 在无物理数据时可为 −1。三者为 number | 3911–3913 | 4653–4655 |
| isEngineLimiterOn 是独立 boolean 字段。原厂换挡灯阈值不能从字段名确定 | 3962 | 4708 |
| gear、engagedGear 均为 integer，0 为空挡，−1 为倒挡。顺序换挡时前者不经过 0，后者经过 0 | 3908–3909 | 4650–4651 |
| gearCount 为前进挡数量，排除空挡与倒挡，仅物理 | 3853 | 4592 |
| fuel、maxFuel 为当前与最大燃油量，单位 L | 3910、3844 | 4652、4581 |
| fuelPerLap 为 AC 估算值，尚不可用时为 0，仅物理 | 4070 | 4819 |
| gas、brake、clutch、handbrake 范围 0–1，clutch 为 1 表示踏板完全踩下；steer 单位为度 | 3903–3907 | 4645–4649 |
| waterTemperature 是 AC 近似水温，单位 °C；turboBoost 标注为非负数，此处未给出压力单位 | 3916–3918 | 4658–4660 |
| oilPressure、oilTemperature 为 number，这两行未注明单位 | 4020–4021 | 4767–4768 |
| hazardLights、turningLeftLights、turningRightLights 和 turningLightsActivePhase 各有 boolean 声明。未确认实际闪烁组合 | 3979–3981、4007 | 4725–4727、4754 |
| lowBeams 表示近光开关状态，highBeams 包括远光闪烁时的激活状态 | 3984–3985 | 4730–4731 |
| isInPitlane 指处于维修区，isInPit 指停在自己的维修位 | 3959–3960 | 4704–4705 |
| physicsAvailable 为 boolean，注释提示回放与联网远端车辆可能缺少物理数据 | 4044 | 4793 |
| tractionControlModes、absModes 是模式数量，0 表示未配备；tractionControlMode、absMode 为当前模式，0 表示关闭。均仅物理 | 3881–3882、4066–4067 | 4623–4624、4815–4816 |
| absInAction、tractionControlInAction 是独立的介入状态，均为 boolean，仅物理 | 4046–4047 | 4795–4796 |

## 使用前检查

- 先确定需求是稳定的挡位指示还是实际啮合过程。顺序升挡单独记录两字段，观察显示采样是否捕捉到瞬时空挡。
- 估算剩余圈数前核对 physicsAvailable 和 fuelPerLap 是否大于零。缺少数据时显示不可用，不把缺失当作零圈或系统关闭。
- 转速条归一化前检查阈值为有效正数。无阈值时的工作范围、红区和换挡灯依据需单独核对。
- 未确认增压、机油字段的单位或车辆有效性时，避免添加单位标签或告警阈值。以上为设计建议，未实车验证。

## Phase 1G · 按显示需求选择信号

2026-12-18。先按下表选数据，再按类名与字段名检索[逐字段索引](telemetry.csv)，无需整表载入上下文。使用示例见[遥测组件](../examples/components/telemetry.lua)。

**证据约定**　以下所有字段以 CSV 中同名行给出的两版 lib.lua 行号为直接出处。类名补 ac. 前缀。字段名、类型和函数声明 **SOURCE_CONFIRMED**，注释中的语义、单位与可用性 **DOCUMENTED**。P 仅表示该行有显式 physics-only 约束，空标记不保证信号可用。整组三列为空表示该版对应 ClassBase 块未列出此字段（**STATIC_TESTED**），不能断言运行时一定不存在。单位待核、迁移建议及跨车行为均为 **UNVERIFIED**。两版指 [0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [0.3.1](https://acstuff.club/patch/?get=0.3.1) 的指定存档，未列出的构建重新核对。

### 读取入口与刷新

| 对象与读取方式 | 0.2.11 / 0.3.1 行号 | 限制 |
| --- | --- | --- |
| 关联 car 与 sim | 13688–13694 / 14361–14367 | StateCar、StateSim。优先使用显示关联车。[上游入口 7cf60f5](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/ac_car_scriptable_display.lua#L19-L30) 亦据关联索引初始化，未将该提交映射到发行包 |
| ac.getCar(index) | 6428–6438 / 7292–7302 | 从 0 起、可空、图形帧更新。旧 ac.getCarState 从 1 起，见 3673–3676 / 4409–4412 |
| ac.getSim() | 3678–3681 / 4414–4417 | 返回图形帧更新的状态引用 |
| ac.getSession(index) | 3683–3687 / 4419–4423 | 用 sim.currentSessionIndex，零基、可空，在线时可能缺数据。StateSession.leaderboard 指向 StateLeaderboardEntry 集合 |
| ac.getCarPhysics(car.index) | 3710–3719 / 4446–4455 | 附加物理数据，图形频率，可能落后若干物理帧。回放和远端车不可依赖。先验非空及 StateCarPhysics.isAvailable，再按需查 wheels、wings 和 scriptControllerInputs |
| script.update(dt) | 13711–13714 / 14384–14387 | dt 为距上次调用的秒数。显示可跳帧，见[生命周期](display-lifecycle.md)和[计时](timing-and-animation.md) |

**采样建议**　检查 car、isActive、isConnected。按回调复制本次所需的标量或向量分量，历史不要只保存同一状态引用。分别记录 car.index、resetCounter、sim.currentSessionIndex、sim.frame 和回调 dt。重置、回放跳转、时间倒退或对象变更时重新建立差分基线。justJumped 只有一帧，低频回调可能漏读。暂停冻结统计时仍需识别断连。先确认目标构建有该字段，再读数值。不能假定访问宿主未声明成员一定返回 nil。

| 时钟 | SDK 语义与使用边界 |
| --- | --- |
| car.timestamp、sim.time、sim.gameTime | 车辆最后一次物理状态记录与程序计时均用 ms，gameTime 为秒。估算数据年龄时先核同一时间基准和非负差值，不能当作日期 |
| sim.dt、isPaused、isReplayActive、replayFrameMs、replayPlaybackRate | 模拟步长为秒，暂停为零，受回放速度影响。单帧回放时长为 ms，倍速 1 代表原速。统计窗口不要机械套用动画限步 |
| sim.timestamp、systemTime、timeHours、timeMinutes、timeSeconds | 游戏日期时间戳按当前时区计秒，systemTime 为系统秒。仪表时钟优先用游戏时分秒，区分系统日历 |
| sim.frame、fps、timeToSessionStart、sessionTimeLeft | 渲染帧序号、当前帧率、开赛等待和剩余时间。后两项为 ms，等待值 −1 表示不可用。帧率不能替代显示回调计数 |

### 车辆信号与异常处理

除 sim、w 和 p 外，以下均为 car 的成员。w 表示 car.wheels[i]，p 表示通过可用性核查的 StateCarPhysics。所有缺数项目建议输出占位或隐藏相应图层。保留有效的 0 与 false。拒绝 NaN、无穷及不符合字段类型的输入。不要把未知状态转换成“已关闭”或“无故障”。

| 仪表需求 | 字段及单位依据 | 选用与降级建议 |
| --- | --- | --- |
| 速度、里程 | speedKmh、poweredWheelsSpeed 为 km/h，speedMs、velocity 为 m/s。distanceDrivenSessionKm、distanceDrivenTotalKm 名称指向 km。drivenInRace 明写 m | 驱动轮表速与车辆速度分开。倒挡符号与速度幅值分开。会话、总里程和赛程不可混算。prefersImperialUnits 是车辆提示，另核用户设置 |
| 挡位与转速 | gear、engagedGear、gearCount、rpm、rpmMinimum、rpmLimiter、isEngineLimiterOn、isGearGrinding | 稳定挡显优先 gear，啮合观察另用 engagedGear。阈值无效仍保留有效 RPM，别用表盘最大值冒充限转器 |
| 燃油与续航 | fuel、maxFuel 为 L。fuelPerLap 为 AC 估算，0 表示尚不可用。sim.trackLengthM 为 AI 样条长度 m | 比例检查容量正值。每圈按 L 的假设及续航公式见[遥测组件](../examples/components/telemetry.lua)。fuelMap 是预设编号，不代表油耗。0.3.1 的 isRefueling、isChangingTyres、isRepairing 声明为 string，未核取值前不作布尔判定 |
| 温度与增压 | waterTemperature 为近似 °C。oilTemperature、oilPressure、exhaustTemperature、batteryVoltage 未注明单位。turboBoost 非负，turboCount、turboBoosts、turboWastegates 查各自 P 标记 | 仅物理的多涡轮数组从 0 开始，最多 8 项，未使用项为零。不能由零推断涡轮数量。压力单位和表压基准另测 |
| 操作与 G 值 | gas、brake、clutch、handbrake 为 0–1，steer 为度。acceleration 为 G，X 横向、Z 纵向 | 核对满踩离合为 1。用直线制动和左右转确认符号及屏幕轴；brakeLightsActive 与制动踏板独立 |
| 轮胎与制动 | w.tyreCoreTemperature、tyreInsideTemperature、tyreMiddleTemperature、tyreOutsideTemperature、tyreOptimumTemperature、brakeTemperature 为 °C。后者不可用时可为 0 | 索引 0–3，按轮检查。轮序在目标车复核。discTemperature 单位待核。p.wheels[i].tyreCarcassTemperature 要求自定义物理轮胎 |
| 胎压与磨损 | w.tyreStaticPressure 静压、tyrePressure 动压，单位待核。tyreWear、tyreDirty 为 0–1，tyreVirtualKM 为受磨损倍率影响的虚拟公里数 | 结合 isBlown，缺失不能画成爆胎。胎压先与已知冷态设定同轮同刻对照。不要直接把磨损值当剩余寿命 |
| 轮载与姿态 | w.load 为 N，slipAngle、camber 为度，tyreRadius、tyreWidth、rimRadius 为 m | 远端与回放轮载不可靠。loadK 只作粗估候选，不沿用 N 标签。slipRatio 与 angularSpeed 的单位另核 |
| ABS、TC 与制动分配 | absModes、tractionControlModes 为数量，absMode、tractionControlMode 为当前模式，absInAction、tractionControlInAction 为介入布尔量。brakeBias 未注明比例 | 先查 physicsAvailable，再分无装备、关闭、待命、介入。不要将介入闪灯当成档位或故障；TC2 的尺度另核 |
| 灯光与车身 | headlightsAreHeadlights、hasLowBeams、headlightsActive、lowBeams、highBeams、hazardLights、turningLeftLights、turningRightLights、turningLightsActivePhase、isDriverDoorOpen、isDriverSeatbeltOn | 区分能力、开关与亮相。低灯开关可独立于大灯，远光含闪灯。daytimeRunningLights 只在本次较新定义中找到。驾驶员门不能代表全部车门 |
| 动力损伤 | engineLifeLeft 新机 1000、损坏 0。gearboxDamage 为 0–1，damage 有五槽，按碰撞速度 km/h 表示，第五槽通常不用。0.3.1 的 suspensionDamage 四项 0–1 | 不统一当百分比，不凭单个零值判断无效物理车损。伤害区域索引另核 |
| 混动与电气 | kersPresent、kersHasButtonOverride、kersButtonPressed、kersCharging、kersCharge、kersInput、kersCurrentKJ、kersMaxKJ、kersLoad、mguhChargingBatteries | 区分装备、按键、充电与储量。KJ 为名称提示，未核容量、尺度与车型定义前不推导电池 SOC、功率或电动续航 |
| 能量回收与空气动力 | mgukDelivery 从 0 起，mgukDeliveryCount、mgukRecovery，回收 0–10 对应到 100%。drsPresent、drsAvailable、drsActive 标记 P | 不把回收设定当实时回收功率。DRS 分装备、允许、激活，缺物理时状态未知 |
| 维修区和限速 | isInPitlane、isInPit、manualPitsSpeedLimiterEnabled、userSpeedLimiterEnabled、speedLimiterInAction、speedLimiter、sim.speedLimitKmh | 进入维修区、停在自己维修位和限速介入分开。speedLimiter 为 km/h，0 表示当前无激活限制。会话规则与车上限速状态分开 |
| 圈速和分段 | lapTimeMs、previousLapTimeMs、bestLapTimeMs 为 ms，sim.bestLapTimeMs 是全局。currentSplits、lastSplits、bestSplits、bestLapSplits 零基 ms。performanceMeter 为秒 | 分开当前圈有效性 isLapValid 与上一圈 isLastLapValid。各段最佳不等于最佳圈各段。0.3.1 的 extrapolatedLapTimeMs 可能越过实际过线时间 |
| 排名与进度 | racePosition 第一名为 1，currentSector 零基，lapCount 含无效圈，splinePosition 起点 0 终点 1，compass 北 0/360、东 90 | 赛道位置不能代替已行里程。确认开放赛道后再决定截断或环绕。在线会话资料可能不全 |
| 环境与能见度 | sim.ambientTemperature、roadTemperature 单位待核。lightSuggestion 是灯光建议。windSpeedKmh 为 km/h。rainIntensity、rainWetness、rainWater 分列。wiperSelectedMode 与 wiperMode 有别 | 灯光建议不等于实际开灯。雨量尺度未核不显示百分比。关闭后雨刷走完剩余行程时模式可能保留 |
| 扩展物理 | p.scriptControllerInputs 为 256 个零基槽。p.wheels[i].driveTorque 在较新定义中扩展物理禁用时为 −1 | 核对写端、槽号、单位和更新条件后再显示。drivetrainPower、drivetrainTorque 在本表所据声明中没有单位，不能用来直接标注马力或曲轴扭矩 |

**运行证据范围**　[Valhalla 双布局](../case-studies/valhalla-dual.md)仅支持其受测速度、挡位、RPM 和归一化条长等结论。此处没有新增游戏验证。
