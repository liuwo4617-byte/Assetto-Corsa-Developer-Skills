---
id: AC-LUA-REF-0007
domain: ac-lua-dashboard-developer
checked_at: "2026-12-18"
applicability: {assetto_corsa: unknown, csp_builds: ["0.2.11", "0.3.1"], script_type: ac_car_scriptable_display}
sources: [CSP-RELEASE-0-2-11, CSP-RELEASE-0-3-1, CSP-LUA-SDK]
evidence: {runtime: NOT_RUN, scope: "逐项证据与修订见正文"}
---

# 车辆显示的绘制与布局

要复用几何针、刻度或透明数字图集，查看[组件接线与独立调用](../examples/components/example.md)。组合示例的宿主绘制集中在 [paint.lua](../examples/components/paint.lua)。

核查于 2026-12-17。下表两列为 [CSP 0.2.11](https://acstuff.club/patch/?get=0.2.11) 和 [CSP 0.3.1](https://acstuff.club/patch/?get=0.3.1) 发行包中 `extension/internal/lua-sdk/ac_car_scriptable_display/lib.lua` 的行号。仅覆盖[登记的两个文件摘要](compatibility.md)，AC 版本未知。除单列状态外，每行名称、类型及签名为 **SOURCE_CONFIRMED**，注释语义为 **DOCUMENTED**，游戏行为均未测试。

## 先核对绘制区域

| 接口与用途 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| ac.currentDisplayPosition() 返回当前显示区域在纹理内的像素位置 vec2 | 11472–11474 | 12095–12097 |
| ac.currentDisplaySize() 返回显示区域的像素尺寸 vec2 | 11476–11478 | 12099–12101 |
| ac.currentDisplayTextureResolution() 返回整张显示纹理的像素分辨率 vec2 | 11480–11482 | 12103–12105 |
| display.rect(params) 使用 pos、size、color 组织矩形，位置指左上角，坐标与尺寸以像素表示 | 15050–15052 | 15836–15838 |
| display.image(params) 接收图像路径、位置、尺寸、颜色及 uvStart、uvEnd。注释建议多图时考虑图集 | 15054–15059 | 15840–15845 |
| display.text(params) 使用 AC 字体。参数包括 text、pos、letter、font、color、alignment、width、spacing。字体注释列出 content/fonts 和脚本目录 | 15061–15063 | 15847–15849 |
| display.horizontalBar(params) 定义分段条，含位置、尺寸、间隙 delta、总段数 total、点亮数 active 及两种颜色 | 15065–15067 | 15851–15853 |
| 同一环境也声明 ui.drawImage、ui.drawRectFilled、ui.acText，后者有独立的字体栈接口 ui.pushACFont 和 ui.popACFont | 11954、12079、12675、12689–12692 | 12599、12732、13330、13344–13347 |
| display.mirror(params) 和 display.interactiveMesh(params) 有声明。后续需另测镜面及事件坐标 | 15603、15609 | 16400、16406 |

**待测设计**　先记录三个区域查询结果。用已知尺寸的四角标记验证坐标原点与裁剪，再决定是否手动加偏移。单凭查询接口不能确定屏幕绑定、UV 翻转或脚本画布是否已应用偏移。

## 参数与边界

以下源码引用以 [CSP-LUA-SDK 的 7cf60f5](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/common/ac_display.lua) 为主。这里只确认指定提交的实现，未映射到发行包。旧版对照为 CSP-LUA-SDK-BASELINE 的 cbe1937。

**矩形与图像 · SOURCE_CONFIRMED**。在[第 4–37 行](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/common/ac_display.lua#L4-L37)，封装把起点和起点加尺寸作为两个角交给底层接口。排查尺寸错误时区分 size 与第二个端点。

**分段条 · SOURCE_CONFIRMED**。[第 75–99 行](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/common/ac_display.lua#L75-L99) 先从总宽度扣去各段间隙再除以总段数，从第 1 段起按序号与 active 比较。建议调用侧检查 total 为正整数、间隙未占满宽度，active 限于 0 至 total。实现未读取参数表列出的 text，不能据此承诺自动绘制标签。

构造参数见 [vec2 的上游说明](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/common/ac_primitive_vec2.d.lua#L1-L11)和 [rgbm 的上游说明](https://github.com/ac-custom-shaders-patch/acc-lua-sdk/blob/7cf60f5a406820ee4e39f3a62ed121fa36274001/common/ac_primitive_rgbm.d.lua#L1-L19)（CSP-LUA-SDK，7cf60f5，DOCUMENTED，2026-12-17）。示例按说明使用两个数构造位置、四个数构造颜色。构造行为仍需在目标宿主确认。

先测最长文本与缺失占位符，再测字体是否包含所需字符。对齐有争议时先使用显式起点，避免依赖未核实的默认参数。

## 高级绘制 · 2026-12-18

以下 18 段取自[版本对照](compatibility.md)中已核对摘要的车辆显示 lib.lua。表中两个版本对应片段按行比较一致（**STATIC_TESTED**），接口及参数为 **SOURCE_CONFIRMED**，注释约定为 **DOCUMENTED**。仅覆盖所列行，不推导最早支持版本、底层渲染一致性或其他脚本环境。

| ui 接口与约定 | 0.2.11 | 0.3.1 |
| --- | --- | --- |
| imageSize 返回 vec2，缺图或未就绪可能为零 | 11925–11928 | 12571–12574 |
| isImageReady 首次查询可触发加载，本地默认同步 | 13182–13187 | 13830–13835 |
| drawImage(imageSource,p1,p2,color,uv1,uv2,mode)，p1/p2 是工作区左上与右下两个角，默认白色、整图、拉伸。异步未就绪时可见透明替代 | 11938–11954 | 12583–12599 |
| drawImageQuad(imageSource,p1,p2,p3,p4,color,uv1,uv2,uv3,uv4)，默认 UV 依次左上、右上、右下、左下 | 11997–12012 | 12642–12657 |
| drawQuadFilled(p1,p2,p3,p4,color) | 12014–12019 | 12659–12664 |
| beginGradientShade() 与 endGradientShade(p1,p2,col1,col2,useAlpha)，末项为真时用渐变透明度乘原透明度，默认假 | 12046–12053 | 12691–12698 |
| drawRectFilledMultiColor 的四角颜色依次为左上、右上、右下、左下 | 12081–12087 | 12734–12740 |
| drawLine(p1,p2,color,thickness) | 12089–12095 | 12742–12748 |
| drawTriangleFilled(p1,p2,p3,color) | 12139–12143 | 12792–12796 |
| pathClear() | 12188 | 12841 |
| pathArcTo(center,radius,angleFrom,angleTo,numSegments) 追加弧，默认 10 段，注释未写角度单位 | 12220–12227 | 12877–12884 |
| pathArcToFast 用十二等分的整数角标 | 12248–12253 | 12905–12910 |
| pathStroke(color,closed,thickness) 描边，默认不闭合、宽度 1 | 12203–12206 | 12860–12863 |
| beginRotation() 记录后续顶点。endRotation(deg,offset) 自动取中心，endPivotRotation(deg,pivot,offset) 使用窗口空间支点。正角逆时针，兼容偏移见下文 | 12340–12360 | 12997–13017 |
| pushACFont / popACFont、calculateACTextSize 与 acText，AC 字体查找位置含 content/fonts 和脚本目录 | 12675–12692 | 13330–13347 |
| pushDWriteFont / popDWriteFont，支持字体名与 TTF 路径组合、字重和样式，可指定脚本相对路径 | 12694–12711 | 13349–13366 |
| measureDWriteText(text,fontSize,wrapWidth) 返回 vec2，先设字体 | 12719–12724 | 13374–13379 |
| dwriteDrawTextClipped(text,fontSize,posMin,posMax,hAlign,vAlign,wrap,color)，两轴默认居中，默认不换行 | 12175–12183 | 12828–12836 |

### 透明贴图、图集和文本

下列建议参考上表与[组合绘制](../examples/components/paint.lua)。目标车的外观仍需实测。

1. 就绪、尺寸、Alpha 分开检查。零尺寸不足以判缺图。先画白色调制整图，再画单格，最后加动态透明度。分别在黑白底上检查边缘、残影和叠色。不要从 RGBA 容器推断有效透明像素、预乘方式或最终发光。异步等待应有超时、诊断与可读回退。
2. 等距无外边框图集采用零基索引 i，先验证整数和 0 ≤ i < 列数 C × 行数 R。列 x = i mod C，行 y = floor(i/C)。UV 对角为 (x/C,y/R) 与 ((x+1)/C,(y+1)/R)。带间隔或非等宽资源按实测像素矩形除以整图尺寸。裁减进度条时同步裁短屏幕矩形与 UV，避免挤压剩余图案。
3. 固定数字可用图集，保存字形映射、基线、步进、空格与缺字符号。自由文本按字体类型选成对的测量与绘制接口，同字号、换行宽度和字体栈。分支提前退出或绘制出错也要恢复栈。以 0、88、111、R、N、负号、最长中文和缺字检查宽度与裁剪。display.text 的对齐[另有冲突](known-limitations.md)，不要混用约定。

### 圆弧、刻度与三种指针

**坐标约定**　参考[指针](../examples/components/needle.lua)，先在设计坐标定义中心 O 和半径，使用等比缩放与统一平移。输入有效且上限大于下限时，线性比例 f = clamp((值−下限)/(上限−下限),0,1)，角度 θ = 起角 + 有符号跨度 × f。非线性盘需单独标定。计算三角函数前将度转换为弧度。屏幕向下为正 Y，点为 O + r(cos θ,sin θ)。在此约定下正跨度顺时针。保持连续角。

- **刻度**　N 个间隔含 N+1 个端点位置，N 必须为正整数。第 i 个刻度取 f=i/N，按内外半径算两点画线，文字锚点另算。闭合整圈去掉重复端点。按静态刻度缓存几何，尺寸或布局变化后重算。
- **圆弧**　[刻度模块](../examples/components/scale.lua)将角度换算为弧度，略过零长段并对端点排序。绘制时先清路径，追加圆弧，再开放描边。分段数按目标半径与锯齿表现复核。
- **几何指针**　按同一转速样本计算刻度进度和指针三角形。先画底层和刻度，再画指针与文字。
- **贴图四角旋转**　候选方案。每个角先减去素材轴心，按目标比例得到 (x,y)，再算 O + (x cos θ − y sin θ, x sin θ + y cos θ)，保持 UV 与原角一一对应，交给 drawImageQuad。θ 取目标角与素材零位的差。离线仅测偏轴 90°，需实测翻转、裁剪和采样。
- **批量旋转**　候选方案。只在 beginRotation 和结束调用之间画要转的元素。两种结束接口的 SDK 注释均提示兼容偏移，建议从期望逆时针度数减 90。不得把该修正套到前两种方案。先用非对称图案测试 0°、±90°、180° 和偏心支点，核实窗口空间与局部显示区的关系，再选择自动中心或显式轴心。

**STATIC_TESTED 范围**　[组合测试](../examples/components/check.lua)覆盖图集取格、指针角度、刻度及启动动画的合成输入。未据此验证目标车字库、混合与真实旋转方向。
