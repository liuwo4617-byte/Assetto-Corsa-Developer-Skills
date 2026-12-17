---
id: AC-LUA-REF-0002
domain: ac-lua-dashboard-developer
checked_at: "2026-12-17"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1]
evidence: {runtime: NOT_RUN, scope: "逐项证据与修订见正文"}
---

# 核查一个符号

核查于 2026-12-17。下表两列为 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 发行包中 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua` 的行号。仅覆盖[登记的两个文件摘要](compatibility.md)，AC 版本未知。除单列状态外，每行名称、类型及签名为 **SOURCE_CONFIRMED**，注释语义为 **DOCUMENTED**，游戏行为均未测试。

| 结论 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| ac.getPatchVersion() 返回可空字符串，ac.getPatchVersionCode() 返回整数。建议实测时同时记录 | 2428–2433 | 3040–3045 |
| ac.debug(key, value) 与 ac.log(...) 有声明。用于后续记录输入和状态，未验证输出位置 | 4461、4466 | 5231、5236 |

1. 确认要核查的是字段、回调、函数还是配置键。在允许读取的目标 SDK 中按完整名称检索，向上确认所属类、模块与类型。不要只凭同名结果选用。
2. 对照参数顺序、返回类型、可空性、计量单位和物理数据限制。例如要计算剩余圈数，应同时核对 fuel 与 fuelPerLap，并查明未就绪值。
3. 记录目标 CSP、脚本类型、文件行号或固定源码链接、直接证据、限制和实际执行的测试。若只能查到其他构建，限定结论范围，保留已有实现或提供不依赖该接口的方案。
4. 未找到声明时查目标版本的生成文档与上游实现；仍无法确认就标 UNVERIFIED。用户提供的符号名称也需同样核验。

## 交付时标注证据

| 状态 | 支持的结论 |
| --- | --- |
| DOCUMENTED | 文档或注释明确描述 |
| SOURCE_CONFIRMED | 在指定修订中定位到声明或实现 |
| STATIC_TESTED | 仅限已执行的离线断言，包括模拟输入 |
| RUNTIME_VERIFIED | 已有对应游戏版本、环境、复现过程与实测证据 |
| UNVERIFIED / CONFLICTING / DEPRECATED | 分别标注待核验问题、证据冲突、已有明确弃用依据 |

检查另记 PASS、FAIL、BLOCKED 或 NOT_RUN。不能用模拟结果填补运行证据。
