---
id: AC-LUA-REF-0008
domain: ac-lua-dashboard-developer
checked_at: "2026-12-18"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, CSP-LUA-SDK, CSP-LUA-SDK-BASELINE, COMMUNITY-ADU-CONFIG]
evidence: {runtime: NOT_RUN, scope: "本表只核对两份发行包。预览版的单车运行证据见文末独立报告"}
---

# 版本与来源对照

2026-12-17 · ac_car_scriptable_display · AC 版本未知。先核对摘要，再沿用具体行号。不同构建需重查。

在[官网](https://acstuff.club/patch/)公开提供的两个发行包中，核对了下列车辆显示专用定义文件。行号从 1 开始，均按压缩包内原文件计算。每个专题表头的版本、路径、状态适用于该表所有行。其他来源在引用处另列。

`extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua`

- [CSP-RELEASE-0-2-11](https://acstuff.club/patch/?get=0.2.11) · CSP 0.2.11 · 15609 行 · SOURCE_CONFIRMED
  - 发行包 SHA-256 `0729ccaebb403a7a6d1c40516990da8116cb5f56eea4c1fe0bdd29863a5a6ffb`
  - 车辆显示定义 SHA-256 `f0e5d6133982f8da15bbb5206778af1019ae99e8c133849261add9b54279f1f1`
- [CSP-RELEASE-0-3-1](https://acstuff.club/patch/?get=0.3.1) · CSP 0.3.1 · 16406 行 · SOURCE_CONFIRMED
  - 发行包 SHA-256 `f7b157edeacaaa4ff89af3b416af0acf5216fcee40631425ce5c7cf263e3f5a1`
  - 车辆显示定义 SHA-256 `3fcd679859aeeacb4857549e99952a6803f7c6082588da47bdca097e34a37a54`

发行包内的 `extension/internal/lua-sdk/ac_car_scriptable_display/README.md` 第 3 行提醒生成文档可能不完整（两版，DOCUMENTED）。因此“未找到声明”仅描述本次核对结果，不能用来证明运行时一定不存在该能力。

| 登记来源 | 固定版本 | 证据用途与状态 |
| --- | --- | --- |
| CSP-LUA-SDK | [7cf60f5a406820ee4e39f3a62ed121fa36274001](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/README.md#L18-L44) | DOCUMENTED，SDK 分发、载入与回调约定。具体实现另按文件标 SOURCE_CONFIRMED |
| CSP-LUA-SDK-BASELINE | [cbe19370ca6621f164d50db7c11c75bf2e45c107](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/cbe19370ca6621f164d50db7c11c75bf2e45c107/common/ac_display.lua#L50-L72) | SOURCE_CONFIRMED，仅用于历史源码比对 |
| COMMUNITY-ADU-CONFIG | [a67596af4abaa828dd99035255809da234b066c1](https://github.com/Blumlaut/ac-adu-dash/blob/a67596af4abaa828dd99035255809da234b066c1/ADU.ini#L15-L25) | SOURCE_CONFIRMED，仅证明样本如何配置。AC、CSP 版本未知 |

没有把两个 Git 提交分别对应到两个发行包。源码差异与发行包声明差异独立记录。本次没有 AC 实机版本、已安装 CSP 的内部构建号或游戏测试结果，不据此给出最低 CSP 版本、连续兼容区间或其他预览版承诺。

## 发行包差异

限定扫描 `ac.StateCar : ClassBase` 到下一条 class 声明之前的 @field 名称。扫描范围为 0.2.11 第 3837–4104 行、0.3.1 第 4574–4853 行。以下名称与类型为 SOURCE_CONFIRMED，某个名称在一个字段块中未出现为 STATIC_TESTED，核查方法为按上述范围提取字段名并比较，分别得到 266 与 278 个不同名称。这不是首次引入版本的判定。

| 核对项 | 0.2.11 | 0.3.1 | 使用限制 |
| --- | --- | --- | --- |
| daytimeRunningLights | 未列出 | 4732，boolean | 不作为两版共有输入 |
| isRequestingPitStop | 未列出 | 4706，boolean | 区分进站请求与已进入维修区 |
| isRefueling、isChangingTyres、isRepairing | 未列出 | 4620–4622，均为 string | 名称以 is 开头也不能直接假定是布尔值，实际取值 UNVERIFIED |
| wheels | 3949，数组注释明确从 0 起共 4 项 | 4694，类型显式列出 0–3 | 类型表达不同，不能据此宣称索引行为已改变 |

## 独立的游戏证据

上方 NOT_RUN 只针对发行包比对。AC 1.16.4 x64、CSP 0.3.2-preview2 / 4305 的单车实测分别见[双布局报告](../case-studies/valhalla-dual.md)及[综合仪表报告](../case-studies/valhalla-integrated.md)。RUNTIME_VERIFIED 仅覆盖对应专车入口和报告所列场景。通用 adapter.lua 与 display.lua 的游戏接线仍为 NOT_RUN。
