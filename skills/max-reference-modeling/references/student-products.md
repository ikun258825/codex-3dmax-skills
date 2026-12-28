# 产品与包装基础练习

以下示例侧重简单造型、少量装饰和基础灯光。部件结构、精细程度和允许的操作以项目要求为准。禁用布料模拟时不用 Cloth。家具练习参见[基础家具](student-furniture-2024.md)。

示例使用 mm，主要在 3ds Max 内建模。布艺灯罩、手冲壶、冷萃瓶、螺旋瓶与易拉罐可查[产品 B 组](student-products-b1-b5.md)。

需要在无 Arnold 的 Max 2024 打开时，可用 Default Scanline Renderer、Standardmaterial、RaytraceMaterial、Omnilight、Skylight 和必要的 Light Tracer，检查隐藏渲染器引用。见[便携渲染](max2024-portable-render.md)。

按要求提供 MAX、成图或归档。过程文件与交付目录分开管理。

## 布包礼盒

- 示例盒120×110×80mm，底离地3mm。方布264mm、48×48分段。轻微初始起伏打破对称。参数按新题目调整，不当作固定产品尺寸。
- Cloth共同选择添加，布类型2，盒体和地面碰撞类型1。具体API见[student-max-pitfalls.md](student-max-pitfalls.md)。
- Cotton本次参数：bend25、stretch75、shear225、density0.01、thickness0.2、repulsion1、damping0.01、airres0.02、dynFric0.1、staticFric0.5、selfFric0.1、compress75、depth2、offset1。来自安装的Cotton.sti。不同版本核对预设。手填参数不声称是UI加载预设。
- 示例模拟0–38帧，subsample2、timestep0.01、Cloth.scale1。与mm系统单位分别核对，修改尺寸后检查落布速度和碰撞间隙。
- 原始Cloth隐藏保留。最终副本用模拟帧snapshotAsMesh固定形态，然后Shell内0.2＋外1.5＝1.7mm，再TurboSmooth1级，防止重开回平面。
- 两条独立宽布条手调大尾带和简单环耳。若用独立结心部件，如实注明。少而大的折痕、双面标准材质、轻微织纹Bump、暖侧逆光与补光，不做商业微皱。

## 香水瓶

- 示例60×36mm圆角方瓶，总高约110mm。环形剖面/Box细分＋真实3mm玻璃Shell，无内部液体。
- 肩部真实Loft并保留源。去端盖再Shell，核对肩身边环与颈部接合。重建清理皮肤时准确说明最终表面与原始Loft源的区别，不能只放隐藏Loft就声称可见对象完全由它生成。
- 扫描线玻璃优先RaytraceMaterial：此版本拼写`Transparecy`，透明色约(245,249,247)、Transparency_Color_On=True、IOR1.5、低反射色、高光95、glossiness75。Standard低opacity叠高折射曾出浑浊白块，先试图。
- 盖内Helix＋Sweep，示例半径9.2、高5、2圈。缩小截面至约0.35mm，不能缩小整条Helix代替。所有硬边2–3段倒角，基础金属高光。
- 一盏主光＋白反光板、纯背景，盖取下放旁属于同一产品组件，不加其他道具。

## 东方茶礼七件

- 天地盖礼盒（盖和底为一件）、两茶罐、茶则、纸浆内衬、手提袋、封签。主体/辅体/配件/环境四层，可另设隐藏过程层。
- 纸米色＋少量灰绿标签＋简单金属盖，提手用布材质和轻微程序Bump。茶罐Lathe。袋为圆角矩形Loft删上盖＋Shell1mm，另保留可编辑源。
- 内衬按罐外轮廓布尔开两槽，检查正负、槽底和可见性。盖简单立靠后方，别遮住所有内衬。约30°俯视，高低错落不排直线，台面和简洁背景。

## 异形香薰机

- 示例约100×85×130mm，64边环逐层缩放、上部偏心，曲率略卡通。下壳z39，上壳39.5形成0.5mm分模线。
- 非对称半透明出口、金属环、按键、防滑圈。实际布尔源隐藏保留，可见出口清理成规整边环。硬边2段倒角。
- 白哑塑料、基础金属高光，可不做雾。低3/4视角仍看清开口，地面足够大避免画面露出台面边。

## 抽屉双腔白模

- 示例180×120×65mm，所有板壁2mm，抽屉前移58mm。外框、内抽屉、滑轨槽、双腔内托独立几何，轨槽靠真实间隙。
- 2段倒角，3–4档中性浅灰，无颜色或贴图。半抽构图清楚表现结构。
- Scanline＋Skylight＋Light Tracer零反弹：`SceneRadiosity.radiosity=Light_Tracer()`，rays64、bounces0、ray_Bias0.05为本次参数。交付保留高级照明设置，用环境遮蔽表达接触阴影，不放Arnold AO。
