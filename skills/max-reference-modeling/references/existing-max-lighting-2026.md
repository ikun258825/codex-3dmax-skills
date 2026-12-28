# 已有 MAX 的打光与默认渲染视图

适用于已有场景的灯光、投影、机位和材质调整。先核实版本与允许的修改范围。新建产品先看对应建模参考。

## 原色与 V-Ray 保留的适用范围

先区分只打光、指定白模、允许免插件近似与按参考图改材质。保留 V-Ray 和改用原生材质需按实际要求选择。

- 灰背景、左上前方柔和主光、适度补光、完整轮廓、清晰落地阴影。先小图检查再正式图。
- 无材质对象保留原 wirecolor，不为追求灰白而批量覆盖。已有 V-Ray 材质应保留，不能为了省去插件授权就转换扫描线。
- 保留模型、修改器、建模源及可编辑性。备份源文件并核对 SHA256，另存打光场景。
- 原始备份、过程脚本、预览和测试文件放在最终交付目录外。

## 源场景审计与构图

1. 用 `loadMaxFile(..., quiet=True, useFileUnits=True)` 载入，保留文件的系统单位和比例。
2. 记录原节点名称、class/baseObject、修改器顺序、变换、世界包围盒、snapshot网格顶点/面数、wirecolor、材质树和bitmap依赖。`snapshotAsMesh` 对 Targetobject 可返回 None。不要直接读numverts。
3. 空样条边界可能达到 ±1e30，保留源节点但排除构图。
4. `snapshotAsMesh` 和 `getVert` 在本单茶杯得到世界坐标。再乘 objectTransform 会二次变换。抽样与 `nodeGetBoundingBox(n,Matrix3(1))` 对齐确认坐标系，不能假设局部坐标。
5. 若远处顶点构成孤立三角面，所有顶点都被引用也会出现异常边界。按面连接性、空间分布和预览定位。保留原网格，构图以有效主体为准。
6. 茶具按完整组件组平移构图，杯体/把手、茶壶盖/壶嘴/把手同步移动。记录平移量，检查源网格/修改器/材质仍一致。不要让杯体悬空或被地面切掉。
7. 区分模型材质与辅助地面或参考板。先追溯缺图引用，确认依赖属于可替换的辅助对象后再处理。实际产品用到的材质要找回资源。

## 原生扫描线灯光起点（仅无模型材质场景）

以下是无材质静物的布光起点。数值根据实际尺寸和小图调整。

- `ColorPipelineMgr.mode=#gamma`，灰背景178，ambient16，地面Standard diffuse150/specular0，`force2Side=True`。
- 令size为有效模型包围盒最大边长。地面宽长200×size，Z低于模型底约0.001×size。
- FreeCamera FOV **36度**，距离约2.65×size。脚本API这里用36，不传弧度。
- 朝向矩阵：`z=normalize(pos-target)`，`x=normalize(cross([0,0,1],z))`，`y=cross(z,x)`，`matrix3(x,y,z,pos)`。
- 主光Omni倍率0.78，位于屏幕左前上。Area_Shadows宽长0.28×size。fill0.22、back0.16且不投影。Skylight0.18投影。
- 阴影属性在 `light.baseObject.castShadows`，并设 `useGlobalShadowSettings=False`。直接猜节点同名属性会失败。
- 预览LightTracer rays128、bounces0、sky48。正式rays192、sky64、AreaShadow pass1=4/pass2=10、bias0.015。
- 椅子面朝反向，须看正反小图后选相机。此单正面方向约[-1.1,1.75,.95]，其他三物使用[1.1,-1.75,.95]附近。不要仅套统一相机。

清理仅针对未使用的材质编辑器槽、旧渲染器和隐藏RenderEnvironment引用。必要时经 `refs.dependents/getNumRefs/getReference/replaceReference` 精确替换。先确认模型不使用它。`saveNodes`在缺插件环境曾卡成32KB `.sv$`，加载源场景原地配置后saveMaxFile成功。不要把`.sv$`当交付文件。

## V-Ray 授权与输出检查

- 核对插件支持的 Max 年份、安装来源和签名。在目标版本中确认渲染器可用，再做小图测试。许可证不会随 MAX 或 ZIP 一起交付。
- **-91** “There are no active user details”：Chaos Unified Login未登录。让用户在本机登录。
- **-98** “There are no available licenses of this type”：登录已成功但账号没有适用许可证。让用户开通官方试用或现有授权。不能反复要求重新登录解决这个错误。
- 即使渲染返回 bitmap，也应检查输出文件时间、尺寸、实际内容和日志。多个进程不要共用同一个渲染日志。
- PowerShell处理V-Ray属性JSON用`ConvertFrom-Json -AsHashtable`，因为渲染器有空名称属性，普通转换会失败。

## V-Ray 打光与材质保留

物体显示色与实际材质可能不同。若 `Advanced_Lighting_Override` 包裹 `VRayMtl`，检查内部通道与共享关系，避免把黑色线框当作黑色材质。

下面用最大边长约 85 个场景单位的茶具、FreeCamera、Gamma 模式和手动曝光举例。

- 三个VRayLight矩形，`type=0`、`invisible=True`、`castShadows=True`、白光、用相机同样矩阵瞄准target。
- 最终主光size0/size1=34，倍率15.4。fill size约63.75、倍率2.1。back size约42.5、倍率2.8。环境GI灰210/倍率0.175。
- 初始较大的面光加高fill使地面过白、阴影太弱。缩小主光、减少fill/back/环境，再按预览整体提高照度，得到灰地面和柔和方向阴影。调整灯光，不改模型材质。
- `gi_on=True`，primary2/secondary3，lightcache_subdivs500。progressive sampler3，正式maxSamples256、noise_threshold0.008、max_render_time0。小图先48samples/0.025或128/0.012检查。无时间上限的正式出图以实际收敛和视觉检查为准。
- `output_getsetsfrommax=True`，output_saveFile/output_saveRawFile=False。Max `renderWidth=1600/renderHeight=1200`，`rendSaveFile=False/rendOutputFilename=''`，通过render(outputfile=...,outputSize=...)输出。交付工程不绑定作者电脑绝对保存路径。

光源面积、物体尺度和曝光都会影响亮度，先看小图再决定最终参数。

## 保存、验证、打包

- 正式工程saveMaxFile后reset/reopen，核对目标版本、缺插件0、节点/网格/修改器/颜色/变换、材质树和外部资源，使用该重开场景输出正式图。
- 正式PNG实测为RGBA，转JPG先 `convert('RGB')`，Pillow quality96/subsampling0。只做格式转换，不用后期重画光影。
- 依据需求核对每张成图尺寸和颜色，制作总览时留出标签与边距。
- ZIP CRC检查，解压后核对文件SHA256，**从包内工程**在目标Max版本重开并低分辨率复渲染，检查材质与模型完整。记录实际软件环境、渲染器和依赖。不能把文件名或仅本机加载视作跨机器无插件可用。

## 指定相机正常，客户按 F9 看不见投影

杯子旧工程已有灯光和阴影。客户画面里杯口几乎是直线，地面只剩一条窄边。只用 `render(camera=...)` 会绕过客户的默认渲染视图，漏掉这个问题。

1. 先用 `scripts/inspect_view.ms` 读取当前相机、活动视口 ID、`rendUseActiveView`、`rendViewID` 与生产渲染器。用 `renderViewport` 对照客户截图、指定相机试渲、重开后的默认出图。先看宽高比和时间输出范围，避免误渲整段。视角一致仍无阴影时再查接影面、灯光投影、排除列表、曝光、偏移量与光照方向。
2. 确认需要固定相机时，在交付副本中把**专用视口**切到目标相机，记录该视口的 ID 并关闭随活动视图渲染。以下是 pymxs 的设置片段，`camera` 为预先核对的相机节点，`r` 为 runtime。

```python
r.viewport.setCamera(camera)
assert r.viewport.getCamera() == camera
r.rendViewID = r.viewport.activeViewportId
r.rendUseActiveView = False
```

3. 另存并重开。在有界面环境中分别测试直接 F9、激活**另一个**前视口后 F9，两张都应保留指定机位、杯口椭圆和地面投影。锁的是视口，若把原来锁定的相机视口切成前视图，要先切回相机。在 F10 的“要渲染的视图”检查所选视口及锁定。批处理测试要注明未按界面 F9。
4. 机位正确后再按需调整主辅光比、受光层次与落地阴影。先试小图，再按正式尺寸检查暗部、高光和接触点。将客户能直接操作的步骤与制作日志分开。

## 不装 V-Ray 或只修材质

- 若要求保留 V-Ray，按上文检查实际授权和渲染，不凭登录状态判断。若同意不用 V-Ray，在副本记录原有颜色、位图和分件，用兼容材质近似。说明丢失的程序反射或其他专属效果。对照源场景核对模型、修改器和分组，查隐藏引用后再验证免插件环境。
- 同批模型可能分别要求白模、保留原色或重新摆拍。逐件列出材质与构图。保留旧背景板时将其放在隐藏层。
- 回传模型只改材质，先比较是否与上次交付同一版。锁定相机、灯光和布局。单体暖木纹在凳面顺板面、凳腿沿长轴。异形蓝金属靠高光宽度和反射塑造曲面。套装按部件或面 ID 分开粉瓷与暖金把手、圆钮和勺子。检查木纹拉伸、凹凸尺度、金属反光与同名贴图冲突。用同机位对照旧版，再从解压目录复渲。
