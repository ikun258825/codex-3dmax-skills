# 常见 Max 操作与故障排查

## 执行与中断

隐藏渲染器修复与贴图检查见[2024 便携渲染](max2024-portable-render.md)。

在实际目标版本中启动 `3dsmaxbatch.exe`，用法见[家具参考](student-furniture-2024.md)。批处理和图形界面的授权及输出结果可能不同，请核对成图。

中断后先看日志、已完成标记和实际产物，防止重复运行覆盖已完成的修订。不要向不明进程发送命令。查看客户反馈时先对照实际软件窗口、版本与当前场景。

## 下标、平滑和坐标

- pymxs `node.modifiers[0]`是第一项。MAXScript字符串`.modifiers[1]`第一项。polyop点/面等Max函数仍用自身1起始编号，不统一猜下标。
- `polyop.autoSmooth(o,#all,45)`报参数个数错误。简单连续表面可`polyop.setFaceSmoothGroup(o,#all,1)`。硬边仍须独立处理，别全部一个平滑组。
- 此环境无`viewport.zoomExtents`，可`max zoomext all`。确定相机通常更稳。相机z=normalize(pos-target)、x=normalize(cross(up,z))、y=cross(z,x)。视线与up平行时换up轴。
- Cylinder旋转后再设最终世界pos。喷口标记曾因旋转/位置组合飘在瓶外。
- Chamfer可`SetVersion(#Ver2024)`。不要使用仅新版本有的几何特性并假定另存能修复。

## 原生2024家具实测坑点

- **相机FOV是度数。** pymxs直接设`camera.fov=43`。先转弧度会让画面严重放大/裁切。三角函数和手组Matrix3仍用Python弧度，二者不要混淆。
- **阴影开关在灯的baseObject。** `light.baseObject.castShadows=True`、`light.baseObject.useGlobalShadowSettings=False`，再设`light.baseObject.shadowGenerator`。只改同名节点属性曾未得到预期投影。试图确认落地阴影。补光可以按需要关阴影。
- **Point3分量原位赋值未可靠写回节点。** `drawer.pos.y -= 180`这次没有真的移动抽屉。改为`drawer.pos = drawer.pos + r.Point3(0,-180,0)`，重开后核对bounds/射线距离。不能只依赖`Travel_mm`自定义属性宣称已半开。
- **门轴心与旋转顺序。** 已放置门再改pivot并赋EulerAngles曾使门漂移。简单翻门从局部原点建起、顶边位于z=0，其他顶点向负z。用含旋转和最终轴心平移的Matrix3一次赋值。检查角度、世界bounds、转轴与门的连接，见家具参考示例。
- **命名“10切面”不等于10个多边形。** 先建三角mesh再convertToPoly仍留下12个基面，原来的去共面边尝试未成功。最终从空Editable Poly逐点`createVert`、按轮廓`createPolygon`成功创建10个原生面。检查`polyop.getNumFaces(node.baseObject)`。折面壳平滑组0、Shell后1mm单段Chamfer，壳体不加TurboSmooth。
- **玻璃方案按形体选。** 旧香水瓶的RaytraceMaterial配方不必强用于薄圆桌。这次圆桌用它曾有黑影、折射闪斑，关投影仍不理想。最终Standard材质opacity16%、Raytrace反射量5%、玻璃节点castShadows=False，12mm实体厚度。先试图再提高效果，如实称“简化透明玻璃”，不声称真实折射。
- **白模缝隙要有几何数据。** 0.3mm面板配合与每侧2mm滑轨间隙是不同位置，不能混为一个值。布尔后在去修改器副本上对向射线测18mm壁厚，核对前板z区间、实际移动量。倒角会改变边缘外观，名义间隙与斜面亮边分别检查。
- **总数取最终求值三角面。** `snapshotAsMesh(node).numfaces`逐几何节点累加。同时统计产品节点件数，排除组头、灯光和相机。分别验证基面数、零开放边和最终三角面数，三者不能互相替代。可见软垫略收缩、家具底与地毯关系仍要看图，计数通过不代表无穿模/悬空。
- **保存后重开再出正式图。** 完成修补后存盘、重载同一文件，检查再渲染。早期build脚本、旧错误日志和试材质脚本不是最终状态。优先最终MAX和最后一轮验证JSON，不重复运行全部历史脚本。

## Cloth

只给布添加修改器再设盒体，或逐个addModifier，曾报“object is not part of simulation”。用同一选择集批量添加：

```python
cl = r.Cloth()
r.select(r.Array(cloth, box, ground))
r.setCommandPanelTaskMode(mode=r.Name('modify'))
r.modPanel.addModToSelection(cl)
r.modPanel.setCurrentObject(cl)
cl.clothOps.setObjectType(cloth, 2, True)
cl.clothOps.setObjectType(box, 1, True)
cl.clothOps.setObjectType(ground, 1, True)
```

对象类型反过来不一定报错，但布仍是平面。SIMULATED日志不是形态验证。检查点位bounds、界面对象类型和试图。接口是`cl.clothOps`，不是全局clothOps。

pymxs `setObjectProperty`传值曾报“Value must be INT, FLOAT or BOOL”。对受影响值可用MXS数值字面量：

```python
# 对自己生成的固定安全名称。任意文本须先作MXS字符串转义。
r.execute('(getNodeByName "ClothName").modifiers[1].clothOps.setObjectProperty '
          '(getNodeByName "ClothName") "bend" 25.0')
```

snapshotAsMesh前先移除Shell/TurboSmooth，否则厚度重复。模拟帧固定最终副本后再添加Shell＋TurboSmooth，源隐藏且renderable=False。重开文件会回到起始平面是本次实测问题，必须重新渲染验证。不要放大共享Cloth的碰撞地面，本次曾使共用模拟重新求值。另建独立渲染台面。

## Loft与Sweep

`Loft()`和`LoftObject()`均不可创建，不继续猜构造参数。已验证路径：选z0–120样条→创建/复合对象/放样→获取图形→点90×40圆角5矩形。保存真实模板，`mergeMaxFile(template,#("Loft001"),#select,quiet:true)`复制到任务。

保留隐藏可编辑源，再删盖/Shell/塌陷清理可见对象。轴心、非均匀缩放、Taper会令肩身错位，核对世界bounds与剖面环，清理的表面要准确说明其方法，不能隐藏Loft充数。

Sweep默认截面会大到变成巨型螺纹。改截面而非缩小整条Helix。本次`CurrentBuiltInShape=6`建立PipeObject，Python `sw.shapes[6]`取到该截面，设radius0.35、pipe_thickness0.12。这是当时探测结果，别把下标当所有版本通用常量。先查实际props。修改后检查盖内螺纹，不让其穿出盖壁。

## 扫描线与版本

```python
r.renderers.current = r.Default_Scanline_Renderer()
r.renderers.current.autoReflectLevels = 6
m = r.Standardmaterial()
m.diffuse = r.color(180,158,120)
m.twoSided = True
m.specularLevel = 15
m.glossiness = 10
l = r.Omnilight(pos=r.Point3(-150,-180,250))
l.multiplier = 1.0
l.shadowGenerator = r.Area_Shadows()
l.shadowGenerator.shadow_width = 40
l.shadowGenerator.shadow_length = 40
l.shadowGenerator.ray_Bias = .12
```

Light Tracer设置为`SceneRadiosity.radiosity=tracer`，不是不存在的radiosityOps。Scanline金属可用简单标准高光＋低量Raytrace反射。玻璃参见[产品配方](student-products.md)。换材质要遍历隐藏源和环境，不能只替换当前可见对象。交付不留Arnold_Light、PhysicalMaterial或ai_*贴图依赖，也不要把清理掉依赖等同目标版本实测。

`saveMaxFile(path,saveAsVersion=2024,quiet=True)`后检查`getMAXFileVersionData(path)[0]==26000`。结果`[26000,29000]`为2024保存、2027写入。2025是27000，2027是29000，不能仅改文件名。

**Archive陷阱：Max2027的archiveMaxFile重新保存包内MAX为2027，即使独立源已是2024。** 实测包内29000、独立源26000。先原生Archive收集资源，备份原包，再用技能`scripts/finalize_archive.py --source scene_2024.max --archive native.zip`替换唯一工程并更新清单。保留资源路径与字节，检查ZIP CRC、源一致。脚本不解析MAX版本，必须前置验证。如实说明这是Archive后处理。

最终重新打开源、渲染、检查每张图尺寸和构图、缺贴图零、包内工程字节一致。旧文件和渲染备份后替换，不把过程文件混进交付。没有实际2024程序就明确说明“2027另存2024并重开验证”，不可写“已在2024实测”。

## 客户反馈旧版打不开

版本不支持、插件缺失、资源找不到和文件损坏要分别处理。参见[2024 便携渲染](max2024-portable-render.md)。

截图中的旧文件名仅作线索，先核对实际被打开的文件及其路径。

若错误提示“文件保存版本号 29000，3ds Max 版本号 26000”，应先核实文件是否保存为高版本。不要关闭安全工具来排查版本错误。

`getMAXFileVersionData(path)` 的第一项是文件保存版本，第二项是写入软件版本。例如 `[26000,29000]` 表示由 2027 写出的 2024 格式文件。

按以下步骤排查。

1. 在独立Max进程检查当前独立MAX、单项Archive内解压MAX、总交付ZIP内解压MAX。总包若嵌套单项ZIP，也核对该嵌套包实际内容。记录来源路径、版本和SHA256，不只检查制作中间文件。先查现有进程归属，不借用其他任务的UI或命令桥。
2. 确认版本有误才在 Max 中另存正确版本。禁止重命名文件或修改二进制内容冒充转换。只有收件方的实际 MAX 或哈希才能确认双方文件是否相同。
3. 使用已核对的成品建立清晰的版本目录。只打包指定的工程、资源、成图与必要说明。
4. 对 ZIP 做 CRC 检查。异地解压，核对工程 SHA256 与已验证源文件一致，再在目标版本重开。场景或资源更改后还需试渲染。
5. 明确区分另存低版本、在目标版本实际打开和已在目标设备验证。若问题仍在，收集完整错误与文件指纹。

已有只读检查脚本时，按实际路径在 PowerShell 运行。

```powershell
& $batch $auditScript -v 1 -log $logPath
```

`-help`是该版本的帮助参数，`-?`不识别。PowerShell接收批处理日志时可能显示UTF16乱码，优先让脚本另写UTF8 JSON结果。进程成功退出也要检查结果文件和脚本异常，不能只看“Task Completed Successfully”。
