# 旧版兼容与纯模型交付

## 选择路径

1. 需要2024打开并渲染的成品：按[2024便携渲染](max2024-portable-render.md)处理材质、灯光、隐藏引用和资源，保留模型及建模源。不按下文剥离成纯网格。
2. 普通白模保留建模源、修改器、分组与既有可编辑性，按要求省去贴图和渲染。仅在明确需要兼容旧版且接受静态重建时，才从副本提取最终网格、名称、类别和法线，清理隐藏引用。若还要求修改器历史、绑定、实例或 UV，先核对迁移方式能否保留。
3. 纯模型无合适旧版/无法再转换：交付模型重建脚本包。它不加载任何新版 `.max`，由目标机器创建旧版原生对象。

Max 2027 实测 `saveAsVersion:2018` 报“不支持的 Max 文件版本”，2024 可保存。不能承诺任意跨年另存，不伪装文件版本。传统逐级路径可为 2024→2021→2018，但不要在没有相应合法安装时反复要求用户装旧版。脚本重建是本案例最终选择。

## 纯模型提取

在源场景用 `snapshotAsMesh n` 提取最终世界空间三角网格。在新场景用 `n=mesh name:...; n.mesh=meshData` 建立对象，默认 identity 变换。该调用在本案例保留了最终顶点、拓扑、角点法线和外形。不要再乘源 objectTransform。

分别保存源名称、类别。新对象 `material=undefined`，灰白 wirecolor，无修改器。按类别重建分组。不要强制转 Editable Poly 来“优化”已验证的法线。对动画、蒙皮、实例化、复杂 UV 等任务，该纯静态网格方法会丢参数，必须按任务需求选择，不把它当通用无损场景转换。

`resetMaxFile #noPrompt` 仍会带入当前软件的现代默认对象。仅删除模型材质不够，还需处理下面引用。

## 隐藏依赖清理（在备份/新文件中做）

- 将 `renderers.production`、`activeShade` 和 `medit` 都改为 `Default_Scanline_Renderer()`。只改生产渲染器仍可能留下 Arnold Denoiser 引用。
- 24 个材质编辑器槽全部赋 `standardMaterial`。本案例还有第 26 个隐藏引用：`getClassInstances OpenPBR_Material` 返回一个实例，其 dependents 包含 Material Editor 与 rootScene。单用 `replaceInstances` 没清掉。
- 对该 OpenPBR 实例的 `refs.dependents`，遍历 `1..refs.getNumRefs dep`，只对 `refs.getReference dep i == instance` 的引用用 `refs.replaceReference dep i (standardMaterial ...)` 替换。不要删不明的其他引用。条件化检查该类是否存在。不要在 2018 执行引用 OpenPBR 的清理代码。
- `sme.gup / SMEAttr / 超类 0x1160` 是本次最后一个残留。位于 TrackviewNode:SME。普通节点 custom attributes 数量为 0 也不能说明它不存在。已验证的清理：

```maxscript
for a in getClassInstances SMEAttr do (
 for dep in refs.dependents a do deleteTrackViewNode trackViewNodes dep
)
```

仅纯模型交付且已备份时删除这个编辑器布局数据，不对需要保留 Slate 图的场景盲删。

- 纯模型文件可移除不使用的 scene custom attribute definitions：`for def in custAttributes.getSceneDefs() do try(custAttributes.deleteDef def)catch()`。有业务属性、rig 或参数链接的场景不能无差别删。
- 清空环境贴图、特效、外部贴图和参考平面，取消无效渲染保存路径。
- 重载文件后插件启动可能注册一批 attribute definitions。它们不等于文件里真有实例/依赖。不要把启动时的全局类注册列表误当清理失败。
- 可对保存文件做 ASCII/UTF16 字符串检查，辅助搜索 `sme.gup`、`OpenPBR`、`Arnold`、`Denoiser`、`Weighted`、`USD`。这是辅助证据，不能证明 2018 一定能打开。禁止通过二进制改名、删字节“清理”MAX 文件。

## 模型重建脚本包

先确认是否已有独立建模脚本。自带全部几何构建逻辑的脚本可以单发，配套说明按实际依赖编写。多轮改稿的静态成品优先从最终 MAX 导出，避免遗漏局部改动。导出前检查对象名唯一，按用户需要设置 Category 属性。若图层即类别，可在工作副本对选定模型执行 `for o in nodes do setUserProp o "Category" o.layer.name`。无类别时默认归入 Model。

交付时把加载器、BIN 和用户要求的实际预览及中文说明放在一起。可将加载器改名 RUN_IN_MAX_2018.ms。说明写明完整解压、同目录、空场景、脚本菜单运行、另存与重开，提示视口和黑线预览的差别。压缩后解压到新目录运行包内脚本，核对分组数和依赖。

1. 在源场景加载 `scripts/export_model_data.ms`，明确选择模型节点，调用 `exportLegacyModelData nodes outputPath`，输出名为 `model_geometry.bin`。
若调用写在同一段编译的脚本/括号块中，必须在 `fileIn` 之前先声明 `global exportLegacyModelData, verifyModelRoundtrip`，否则调用处可能把外部函数解析为未定义的局部变量。本次通用化测试发现并修复了这个作用域问题。
2. 与 `scripts/RUN_MODEL_IMPORT.ms` 一起复制进交付目录。修改数据文件名必须同步 loader。脚本不带本机绝对路径。
3. 导出的数据包括节点名/类别、世界空间顶点、三角面、平滑组、边可见性、每面三角点法线，不含场景对象和插件类序列化。
4. loader 要求空场景，按 mm 建普通 mesh。关闭重绘后逐对象比较基础网格和导出数据的角点法线。任一差值长度超过 0.00001 才对该对象用 Edit Normals 恢复角点法线，随后 `collapseStack`，最终仍无修改器。`GetNumNormals` 为 0 时需要选中节点、进入 modify、`modPanel.setCurrentObject` 并 `snapshotAsMesh` 强制求值。本案例仅 addModifier 后直接读取会返回 0。
5. 用户解压整个文件夹，在 Max 2018“脚本 → 运行脚本”执行，等待导入完成，另存 `.max`，关闭重开确认。不能在高版本运行后把其保存文件称为 2018 原生文件。
6. 非空场景拒绝导入，避免误改客户原场景。导入脚本不自动保存/覆盖客户文件。失败移除本次新建对象并报告错误。
7. 运行一次完整重建，保存测试场景，再通过 `verifyModelRoundtrip` 检查顶点误差不超过 0.001 mm、面索引/平滑组/边可见性一致、角点法线误差在 float 容差内。测试场景保留在工作目录，不作为“2018 已验证文件”交付。

本方法的证明范围：可以证明数据往返重建一致、使用的功能在 2018 已存在。没有 2018 本体运行就不能承诺客户无任何提示或行为差异，更不能保证第三方转换器输出。给出简短、明确的验证限制，不重复用长篇版本解释打断已授权工作。

重建后可以继续修改：普通 Editable Mesh 支持顶点/边/面编辑，必要时另存后转换 Editable Poly。它保留最终外形，不恢复原始样条、布尔和参数化修改器历史。只交付模型时不需要 Arnold。后续若要求白模黑线渲染，再在目标 Max 内另配 Scanline 与 Ink ’n Paint。
