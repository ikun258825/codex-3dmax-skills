---
name: max-reference-modeling
description: 在 Windows 上按参考图制作或修改 3ds Max 家具、产品、建筑、室内、微缩场景与非功能性视觉动画。用于学生作业、白膜或白模黑线、旧 MAX 补建、圈注改稿、视口不显示材质、F9 投影、打光渲染、UV 展开与 PNG 烘焙、Substance 3D Painter（PT）分包与迁移、关键帧动画与压雪尾焰、手机 GLB、Max 版本兼容、Archive 和交付包复核。
---

# 3ds Max 参考图制作与交付

本技能仅适用于民用场景、产品及非功能性视觉模型与动画，不用于武器或攻击设备的工程设计、制造、测试或改进。

先读当前任务的最后一次确认、原图和已有成品，按下表只读相关资料。沿用已确认的方法，不让用户重述流程。遇到“怎么看动画”“FBX 是干啥的”这类问题，先回答操作或用途，不自动改工程。

## 开始前

1. 提取当单的版本、软件限制、尺寸和单位、参考视角、精细度、必做结构、修改范围、文件清单及保存位置。原图、AI 图、圈注、评分表和插件包分开看。有实质冲突时指出影响，按用户明确选择执行。给了评分表不等于要求多交视频。
2. 明确要求“先等确认”或“先发一张审图”时停在约定节点。已确认就从最近有效成果继续。明确取消时停止相关操作。“相同要求”只继承相关约束，移交给其他客户、覆盖同名文件或外发须看本次授权。未指定且能从工程判断的常规细节直接处理。
3. 确认源 MAX、渲染预览、系统单位和依赖。按要求选用对应版本的 Max，通过 `maxVersion()` 与 `getMAXFileVersionData` 区分运行版本和保存版本。可在独立 `3dsmaxbatch.exe` 进程中执行 MAXScript 或 pymxs。保留已有场景的比例与可编辑性。参考文档中的软件版本、尺寸和作业限制仅用于对应示例。
4. 按指示保留、另存或替换。局部改稿从最新核准成品继续，避免重跑早期脚本覆盖后续修改。要求不动原件时，在副本操作并核对源文件 SHA256、长度与修改时间。允许不保留原件时按指定路径交付，避免多塞备份。不要重置用户正在编辑的会话。另起批处理做切换、重开和破坏性测试。
5. 先对照轮廓、尺度和相机，再做结构、材质与动效。单图遮挡处按可见结构推断，说明推断范围。“粗糙、基础”用较少分件、较简单的倒角、褶皱和灯光实现，仍检查破面、穿插、悬空与资源丢失。写实任务另按参考材质与细节处理。

## 按任务选资料

| 需求或现象 | 阅读 |
|---|---|
| 参考图定标、硬表面、镂空、真槽、白模黑线、Max 批处理 | [建模与渲染](references/modeling-render.md) |
| 布包、香水、茶礼、香薰机、抽屉 | [产品 A 组](references/student-products.md) |
| 布艺灯罩、手冲壶、冷萃、螺旋瓶、易拉罐 | [产品 B 组](references/student-products-b1-b5.md) |
| 沙发、茶几、折面椅、翻门柜、组合静物、小冰箱、扭转镂空 | [学生家具与产品组合](references/student-furniture-2024.md) · [Max API 和故障](references/student-max-pitfalls.md) |
| 塔楼、寿司摊、微缩店铺、剖开小屋、主视图拟合、局部改稿 | [微缩场景与审图](references/miniature-revisions.md) |
| 原 MAX 续建、白模补件、截图缺边、材质赋了看不见 | [已有场景与视口](references/scene-handoff.md) |
| 灰底投影、已有 MAX 打光、F9 出图不对、只换材质、V-Ray | [打光与渲染视图](references/existing-max-lighting-2026.md) |
| 天光太阳光、双门柜、两份独立设计、Max 与 PT 分包、FBX、SPP 迁移 | [场景与 Painter](references/scene-painter.md) |
| 已有模型导出表面 PNG、补 UV、贴图错位、重新挂图 | [UV 与烘焙检查](references/uv-baking.md) |
| 旋翼、层级、跟拍、动画播放、压雪、尾焰、特效插件不匹配 | [动画与接触变形](references/animation-contact.md) |
| 保留 MAX 原件，另导手机可旋转 GLB | [GLB 导出与复核](references/glb-export.md) |
| 客户报版本过高、缺 DLL、Max 2018 模型交付 | [先查实际收到的版本](references/student-max-pitfalls.md) · [旧版兼容](references/legacy-compatibility.md) |
| 换电脑打不开、缺 Arnold、切扫描线仍弹转换器、移动贴图 | [2024 便携渲染](references/max2024-portable-render.md) |

## 完成前

- 分清纯白模、白模黑线主视图、带材质可再渲染的 MAX、动画 MAX 和成片。只给所需项目。需要多个版本时从同一份核准几何分支，保留相同的结构与零件对应关系。主视图检查实际导出的四边、机位与清晰度。交付对照与复核步骤见 [场景交付](references/scene-handoff.md#交付前复核)。
- 交付压缩包时从新位置解压重开。核对保存版本、节点、单位、修改器、拓扑、材质、贴图、渲染器和缺失插件，按实际用途测试。白模不擅加材质或渲染，渲染版试默认视角，动画查帧区间与关键帧，脚本在空场景试跑。
- 用中文给出成品链接和必要的打开方式，说明影响使用的推断、替代方式及未实测项。区分保存版本与实际重开版本、批处理与界面操作、关键帧抽检与完整成片、本机与客户机。

## 配套工具

从本技能目录运行。脚本、日志、试验图及历史备份留在交付目录外。

- `scripts/inspect_view.ms` 只读输出版本、显示、相机、渲染视图与依赖摘要。`scripts/restore_material_view.ms` 只在确认是显示问题时用。会清除选择并改变显示设置，不保存工程。见[视口排查](references/scene-handoff.md)。
- `scripts/check_uv_colors.py` 用 Pillow 对照近纯色 UV 岛与基础色 PNG，输入格式和限制见 [UV 检查](references/uv-baking.md)。
- `scripts/verify_delivery.py` 只读比较交付目录、ZIP 及可选解压目录。`scripts/finalize_archive.py` 会修改原生 Archive 并保留备份，只在确认需要替换归档内 MAX 时用。两者均不判定 MAX 版本。
- `assets/b1-b5-repair-entry.ms` 是五个示例资产的专用模板。仓库没有配套场景。仅供查阅依赖处理方法，先按[便携渲染](references/max2024-portable-render.md)修改并在副本测试，不直接对其他工程运行。
- 旧版静态网格迁移时用 `scripts/export_model_data.ms` 的 `exportLegacyModelData nodes outputPath` 导出，`scripts/RUN_MODEL_IMPORT.ms` 与 `model_geometry.bin` 同目录。`scripts/verify_model_roundtrip.ms` 的 `verifyModelRoundtrip sourcePath rebuiltPath reportPath` 会切换场景，仅在隔离进程中运行。独立生成模型的单文件脚本按自身说明执行。目标机运行并保存后才有原生 2018 MAX，示例未经 2018 本体实测。
