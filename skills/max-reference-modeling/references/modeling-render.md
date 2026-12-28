# 参考图建模与渲染实践

## 原图对位和几何

- 全长标定使用产品或建筑的完整轮廓端点，参考平面不参与模型包围盒。图片宽高保持比例，前视参考可用冻结贴图平面，`renderable=false`，`showFrozenInGray=false`。
- 屏幕像素映射到世界 XZ：`x=(pixelX-left)*scale`、`z=(baseline-pixelY)*scale`。厚度沿 Y，对称结构居中。不是所有侧视图都使用本案例的 baseline/端点。
- 本案例 Euler 旋转方向出现过反向问题，显式矩阵可靠：
  - 样条局部 XY → 世界 XZ，Extrude 朝 -Y：`matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,depth/2,0]`。
  - 圆柱局部 Z → 世界 +X：`matrix3 [0,1,0] [0,0,1] [1,0,0] [startX,0,centerZ]`。
- 若参考图上下反转，检查平面朝向和 UV。本案例通过 `diffuseMap.coords.V_Tiling=-1`、`V_Offset=1` 修复。先看结果再应用，别对所有图无条件翻转。
- 样条外轮廓 + 反向内环 + Extrude 可保留贯穿孔。布尔用最终几何测试，避免只画黑线模拟凹槽。
- ProBoolean 的已验证减法调用：`ProBoolean.createBooleanObjects host cutters 2 0 0`。随后 `ProBoolean.SetPlanarEdgeRemoval host 0`、`convertToPoly host`。使用前记录形状，之后检查槽底射线命中与开边。布尔失败不能静默当完成。
- 本案例普通面 `Chamfer.smooth=false` 配合 Weighted Normals 消除了大平面斜三角明暗。交付旧版时把最终效果烘焙为网格，不能留下 Weighted Normals 依赖。
- `polyop.getFaceCenter node face` 返回的坐标受输入类型/坐标系影响。本案例节点输入已为世界坐标，再乘 `objectTransform` 会重复变换，导致找不到槽底。始终先打印一点与包围盒验证，避免套用矩阵两次。
- 按包围盒取长度：`nodeGetBoundingBox n (matrix3 1)`。可用 `intersectRay` 从侧面查凹槽深度，从孔中心确认无命中。用副本 `convertToPoly` 后 `polyop.getOpenEdges` 检查闭合，避免改动成品做检查。

## Max 原生批处理

先按目标版本核对可执行文件和 `maxVersion()`。以下示例中的 `$batch` 为实际安装目录内的 `3dsmaxbatch.exe` 完整路径，场景目录和脚本均由使用者指定。

PowerShell 调用：

```powershell
& $batch $scriptPath -listenerlog $logPath
```

- 脚本可用普通文件工具编写，但几何运算在 Max 中执行。批处理启动通常二十余秒，保留会话，查看 listener 日志和完成状态，不能仅凭进程启动判成功。
- Windows 路径在 MAXScript 中用逐字字符串或正斜杠。普通字符串中的反斜杠可能触发转义，例如 `maps/reference.png` 可避免此问题。
- 仅为已确认 mm 的新建或复核任务在独立进程设置 `units.SystemType=#millimeters` 和 `SystemScale=1`。载入既有场景用 `loadMaxFile ... useFileUnits:true`，读取实际单位并用已知尺寸交叉核验。厘米与毫米混用曾造成十倍误判。
- 不使用 `renderer`、`tube`、`taper`、`profile` 等可能碰到全局符号的自定义函数/变量名。
- `showInterface` 用于单个 interface，`showInterfaces` 用于支持接口的对象。不能把 struct 或 undefined 传进去。
- MAXScript 的 `catch` 内重新抛出需 `throw()`。`throw errorText` 会在编译阶段报错。可先保存 `getCurrentException()` 输出，再 `throw()`。

## 白模黑线（仅用户需要渲染时）

- 使用内置 `Default_Scanline_Renderer()` + `InkNPaint()`。中文版渲染器菜单名为“扫描线渲染器”。普通着色视口不会自动显示 Ink ’n Paint 的黑线，必须解释视口和最终图的区别。
- `resetMaxFile` 后渲染器可能回到 Arnold。新建黑线场景要复核生产渲染器。打开已有场景时先记录原设置，只有本次要求转换时才在副本修改。
- 本案例 OCIO 下 InkNPaint 发灰。`ColorPipelineMgr.mode=#gamma` 后得到预期白色。该 API 是现代 Max 的，不能把它写进面向 2018 的纯模型脚本。
- 本案例最终设置可作起点：`mat1_on=false; paint_color=white; shade_color=color 246 247 249; shade_amt_on=true; shade_amt=3; spec_on=false; min_ink_width=0.85; max_ink_width=0.85; ink_quality=3; color1=black`。
- `smgroup_edge_ink_on=false`、`edge_ang_ink_on=false` 避免全网格线。`self_overlap_ink_on=true`、`self_underlap_ink_on=true` 保留重叠轮廓。
- 新凹槽在正面光照下可能接近全白。槽底使用略灰的同类 InkNPaint 子材质，材质 ID 边线 `matid_ink_on=true; matid_adj_req_on=false; matid_intersect_bias=0.01` 可以使真实几何结构清楚。颜色和结构线只是增强可读性，不能替代建槽。
- 本案例三点光加轮廓光：主 1.3、补 .85、背 .65、轮廓 .4，方向光范围覆盖整模型。不是通用曝光值，最终必须看出图。
- 保存输出：`saveMaxFile path saveAsVersion:2024`。带资源的归档用 Max 的 `archiveMaxFile zipPath`。归档通常不自动包含另外输出的 PNG，需要分别交付。
- “输出路径不存在，正在终止渲染”时，重设用户本地有效输出路径。只预览则取消勾选“保存文件”。不要让交付文件依赖作者机器的绝对输出目录。
