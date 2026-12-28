# codex-3dmax-skills

面向 Codex 的 3ds Max 中文技能，涵盖参考图建模、材质贴图、渲染动画、版本兼容与交付检查。

技能名是 [`max-reference-modeling`](skills/max-reference-modeling/SKILL.md)。它帮助 Codex 根据参考图和已有 MAX 文件安排制作步骤，调用本机 3ds Max，检查结果并按要求整理交付文件。

## 安装

在 Codex 中发送下面这条指令。

```text
请用 $skill-installer 从 GitHub 仓库 ikun258825/codex-3dmax-skills 安装 skills/max-reference-modeling 目录中的技能。
```

也可以下载仓库 ZIP，解压后将整个 `skills/max-reference-modeling` 文件夹复制到 `%USERPROFILE%\.codex\skills\`。确认 `SKILL.md` 位于 `%USERPROFILE%\.codex\skills\max-reference-modeling\SKILL.md`。已有同名技能时，先备份自己的改动。安装后重启 Codex，在新会话中输入 `$max-reference-modeling`。

## 试一试

**按图建模**　附上参考图，给出目标版本和需要的文件。

```text
使用 $max-reference-modeling，在 3ds Max 2024 里按这张参考图制作微缩店铺。
保留主要结构，细节简化。只交一张彩色主视图、白模 MAX 和带材质的 MAX。
```

**排查已有场景**　附上 MAX，尽量带上问题截图。

```text
使用 $max-reference-modeling 检查这个场景。赋材质后视口仍然全白，
按 F9 的构图也和主视图不同。先检查副本，保留原文件。
```

**制作动画**　说明帧数、接触效果、插件限制和交付形式。

```text
使用 $max-reference-modeling，为这个模型制作 25 fps、10 秒的雪地降落动画。
让雪面在接触后下陷，停稳后保留压痕。只用 Max 自带功能，另存动画工程。
```

## 工作流程

| 任务 | 可直接查看的参考 |
| --- | --- |
| 按图制作与局部改稿 | [轮廓和几何](skills/max-reference-modeling/references/modeling-render.md) · [家具](skills/max-reference-modeling/references/student-furniture-2024.md) · [建筑与微缩](skills/max-reference-modeling/references/miniature-revisions.md) |
| 材质和贴图 | [Painter 与 FBX](skills/max-reference-modeling/references/scene-painter.md) · [UV 与 PNG 烘焙](skills/max-reference-modeling/references/uv-baking.md) |
| 视口与出图 | [材质显示排查](skills/max-reference-modeling/references/scene-handoff.md) · [布光与 F9](skills/max-reference-modeling/references/existing-max-lighting-2026.md) |
| 动画与导出 | [层级、接触与尾焰](skills/max-reference-modeling/references/animation-contact.md) · [手机 GLB](skills/max-reference-modeling/references/glb-export.md) |
| 兼容与交付 | [旧版静态网格迁移](skills/max-reference-modeling/references/legacy-compatibility.md) · [贴图与渲染依赖](skills/max-reference-modeling/references/max2024-portable-render.md) |

## 运行环境与边界

- 本技能面向民用场景、产品和非功能性视觉建模，不用于实物武器、攻击设备或其工程设计、制造、测试与改进。公开版不包含客户工程、私人记录或本机配置。

- 实际建模和渲染需要 Windows 上可用的 Autodesk 3ds Max，以及能访问工程、运行本机程序的 Codex 环境。Painter 和 V-Ray 只在相应工作流中需要。仓库包含技能、参考文档和工具，不含商业软件、工程素材或插件安装包。
- [配套脚本](skills/max-reference-modeling/scripts)中的 `inspect_view.ms` 可在 Max 里通过“脚本 → 运行脚本”执行，按 F11 查看结果。`restore_material_view.ms` 会清空选择并改变显示设置。修改场景、重建网格或重打包前先保存工作，使用副本。
- Python 3 工具 `verify_delivery.py` 只读核对 ZIP 与成品目录。`check_uv_colors.py` 另需 Pillow 和 UV 数据，仅适合近纯色基础色贴图的抽样检查。具体输入见 [UV 检查说明](skills/max-reference-modeling/references/uv-baking.md)。
- 旧版迁移脚本只处理静态网格，不保留完整修改器或绑定。面向 Max 2018 的方案尚未在 2018 本体验证。`assets/` 下的修复模板依赖示例对象名，请先阅读适用范围。
