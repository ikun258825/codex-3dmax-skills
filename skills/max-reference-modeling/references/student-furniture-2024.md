# 基础家具与产品组合 · Max 2024

适用沙发套装、折面椅、翻门抽屉柜和相似练习。按参考图提取轮廓与配色。数量、部件限制、尺寸、允许操作、参考优先级和版本以具体项目为准。禁止布料模拟时用顶点调整和软选择。

## 环境与执行

Max 2024 的版本号为 26000。使用 `maxVersion()`、`getMAXFileVersionData` 核对。以下变量需替换为本机实际路径。

```powershell
& $batch $scriptPath -listenerlog $logPath
```
在 Max 进程中使用 `from pymxs import runtime as r`。批处理需检查进度、异常、退出状态和最终产物。若 stdout 编码异常，可让脚本另写 UTF-8 日志。

仅用于新建的 mm 制扫描线场景示例。

```python
r.units.SystemType = r.Name('millimeters')
r.units.SystemScale = 1
r.units.DisplayType = r.Name('metric')
r.units.MetricType = r.Name('millimeters')
r.renderers.current = r.Default_Scanline_Renderer()
r.renderWidth = 1920
r.renderHeight = 1440
r.rendOutputFilename = ''
r.rendSaveFile = False
```

扫描线任务同时检查production/activeShade/medit渲染器及材质编辑器槽位，避免无意留下新版/Arnold依赖。只调整本场景需要的设置，不改用户全局环境。版本26000是2024，不能只凭文件名。

## 制作与出图的顺序

1. 从最新题目/参考确定产品与部件清单，先做体块和尺寸。需要修订时从最终MAX加载，不重跑初版脚本覆盖修补。
2. 简单基础几何、基础顶点编辑和允许的修改器起形，保留可编辑堆栈。真空腔、槽口用实际几何。按产品写`Product`用户属性及命名/图层，便于统计。
3. 设置相机、浅灰地面和简单灯光，先用 960×720 小图检查穿模、缺面、悬空、裁切和玻璃伪影。
4. 结构关键量用bounds、基面/修改器参数和对向射线核对。存最终源、重开同一源，检查材质/版本，再输出1920×1440正式PNG。
5. 查每张实际成图，按要求做Archive/总ZIP及总览。CRC与包内源字节一致检查。过程不混进正式包。只有本机2024确实重开渲染才能声称2024实测。

## 造型配方

### 模块沙发、软垫与地毯

- 每模块从分段Box编辑：顶面条带Extrude出靠背/扶手，成为一件框体。坐垫另建，方便控制每产品最多8件。D1共3框体+3坐垫，6件。这是本次约束方案，若新题要求靠背单独节点，应重新分配件数。
- 软垫/脚凳/抱枕：Box→Chamfer（本次软垫约13–45mm，3段）→TurboSmooth 1级，按需要少量顶点调整或软选择。尺寸与鼓起程度随题目，不能把所有对象套同一倒角。无缝线、拉扣及软包细褶。
- 地毯：低分段Plane，逐顶点低幅起伏，再薄Shell。本次幅度约1mm、厚2mm。不使用Cloth。接地时检查软垫收缩、框体下沿、地毯厚度，不能只看建模参数。
- 圆桌：薄Cylinder+三根细Cylinder。脚凳保留少量木底体现材质种类。立灯底、杆、圆台罩三件。只加题目需要的产品。

### 8–12切面的折纸椅

直接创建原生多边形基面，避免三角mesh转换后残留共面分割。以下为创建方式，点和面取自当前参考设计（点索引输入为0起始，Max为1起始）：

```python
o = r.Box(name='FoldedShell')
r.convertToPoly(o)
r.polyop.deleteFaces(o, r.Name('all'), delIsoVerts=True)
r.polyop.collapseDeadStructs(o)
for xyz in vertices:
    r.polyop.createVert(o, r.Point3(*xyz))
for face in faces:
    r.polyop.createPolygon(o, r.Array(*[i + 1 for i in face]))
assert r.polyop.getNumFaces(o.baseObject) == len(faces)
r.polyop.setFaceSmoothGroup(o, r.Name('all'), 0)
r.addModifier(o, r.Shell(innerAmount=8, outerAmount=0))
r.addModifier(o, r.Chamfer(amount=1, segments=1, smooth=False,
                           useminangle=True, minangle=2))
```

本次10面=座面四边形+靠背四边形+左右各4片三角面，Shell8mm。新题若有厚度指定则替换。壳体不加TurboSmooth。单独一块薄软垫允许1级细分。4条Cone缩放/定向为细锥腿，检查4个脚点着地和坐垫不穿侧壳。

### 上翻门与三个半开抽屉

- 本次布局为上方整幅翻门、下方3个上下排列抽屉、内部2块层板。不是参考图的左右分区。新题按实际要求分区，不沿用这个特定布局。
- 空柜体以Box减去向前贯通的Box。抽屉以Box实体、前板并集、内部方盒差集，保留真实侧壁/前壁/底。适当塌陷布尔结果再加常用Chamfer，不能用黑色平面假装空腔。
- 本次柜体1000×420×1200mm、板壁18mm，硬边Chamfer1.5mm。柜体、门、3抽屉、2层板、轴=8个几何件。不要把组头计入件数。
- 抽屉滑轨间隙为每侧2mm，面板配合间隙约0.3mm。抽屉名义深360mm，实际沿负Y移动180mm。用`o.pos=o.pos+r.Point3(0,-180,0)`并测量结果。无须绑定或复杂控制器。
- 翻门先建在局部原点，把顶边放z=0，门身向负z。一次赋旋转+轴心平移，避免改pivot后漂移。下面轴心/角度为本次示例：

```python
import math
# door为未加倒角、局部中心位于XY原点且底部z=0的Box，已convertToPoly
for i in range(1, r.polyop.getNumVerts(door) + 1):
    q = r.polyop.getVert(door, i)
    q.z -= door_height
    r.polyop.setVert(door, i, q)
a = math.radians(-100)
door.transform = r.Matrix3(r.Point3(1,0,0),
    r.Point3(0, math.cos(a), math.sin(a)),
    r.Point3(0, -math.sin(a), math.cos(a)),
    r.Point3(0, -219.3, 1199.7))
```

赋值后再Chamfer。水平轴与门顶边在同一位置。门角100°是这次展示角，不作为下次固定值。

## 材质、相机与灯光

- 同类家具默认Standard材质纯色，布低specularLevel/glossiness，木为浅棕纯色，金属用较高标准高光。不为追求写实加入织纹/磨损/缝线。
- 本次薄玻璃桌最终采用Standard：diffuse(175,190,183)、opacity16、specularLevel80、glossiness65、twoSided=False，`reflectionMap=r.Raytrace()`、`reflectionMapAmount=5`，玻璃节点`castShadows=False`。只是一种透明+少量反射近似，不能宣称真实折射。RaytraceMaterial在旧瓶子有效，在这张圆桌产生黑影与闪斑。先试图再选择，勿反复套瓶子参数。
- `camera.fov`直接传角度，如43，别先转弧度。D1三点光、3/4俯视。D2低3/4一盏硬主光，Skylight仅补环境。D3正面略侧约15°、略俯视看腔体。用产品实际轮廓校正构图。
- 灯影在`l.baseObject.castShadows`开启。软主光`Area_Shadows`，硬主光`RaytraceShadow`。过亮时调主/补光，白模用3档中性浅灰，不用有色材质区分零件。
- Scanline环境阴影用Skylight+`r.SceneRadiosity.radiosity=r.Light_Tracer()`，本次最终`rays=96`、`bounces=0`、`ray_bias=.15`，Skylight`rays_per_sample=48`。此为家具mm尺度的已用参数，不把旧小包装的偏移量机械照搬。

## 实际验收与打包

- 版本：同时记录`maxVersion()`和`getMAXFileVersionData(path)`。D系列为`[26000,26000]`。系统/显示mm、scale1、Scanline、1920×1440。
- 数量：按Product属性统计几何节点。`snapshotAsMesh(o).numfaces`统计最终三角面，含背景地面。新题明确上限时按它验收。开放边检查在副本convertToPoly后`polyop.getOpenEdges(copy).numberSet`，背景Plane排除，随后删除副本。
- 对向`intersectRay`测壁厚，测量时使用删修改器的副本，以便分开名义板厚与倒角。核对18mm壁、每侧2mm净隙、各前板z区间差0.3mm。仅写UserProp不是测量证据。
- 依赖：查`getClassInstances(Bitmaptexture)`、场景材质/灯类及隐藏源，不能只查可见对象。纯色无外部位图时不用生造贴图文件夹。
- 保存相机到视口、清选择、清空历史输出路径并保存，再重开正式源渲染。既检查1920×1440像素，也逐张看实际轮廓、透明、投影、接触、面缺失和抽屉姿态。
- 按需制作 Max 原生 Archive 或普通总 ZIP。重核包内 MAX 的版本、资源路径和字节一致性。过程文件不要一同交付。
- 总览只拼接真实成图。标题与图片之间留出空隙，最后查看总览本身。

## 鼓凳、桌面套装与镂空烛台

以下是后续作业示例。先抄取本题的工具限制、分件规则、面数口径和出图要求。区分单个部件、整组产品和整个场景。不要把 8 件、8 万面或特定尺寸套给其他项目。保留可编辑修改器并按求值结果核对面数。

- 五腿鼓凳用 Lathe 做凳面和托泥，Spline + Sweep 做三弯腿与卷草。围绕中心按 360° / 腿数排布，五条腿为 72°。核对脚底齐平、榫接、总高与各圈外径。此单要求无材质并要两张渲染，用显示色与灯光出白灰效果，再看俯视结构。只要模型时不附加摄影棚。
- 复古套装先列五件轮廓，再放收音机、笔筒、斜面便签座、圆托盘和带支撑的相框。重复孔阵列要核对分件数和总面数，按题意合并同类装饰。胶囊冰箱先查半球到筒身的切向连续，再做门缝、横槽、顶控凹陷和四脚。圆滑高光下复查接缝。
- 镂空烛台用两条宽带在上下端汇合，保留两侧水滴形开口。实例参数为 32 段、Twist 110°、一次 TurboSmooth、向内 Shell 3 mm，最后处理硬边与斜口。旋转试图找能同时看清腰线和镂空的角度。检查孔边是否粘连、内壁穿插和暗部死黑。
- 同批投影需一致时，锁定画面中主光方向与相机关系，接影平面用哑光。作业 5 的主光在右上约 40°，内置 Area Shadows 的 blur 在 4–6 范围内调，辅光不投第二道影，Skylight 补接触阴影。按模型尺度调整光源面积和 bias。用无环境补光的小图判断暗斑来源，再检查每件脚下接触、阴影方向与高光。输出一件一图还是多角度以本题为准。
