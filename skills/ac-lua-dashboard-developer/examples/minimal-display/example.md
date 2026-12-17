# AC-LUA-EX-0001 · 车速、挡位与转速

本项目原创的[单文件仪表](dashboard.lua)和[独立模拟测试](check.lua)。2026-12-17 已离线验证。仅 dashboard.lua 供车辆显示脚本参考，check.lua 在独立解释器中替换宿主对象，不能作为车辆脚本加载。未包含模型、字体、材质或可直接覆盖的车辆配置。

## 输入与显示策略

- 以 640 × 240 为设计画布，按区域尺寸等比例缩放并居中，假设局部原点为 (0, 0)。深色背景覆盖整个区域，只适合独占屏幕。已有叠加层时先评估背景策略。
- 读取关联车辆 speedKmh、gear、rpm、rpmLimiter。车速与转速四舍五入。gear 选择稳定挡位，倒挡 R、空挡 N，前进挡显示数字。
- 以 20 段表示转速与有效正限转阈值之比，向下取整，超过阈值时封顶。缺少有效阈值时显示 RPM SCALE --，保留有效的数字转速。
- 显示容量为三位车速、两位前进挡、五位转速。负车速、负转速、非有限数、缺失或超出容量时显示占位符。范围是示例布局选择，不代表车辆物理限制。无车时仍绘制占位符；无有效画布时不提交绘制。
- 使用 aria 作为候选 AC 字体，显式指定位置和字宽。字符支持、实际像素边界、坐标偏移及目标车资源均为 UNVERIFIED。

## 技术依据

[版本指纹](../../references/compatibility.md)对应 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 与 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 的 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua`。AC 版本未知。下表名称和参数为 SOURCE_CONFIRMED，注释含义为 DOCUMENTED。

| 脚本使用位置 | 0.2.11 行 | 0.3.1 行 |
| --- | --- | --- |
| car、script.update | 13688–13714 | 14361–14387 |
| gear、rpm、rpmLimiter、speedKmh | 3908–3914 | 4650–4656 |
| ac.currentDisplaySize | 11476–11478 | 12099–12101 |
| display.rect、display.text、display.horizontalBar | 15050–15067 | 15836–15853 |

[绘制依据](../../references/drawing-and-layout.md)另列 vec2 与 rgbm 构造及分段绘制的源码位置。两种构造按 CSP-LUA-SDK 7cf60f5 注释使用，未建立与具体发行包的代码映射。

## 离线复核

从本示例目录，在独立 LuaJIT 进程中执行 `luajit check.lua`。也可在装有 Lupa 的环境使用本次实测命令。

```powershell
python.exe -B -c "from lupa.luajit21 import LuaRuntime; LuaRuntime().execute('dofile([[check.lua]])')"
```

AC-LUA-1C · STATIC_TESTED · PASS。Python 3.14.0、Lupa 2.8、LuaJIT 2.1.1774896198。15 组模拟帧核对显示文本、分段数量、估算边界和异常输入。脚本仅读取同目录示例，在进程内记录绘制参数，退出即结束。

| 输入 | 预期及观察到的绘制参数 |
| --- | --- |
| 123.6 km/h、4 挡、4000 / 8000 rpm | 124、4、4000，点亮 10 段 |
| 静止、空挡、转速 0、阈值有效 | 0、N、0，点亮 0 段 |
| 倒挡、达到阈值 | R，点亮 20 段 |
| 阈值 0、负数或缺失 | 保留数字转速，改用缺失提示 |
| 车不存在、画布有效 | 文本占位，无分段条 |
| 画布尺寸无效 | 无绘制调用 |

## AC-LUA-1E · 单车实测边界

2026-12-17，AC 1.16.4 x64、CSP 0.3.2-preview2 / 4305，单车练习。来源 record:AC-LUA-1E，私有日志与截图，汇总 SHA-256 9bb35aab58253433c1d2ac1d898832ea804bb4169b4b7e7ff1347448f5b896c7。示例 dashboard.lua SHA-256 536db5ea56f15b36acf6c70f672b5c4e9e9d58ab18759ab82556e70940ee78d3。

- RUNTIME_VERIFIED：加入只读日志的示例在选定网格上显示车速、挡位、转速及分段条，另一块车机仍单独显示。原生数字文字与 Lua 输出一度叠加，临时隔离该车的九个 ITEM 段后重复文字消失。排查时先区分绘制层，避免直接替换共享材质或删除整份数字仪表配置。
- STATIC_TESTED：对未加日志的原示例回放 120 条记录，数字和分段数符合断言。未对每个动态采样帧做像素验收。
- UNVERIFIED：其他车、其他构建、真实限转、字形全集与完整功能替代。两个早先的公开 SDK 样本仍仅为声明核对。

## 隔离接入与回退

获得隔离样本授权后先按[配置说明](../../references/configuration.md)查找已知可工作的绑定。保存原配置和脚本，确认该屏幕可独占。将示例作为单独脚本，仅调整测试段的脚本引用，保留真实网格名、资源路径与其余配置。未确认绑定时不猜键或写入工程。

对照离线帧检查画面、R/N 字符、转速封顶、显示区四角与切换车辆后的状态。记录构建、日志和截图。恢复原脚本引用并核对配置差异，仅撤销本次测试产生的内容。
