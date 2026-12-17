---
id: AC-LUA-REF-0003
domain: ac-lua-dashboard-developer
checked_at: "2026-12-17"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, CSP-LUA-SDK]
evidence: {runtime: NOT_RUN, scope: "逐项证据与修订见正文"}
---

# 回调、状态和刷新

核查于 2026-12-17。下表两列为 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 发行包中 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua` 的行号。仅覆盖[登记的两个文件摘要](compatibility.md)，AC 版本未知。除单列状态外，每行名称、类型及签名为 **SOURCE_CONFIRMED**，注释语义为 **DOCUMENTED**，游戏行为均未测试。

[CSP-LUA-SDK · 7cf60f5，README 第 18–38 行](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/README.md#L18-L38)（DOCUMENTED）说明通用库先于类型库加载，SDK 定义随构建分发。宿主优先查找 `script` 上的回调，并缓存已找到的函数引用。开发建议是在固定回调内切换页面状态，避免依赖运行中替换回调函数。

| 结论 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| script.update(dt) 的 dt 为距上次调用的秒数。回调注释称每帧调用，但脚本计时说明明确考虑跨多帧运行，不能据此保证每个图形帧都执行 | 13711–13714、2885–2888 | 14384–14387、3504–3506 |
| ac.boostFrameRate() 请求下一帧更新，注释提及 SKIP_FRAMES。未确认配置默认值 | 11484–11486 | 12107–12109 |
| ac.skipFrame() 跳过绘制阶段；调用前已提交的绘制命令可能累积。应先决定是否跳过再绘制 | 11488–11490 | 12111–12113 |
| ac.isSkippingFrame() 查询跳帧状态；注释说明无纹理 SCRIPT 段总返回真，需和 SCRIPTABLE_DISPLAY 段区分 | 11492–11495 | 12115–12118 |

## 排查更新停止

- 从授权的日志确认是否加载、是否有首次错误，再对照回调次数和输入变化。若根本未进入回调，先排查绑定。
- 将状态采样、页面切换和绘制分别观察。确认状态是否仍在推进，再比较是否有提前退出或跳过绘制。不要用强制刷新掩盖异常。
- 保留原状态机。重现页面切换、重新加载和车辆变化，避免将上一辆车或上一页面的值留在屏幕上。以上是排查步骤，未假定具体重载顺序。
