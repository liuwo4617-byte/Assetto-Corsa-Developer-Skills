---
id: AC-LUA-REF-0005
domain: ac-lua-dashboard-developer
checked_at: "2026-12-17"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, CSP-LUA-SDK, COMMUNITY-ADU-CONFIG]
evidence: {runtime: NOT_RUN, scope: "逐项证据与修订见正文"}
---

# 显示绑定与自定义配置

核查于 2026-12-17。下表两列为 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 发行包中 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua` 的行号。仅覆盖[登记的两个文件摘要](compatibility.md)，AC 版本未知。除单列状态外，每行名称、类型及签名为 **SOURCE_CONFIRMED**，注释语义为 **DOCUMENTED**，游戏行为均未测试。

| 结论 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| ac.configValues(layout) 从定义当前显示的配置段取值；布局里的默认值指示类型。注释建议自定义键用 lowerCamelCase 避免冲突 | 13696–13709 | 14369–14382 |
| ac.getCarConfig(carIndex, section, key, defaultValue) 的默认值也决定读取类型 | 6672–6679 | 7536–7543 |

[源码 7cf60f5 第 35–50 行](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/ac_car_scriptable_display.lua#L35-L50)（SOURCE_CONFIRMED）将 layout 的键与默认值传给关联车当前段的配置读取函数。自定义参数读取与宿主绑定屏幕是两个检查步骤。

[社区 ADU.ini 第 15–25 行](https://github.com/Blumlaut/ac-adu-dash/blob/a67596af4abaa828dd99035255809da234b066c1/ADU.ini#L15-L25)（COMMUNITY-ADU-CONFIG，a67596a，SOURCE_CONFIRMED，仅此样本，AC/CSP 未知）在两个 SCRIPTABLE_DISPLAY 段中分别用 MESHES、SCRIPT 关联不同目标及脚本，并设置 KEEP_BACKGROUND。此例没有证明必填键、默认值、查找路径或加载优先级，这些仍为 UNVERIFIED。

## 按现有配置定位

1. 从获准的配置中追踪包含关系、目标段、实际脚本文件和网格名。若多块屏幕共享文件，记录各自传入的键和默认值。
2. 对照脚本预期类型，分别验证缺键、显式零、关闭状态。不要根据社区示例覆盖现有材质、背景或资源路径。
3. 隔离测试先确认脚本入口有记录，再画单色块，最后加入动态字段。若单色块不可见，保留绑定和绘制证据，单独排查材质或几何问题。
