---
id: AC-LUA-REF-0001
domain: ac-lua-dashboard-developer
checked_at: "2026-12-17"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, CSP-LUA-SDK, CSP-LUA-SDK-BASELINE]
evidence: {runtime: NOT_RUN, scope: "逐项证据与修订见正文"}
---

# 识别车辆显示脚本

核查于 2026-12-17。下表两列为 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 发行包中 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua` 的行号。仅覆盖[登记的两个文件摘要](compatibility.md)，AC 版本未知。除单列状态外，每行名称、类型及签名为 **SOURCE_CONFIRMED**，注释语义为 **DOCUMENTED**，游戏行为均未测试。

下表使用两版发行包中 `extension/internal/lua-sdk/<类型>/lib.lua` 各自的行号。只在列出的文件内比较。

| 类型与判断依据 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| ac_car_scriptable_display，具有关联车辆、模拟状态、当前显示区和 update | 13688–13714、11476–11478 | 14361–14387、12099–12101 |
| ac_apps，同样声明 update 和 display.text。单凭调用这两个符号无法判定为车内显示脚本 | 15205、16701 | 16323、17798 |
| ac_car_cphys，update 注释指物理帧，另有 reset。请勿把该生命周期直接移植到仪表 | 9174–9175 | 10239–10240 |


先看加载该文件的配置与目录，再看回调。若任务是独立窗口、车辆物理或原厂视觉研究，说明边界，不要照搬车载脚本。维护时记录入口、共享模块、已有资源名及当前异常，避免仅凭单个符号改变脚本类型。

| 结论 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| car 类型 ac.StateCar，sim 类型 ac.StateSim，分别指关联车辆和模拟状态 | 13688–13694 | 14361–14367 |
| ac.getCar(index) 采用零基索引，结果可空，状态按图形帧更新。访问可能不存在的车辆时先检查结果 | 6428–6438 | 7292–7302 |

在 [7cf60f5 的车辆入口](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/ac_car_scriptable_display.lua#L1-L33)中，初始化函数通过关联车辆索引取车，用 ac.getSim() 获取模拟状态（SOURCE_CONFIRMED）。[历史入口](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/cbe19370ca6621f164d50db7c11c75bf2e45c107/ac_car_scriptable_display.lua#L27-L38)同样绑定关联车。开发建议优先使用已有 car 引用，硬编码索引 0 可能改变目标。内部初始化函数与索引变量仅用于理解实现。
