---
id: AC-LUA-REF-0009
domain: ac-lua-dashboard-developer
checked_at: "2026-12-17"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, CSP-LUA-SDK, CSP-LUA-SDK-BASELINE]
evidence: {runtime: NOT_RUN, scope: "逐项证据与修订见正文"}
---

# 不能直接推广的结论

核查于 2026-12-17。下表两列为 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 发行包中 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua` 的行号。仅覆盖[登记的两个文件摘要](compatibility.md)，AC 版本未知。除单列状态外，每行名称、类型及签名为 **SOURCE_CONFIRMED**，注释语义为 **DOCUMENTED**，游戏行为均未测试。

以下源码引用以 [CSP-LUA-SDK 的 7cf60f5](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/common/ac_display.lua) 为主。这里只确认指定提交的实现，未映射到发行包。旧版对照为 CSP-LUA-SDK-BASELINE 的 cbe1937。

**文字水平对齐 · CONFLICTING**。两版生成声明的参数注释（15062、15848）与[源码注释和实现第 39–72 行](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/common/ac_display.lua#L39-L72)之间有歧义。参数说明同时把 0.5 和 1 描述为居中含义；实现中，位置存在且容器宽度大于估算文字宽度时，水平增量等于剩余宽度乘 alignment。按此计算 1 取全部余量。不能把源码推算当作两版的实测结果。

**重复使用位置对象 · SOURCE_CONFIRMED**。[cbe1937 第 50–71 行](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/cbe19370ca6621f164d50db7c11c75bf2e45c107/common/ac_display.lua#L50-L71) 的对齐分支直接更新传入位置的 x。[7cf60f5 第 50–72 行](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/common/ac_display.lua#L50-L72) 增加位置条件并先复制到临时向量。若文字逐帧漂移，可在隔离测试中对照每次绘制前后的入参值。

**交互区域默认值 · CONFLICTING**。两版交互参数说明（15608、16405）给出 1024×1024 的示例值。[7cf60f5 第 99–109 行](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/car_scriptable_display/car_scriptable_display_utils.lua#L99-L109) 的内部回退为 1×1。示例、生成阶段和最终运行行为未建立对应关系。后续应显式指定所需分辨率，再对照省略参数的行为。

## 验证建议

对齐问题以固定字体和相同容器测试 0、0.5、1 三组起点，并记录连续绘制前后的入参。交互问题分别测试明确分辨率与省略值。实际像素位置、点击命中、跳帧和字体可用性均为 UNVERIFIED；不要据此宣称兼容。

强光反射、方向盘上沿和动态文字残影的观察与待验证原因见[Valhalla 双布局报告](../case-studies/valhalla-dual.md)。
