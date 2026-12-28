# 在其他电脑打开并渲染 Max 2024 场景

适用于收件方未安装 Arnold、缺渲染器或出现贴图丢失的情况。保留几何、修改器和必要的材质效果。

## 先区分四种验证

| 验证 | 能证明什么 | 仍不能证明什么 |
| --- | --- | --- |
| 2027另存2024、回2027重开 | 保存版本与高版本读取正常 | 2024运行、缺插件环境可用 |
| 原生2024，机器装有Arnold | 目标Max版本能读取和渲染 | 收件方未装Arnold时能用 |
| 原生2024且实际无Arnold类 | 目标版本与该插件缺失环境通过 | 贴图没依赖制作机搜索路径 |
| 最终包异地解压，2024无Arnold普通打开并试渲染 | 包内工程、资源及该测试环境可用 | 客户机器已实际成功 |

交付时说明实际验证的层级。静默载入、隐藏警告或自动移除缺失资源都无法证明工程完整。

## 原生版本与基础配方

按实际安装目录定位 `3dsmax.exe` 与 `3dsmaxbatch.exe`，核对可执行文件版本和 `maxVersion()`。Max 2024 通常对应主版本号 26。

`getMAXFileVersionData`：`[26000,29000]`表示2027写出的2024文件。`[26000,26000]`为原生2024保存。第一项是文件保存版本，文件名不算证据。2027直接另存2018不受支持。

同类学生渲染配方优先用Max内置类：

- `Default_Scanline_Renderer`：production、activeShade、medit及current全部明确设置，且仍要查下面的隐藏引用。
- 布：`Standardmaterial`，本案`shaderType=7`为Translucent、`twoSided=True`，织纹接Bump。金属本案`shaderType=0`为各向异性，配低量Raytrace反射和拉丝Bump。索引为本机2024实测，其他版本先核对shader名。
- 玻璃/咖啡：`RaytraceMaterial`，接口拼写是`Transparecy`，配`Transparency_Color_On`、`Index_of_Refraction`。玻璃IOR约1.5，咖啡约1.335。先看小图控制叠层反射/透明，不把参数表当最终效果。
- 灯：Omnilight＋Area_Shadows、Skylight。白模AO用`SceneRadiosity.radiosity=Light_Tracer()`、零反弹。灯的投影参数问题查[通用踩坑](student-max-pitfalls.md)。
- 新版Chamfer降版可`SetVersion(#Ver2024)`。未知新特性需替换或在目标本体测试。改兼容依赖时比较模型签名/bounds/试图，不为“兼容”把所有材质删除或换ART。
- 交付相机本案为`Camera_Final`，分辨率1920×1440、像素比1。关闭无效自动输出并清空制作机`rendOutputFilename`，让客户F9可直接渲染。

遍历可见物体之外的隐藏源、材质编辑器、环境、效果与贴图。完成材质/灯光转换之后，再排查渲染器残留。下方本机修复入口不负责转换任意Arnold材质。

## 隐藏Arnold：不能只看当前渲染器

本案四个可见renderer槽均是Scanline，仍存在1个Arnold实例。其直接dependent是`RenderEnvironment:(null)`，实测引用槽2。其他扫描线ref还见于1/3/13，**不能把槽2写成通用常量**。枚举实际dependents，只替换值确实等于目标实例的ref：

```maxscript
fn replaceRendererRefs old =
(
 local changes = 0
 for dep in refs.dependents old do
 (
  for i = 1 to refs.getNumRefs dep do
   if refs.getReference dep i == old do
   (
    refs.replaceReference dep i (Default_Scanline_Renderer())
    changes += 1
   )
 )
 changes
)
```

有Arnold安装时查实际Arnold实例。无插件时同一序列化引用成为`Missing_Renderer`。本案可分别对`getClassInstances Missing_Renderer`及已注册Arnold renderer类调用同样修复。先确认它确为无用的旧渲染器引用，不批量删除未知缺失物体、材质或控制器。

渲染器超类是**`RendererClass`**，不是`renderer`。旧版审计用错超类并吞异常，错误报告空字典。另一审计把不适用的`r.classID(cls)`混在计数中也会漏掉全部结果。先独立统计实例，再读取可选metadata。记录检查失败，不能将异常写成零依赖。类不存在与已注册类实例为零也分别记录。

**保存→reset→重新打开后再判定。** 故障正控实测：替换后`Missing_Renderer`立即归零，但`SceneMissingPlugIns`仍为1、缺失名仍Arnold。存盘重开才全部清零。仅调用gc或看实时实例数不足以验收。

正常载入测试保持：

```python
r.SceneConverter.OpenWhenNeededOnFileOpen = True
r.SceneConverter.AutoRemoveMissingLegacyAssets = False
assert r.loadMaxFile(str(scene), quiet=False, useFileUnits=True)
assert r.SceneMissingPlugIns.GetMissingPlugInCount() == 0
assert not list(r.SceneConverter.GetMissingLegacyAssetsName())
assert not list(r.getClassInstances(r.Missing_Renderer))
```

这些是验收断言，不自动处理仍缺的插件。有其他对象/材质类缺失时需要在有原插件的源环境转换，不能只清提示。

## 贴图搬家不能依赖制作机

例如纹理原先记录为 `maps/linen_weave.png`，先确认资源是否在 ZIP 中。将贴图与 MAX 放在同目录或保留相对目录，匹配实际引用。

- 新目录从**最终发送ZIP**解压，检查每个`mapPaths.getFullFilePath(tex.filename)`确实解析到该解压目录的对应文件，并比较资源字节。仅`is_file()`会被旧工作目录、全局贴图路径救活，产生假通过。
- `pathConfig.sessionPaths.add #map base`需要类型与路径两个参数，只影响当前会话，不能冒充场景自带永久资源。便携验收不用人为添加旧工程路径。
- 扁平化Archive前按basename核对有无同名异内容资源。碰撞时重命名并同步材质引用，不静默覆盖。资源在子目录的其他项目可保留正确相对结构，不强求所有新题都平铺。
- 客户本机救援可将资源复制到其`本机修复成品`，改为该机绝对路径后另存重开。它解决当前位置恢复，继续搬机器必须重定位/重新打包，不能叫通用便携绝对路径。
- 不靠删织纹、标签或所有材质解决缺图，也不在MAX里偷偷嵌入自动修复/压提示回调。显式外置脚本才让用户能看见修复动作。

## Archive与最终发送副本

Max2027的`archiveMaxFile`会重存包内MAX为2027，即使独立源是2024。原生2024也会重存MAX，可能改变其字节。本案采用：原生Archive收集资源并保留原包→用已验证的独立源字节替换包内唯一MAX→保留资源字节并更新`MAXFILES.TXT`→CRC、保存版本与SHA256检查→新目录解压重开/试渲染。

已有`scripts/finalize_archive.py`负责包内工程替换和CRC/字节检查，**不解析MAX版本**。源版本须先在Max验证。它通常保留Archive资源目录，不会自动把所有贴图平铺。需要平铺时在Max改引用后重存，并确认资源来自原生Archive收集结果。

修订名要明确，如`_2024_R4.max`。一个待发送目录只保留当前版本和所需资源/成图。按独立源→单项Archive→总ZIP（含嵌套ZIP）→桌面待发送副本核对实际字节，不能沿用早期JSON当证据。用户已授权替换时更新对应成品与桌面副本，历史备份留在制作记录。

读取OLE的`DllDirectory`、`ClassDirectory3`、`FileAssetMetaData3`可辅助找插件/资源名。ASCII/UTF16字符串搜索也是辅助。不得直接改MAX二进制，也不得因字符串没出现就称依赖已完全清除。

## 无 Arnold 环境验证

优先在现成的干净环境或独立测试机器上运行。不要移动已安装的插件或修改全局环境。先用 `RendererClass.classes` 验证测试环境，再普通打开、检查缺失项、重开、试渲染。没有对应环境就说明尚未验证的部分。
## 专用修复脚本示例

[assets/b1-b5-repair-entry.ms](../assets/b1-b5-repair-entry.ms) 演示特定资产的重新定位和渲染器引用处理。此仓库不含对应 MAX 或贴图，不能直接对其他工程运行。脚本会切换场景、复制位图和另存 MAX。先保存当前工作，在独立进程按下列条件适配。

入口可选打开B1–B5或修复已打开的对应场景，检查未保存工作。替换隐藏Arnold/Missing_Renderer引用、设Scanline、将资源复制到本机输出目录并重定位，按mm/最终相机/1920×1440另存。原MAX不覆盖，文件重名时加时间戳。存盘reset重开后查缺插件/缺图，写本机报告。入口不自动渲染，用户按F9。“脚本显示完成”不能冒充客户F9已成功。

使用条件如下。

- 仅用于已经转成Standard/Raytrace、几何完好的本案五项，不能恢复未知缺失物体，也不把任意Arnold材质转换成扫描线。
- `sources`、`labels`、`detectCurrent`的五个节点名、`Camera_Final`、界面按钮与1–5索引是本案固定配置。新题须一起修改并在目标Max验证。
- 模板修当前场景也可能先改内存再遇缺资源报错。先保存/备份当前工作。重复运行前查输出目录，不能把旧本机修复文件当最新输入。
- 脚本的最后一步是quiet重开以检查保存结果。独立的**交付验收仍须quiet=False普通打开**。这个救援入口不能取代正常可开的最终MAX与完整资源。
