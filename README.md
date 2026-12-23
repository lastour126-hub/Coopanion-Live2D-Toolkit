# Coopanion Live2D Toolkit

一套可重复使用的 Codex skill、ImageGen 提示卡、PowerShell 脚本和 figure-pack 脚手架，用于从角色设计图开始，制作并打包可用于 Coopanion 的桌宠形象包。

本工具包默认从已有角色基础设计开始；如果只有文字概念、粗稿或缺少视图，也可以先使用角色设计 skill 补齐规范设计。

## 工作流概览

1. 锁定角色身份、头身比例、正面/侧面/背面设计基准和动作范围。
2. 按行为档与表情档分别规划动作；从提示卡中只选当前角色需要的任务。
3. 为正面、侧面、背面分别准备拆件、PSD 或 Layout manifest，并分别建立 PSD2Live 工程与导出。
4. 正面作为细节主模型；侧面负责走跑等侧向移动；背面负责背向状态和转身衔接。侧面和背面仍是完整可用的模型，可以简化非关键装饰。
5. 在 Coopanion figure-pack 中由自定义 view-state controller 管理三套模型、动作映射、转场、中断和资源释放。
6. 静态检查、解压回验，并在目标 Coopanion 版本中实测运行时和导入结果。

正面、侧面和背面是**三套独立 Live2D 模型**，不是同一个 PSD2Live 工程内的三个角度图层。三套模型需要共享画布、比例锚点、脚底线、显示尺度、角色中心/枢轴和转场中性姿势。运行时切换由 figure-pack 实现；Coopanion 的左右朝向信号本身不代表角色的正/侧/背朝向，淡入淡出也必须在目标运行时验证。

## 包含内容

### Skills

| Skill | 用途 |
|---|---|
| `coopanion-live2d-workflow` | 全流程入口与阶段路由 |
| `designing-coopanion-characters` | 角色设定、规范视图和设计交接 |
| `imagegen-live2d-assets` | ImageGen 素材规划、拆件、遮挡与迭代 |
| `psd2live-agent-iteration` | PSD2Live 工程、MCP、绑定、物理和导出 |
| `coopanion-figurepack-bridge` | 模型运行时、三视图控制器和 Coopanion API 桥接 |
| `packaging-coopanion-figurepacks` | 静态校验、ZIP 检查和发布证据记录 |

### Templates and tools

- `templates/imagegen-prompts/`：按头脸、眼睛、嘴、头发、身体服装、配件、表情、动作、修复、规划和角色设计拆分的可选提示卡。
- `templates/live2d-split-patterns.md`：行为/表情档位、拆件范例和桌宠动作覆盖建议。
- `templates/character-brief.md`、`templates/coopanion-action-plan.md`：角色、三模型、动作和切换验收记录。
- `templates/figure-pack-starter/`：可静态校验的占位 figure-pack 脚手架；不含实际 Live2D runtime 或角色模型。
- `scripts/`：项目、部件目录、迭代记录、figure-pack、静态检查和 ZIP 生成脚本。
- `tests/Smoke-Test.ps1`：验证项目脚手架、目录、提示卡、manifest 和 ZIP 结构。

## 环境要求

- Windows PowerShell 7（`pwsh`）用于脚本和 smoke test。
- Codex 可读取本工具包目录；需要生成图像时，当前会话还需有可用的 ImageGen 能力。
- PSD2Live 桌面端与 MCP，或独立无头 CLI 发行包，用于工程编辑和导出。快速批量生成可用 headless CLI；需要工程检查、可回退迭代和视觉复核时，使用无头 `server`/`call` 工作方式或桌面端 MCP。具体入口和参数以安装版本的 `--help` / 离线手册为准。
- Coopanion 桌面端和选定的模型运行时，用于最终 figure-pack 实测。

Coopanion 和 PSD2Live 的上游项目与接口会更新。请使用目标版本的文档和运行时 schema；可选地将上游仓库并列检出，便于查阅本地示例和源码：

- [Coopanion](https://github.com/Pal-AI-Lab/Coopanion)
- [PSD2Live](https://github.com/tsunehimatoi/psd2live)
- [PSD2Live CLI 与无头 Agent 指南](https://github.com/tsunehimatoi/psd2live/blob/master/README4AGENT.md)
- [PSD2Live 命令行文档](https://github.com/tsunehimatoi/psd2live/blob/master/docs/zh/guide/DEVELOPMENT.md)

本工具包不包含这两个上游仓库、Live2D/Cubism SDK、运行时或可再分发的模型资产。它也不假定 Coopanion 原生加载 `.moc3` 或自动实现多模型交叉淡入淡出。

## 开始使用

在 PowerShell 7 中，从工具包目录执行：

```powershell
pwsh -NoProfile -File .\scripts\New-CharacterProject.ps1 -Name '新角色' -Id 'new-character'
pwsh -NoProfile -File .\scripts\New-PartFolders.ps1 `
  -ProjectRoot .\characters\Coopanion-design-新角色 `
  -Part @('front-eye-left', 'front-eye-right', 'side-arm-near', 'back-hair')
pwsh -NoProfile -File .\scripts\New-FigurePack.ps1 `
  -ProjectRoot .\characters\Coopanion-design-新角色 `
  -Author 'Your Name'
```

新项目使用 `Coopanion-design-<name>` 目录。角色零件各自放在 `art/parts/<view>-<part>/`，每个零件文件夹记录独立图像序号和状态；PSD2Live 源工程与导出分别位于 `psd2live/source/front|side|back/` 和 `psd2live/exports/front|side|back/`。figure-pack 的三个模型资源目录是 `model/front/`、`model/side/`、`model/back/`。

更多用法见 `skills/coopanion-live2d-workflow/SKILL.md` 和 `skills/` 下各阶段说明。提示卡是选项菜单，不是全量待办；最低制作档也必须保留三模型及其必要切换资产。

PSD2Live 快速 CLI 路线与可编辑 headless Agent 路线见 `skills/psd2live-agent-iteration/SKILL.md`。直接 PSD CLI 的输出仍须按正面、侧面、背面分别检查；Cubism 导出不等于 `.psd2live` 可编辑工程，也不能单独证明 Coopanion figure-pack 可加载。

## 检查

```powershell
pwsh -NoProfile -File .\tests\Smoke-Test.ps1
```

这项检查验证脚手架、模板和静态 figure-pack 打包结构，不会启动 PSD2Live、加载 Live2D 模型或验证 Coopanion 桌宠运行表现。实际交付仍需在目标版本中检查三模型加载、切换、动作、resize、drag/drop、中断、资源释放及导入结果。

## 许可与第三方组件

本工具包仓库的许可应由发布者明确选择。Coopanion、PSD2Live、PSD2Live 导出运行时以及任何 Cubism SDK/素材各自遵循其上游许可；打包角色时必须单独确认所用运行时和资产的再分发条件。
