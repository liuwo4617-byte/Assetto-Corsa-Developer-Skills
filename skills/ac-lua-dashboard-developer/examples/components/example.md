# AC-LUA-EX-0003 · 仪表组件与组合示例

2026-12-18 · LuaJIT 2.1 · 目标脚本 ac_car_scriptable_display。九个模块均为原创，单个文件可单独加载，无外部资源、CSP 全局或其他模块依赖。每次调用构造函数返回独立实例。配置错误可触发 assert，运行期未知值按下表处理。以下接口和策略为本例源码 **SOURCE_CONFIRMED**，指定合成场景 **STATIC_TESTED**。仅[Valhalla 综合仪表案例](../../case-studies/valhalla-integrated.md)所列组合分支在专车入口下 **RUNTIME_VERIFIED**。通用 display.lua 的游戏检查仍为 **NOT_RUN**。

## 单独使用

[recipes.lua](recipes.lua) 每个同名函数只加载一个模块。以下代码在本目录运行，按需取一个示例。所有坐标为局部像素，dt 和持续时间为秒。

```lua
local demo = require('recipes')
local pointer = demo.needle()
assert(pointer.degrees == 330)
local marks, segment = demo.scale()
assert(#marks == 41 and segment.lo < segment.hi)
```

下表中 make 代表 require 对应模块名。构造参数属于示例接口，和 CSP 的 API 分开。

| 方向与入口 | 构造与每帧调用 | 输出和约束 |
| --- | --- | --- |
| [圆表指针](needle.lua) | make(cx,cy,r,start,span,low,high,width,tail) 返回 pin(value) | 零度向右，Y 向下，正跨度顺时针。度数保留连续角，返回比例和三角顶点。数值越界钳制，缺数不出针 |
| [圆弧刻度](scale.lua) | make(cx,cy,r,start,span,count,majorEvery) 返回 ticks 和 arc(from,to) | count 为间隔数，完整一圈去重。弧输入比例 0–1，输出弧度端点及分段数，空弧返回 nil |
| [数字图集](atlas.lua) | make(cols,rows,map) 返回 cell(index)、glyphs 与 run(text,x,advance) | 零基等距格。字节串适用于 ASCII；缺字返回 nil 和位置，避免半串错位。任意图标可单独按格读取 |
| [启停与扫描](sequence.lua) | make(bootSeconds,stopSeconds) 返回 step(dt,power,skip,frozen) | 外部布尔电源；off、boot、live、stop。返回 alpha、head、tail，启停打断时从现有亮度过渡。skip 跳至终态，冻结优先 |
| [多布局和页面](pages.lua) | make(layoutIDs,pageIDs,duration,initial) 返回 step(dt,event,ready,frozen) | ID 为非空列表内的唯一字符串。event 取 layout、page 或 nil。首项必须可绘制。等待 ready(target,requested) 和上一动画结束后成对提交，后续请求沿待提交值推进。changed 表示提交，old 和 split 驱动裁剪 |
| [按键](button.lua) | make('hold',seconds) 或 make('toggle') 返回 step(level,dt,focus) | 首次采样只建基线。保持式按下后从下一次仍按住的样本起累计，短按释放、长按一次，翻转式两沿都触发 short。失焦传 nil，缺失通道取消。短于采样周期的按键仍可漏读 |
| [告警及临时覆盖](alerts.lua) | make(rules) 返回 step(values,dismissId,dt) | rules 按优先级，含 id、kind、可选 seconds 和 dismissible。flag 读布尔，high 和 low 需要 trip、clear 两个回差阈值。只有前台提示累计时长，遮挡后续计。缺失标入第二返回表，不伪造解除。超时或确认后等有效解除才重置 |
| [遥测与油耗](telemetry.lua) | make(window,maxGap,minKm) 返回 sample(car,sim,dt) | 速度幅值、挡位、转速、限转比例 load、燃油 L、油量比例 tank、水温、故障判据、估算续航 km 和窗口 L/100 km。无有效分母或信号时省略该值，跨重置、加油、回放及离线物理不接续历史 |
| [偏好恢复](preferences.lua) | make(layoutIDs,pageIDs,read,write) 返回 initial 和 commit(layout,page,blocked) | read() 返回普通表，write(layout,page) 须明确返回 true 才接受。非法 ID 回到首项。拒绝受阻和非法提交，跳过相同值。失败不更新缓存，调用方可重试。accepted 仅表示后端受理 |

## 组合接线

[display.lua](display.lua) 是独占画布的入口模板。它调用 [dashboard.lua](dashboard.lua) 产生快照，再由 [paint.lua](paint.lua) 绘制。九个模块、这三个文件和 [digits.png](digits.png) 同级放置，按目标车目录调整 require 与资源路径。已有工程保留原 script.update，在原回调内选用需要的逻辑。无需部署 recipes.lua、check.lua。不要覆盖已有同名模块、原生仪表或车机。

1. 模板默认不读按键，不启用持久存储，电源明确设为开。获授权后再绑定空闲的 ui.KeyIndex，或按[输入参考](../../references/timing-and-animation.md)给 readButton 提供持续布尔电平。短按切换 drive、fuel、trip，长按 0.7 秒切换 road 与 sport。告警占用焦点，低油可短按关闭。冻结时只跟踪电平。
2. 要显示停机渐隐，给 powerOn 提供已核实的电源信号；没有证据时保持默认，不用混动车的零转速推断断电。静止开机 1.6 秒，关机 0.6 秒。速度幅值超过 1 km/h 或回放跳至稳定状态。动画单步上限 0.1 秒，油耗窗口独立用有效 dt。
3. 每屏单独创建 update。重新连接、车辆索引变化、resetCounter 或会话索引变化都会重建临时状态并重新读取偏好。示例内存后端在同一入口实例内保留选择。按车、屏幕、修订分配唯一 storagePrefix 才启用 ac.storage。跨车复用入口时需另按车辆身份隔离后端。冻结时禁止提交。写入受理不代表已经落盘。
4. 组合示例画布 800×320，按宽高最小比例居中。Road 和 Sport 共用同一转速刻度、指针与进度弧，转速升高时均顺时针推进。切换样式只改变配色与标识。同一转速下针尖位置保持一致。车型标定须依据目标车辆资料。独立告警覆盖不改用户页面。转场每步最多 0.1 秒，标称 0.32 秒。绘制异常会弹出当前裁剪再抛给调用方，宿主错误处理另接。
5. [原创透明图集](digits.png) 为 168×72 RGBA，6×2 格，每格 28×36。0–9 为数字，10 为减号，11 为感叹号。由本项目原创点阵生成，无车辆素材或外部字体文件。未就绪时回退至 DirectWrite 文字。图集没有覆盖任意 Unicode。保持图像比例，目标纹理上复查边缘和偏移。

**标定边界**　8000 rpm、温度 110/105 °C、燃油 5/6 L、低油覆盖 4 秒、油耗窗口 10 秒、最大采样间隔 2 秒、距离门槛 0.01 km 与加油检测容差 0.005 L 都是示例选择。trip 页显示最近窗口油耗。每圈耗油按 L/圈解释。不得作为所有车型的故障标定或电池续航。按目标车复查信号、屏幕、按键、存储和告警条件。

## 依据与复测

| 内容 | 直接依据及证据上限 |
| --- | --- |
| 几何、图集、渲染 | [1F 双版 SDK 行号](../../references/drawing-and-layout.md) |
| 采样、历史和告警 | [1G 字段表](../../references/telemetry.csv)、[读取条件](../../references/vehicle-data.md) |
| 启停、页面、输入和偏好 | [1H 双版 API](../../references/timing-and-animation.md) |
| 宿主 | [固定归档](../../references/compatibility.md) CSP-RELEASE-0-2-11 / CSP-RELEASE-0-3-1 的车辆显示 lib.lua。__dirname 2047/2653、isKeyDown 2959/3576、log 4466/5236、storage 6588/7452、currentDisplaySize 11478/12101、dwriteDrawText 12157/12810、script.update 13711–13714/14384–14387。声明 SOURCE_CONFIRMED，注释 DOCUMENTED，目标构建仍须单独验证 |

离线复测在本目录使用 LuaJIT 2.1 运行 [check.lua](check.lua)，仅在隔离进程中提供模拟全局。实际电源、偏好写盘、其他字体与跨车型兼容性仍 UNVERIFIED。回退时还原原入口与配置，仅撤销本例新增文件。
