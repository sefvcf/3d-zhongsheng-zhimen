# 2026-12-24 开发源码快照

这条分支是本机正式 Godot 工程在 12 月 24 日 12:48 后核对的源码快照；不是另一个已验收或已导出的游戏版本。

- 基线：2026-12-23 正式发行标签 `snapshot-2026-12-23`，可运行 Windows EXE 仍从该版本下载。
- 与该版本 475 个原运行文件逐项比对 SHA-256：469 项相同、6 项 GDScript 有后续开发改动（`commons.gd`、`duel.gd`、`runtime/conduct.gd`、`runtime/field_link.gd`、`runtime/field_wolf.gd`、`runtime/river_root.gd`）。没有新增待分发的原始模型或美术。
- 改动涉及场景通行与物理、战斗、原野网络行为与信息反馈等；不能仅从文件名推断全部功能已完成或稳定。
- 本分支共享 12 月 23 日发行中的 10 个大模型。运行 `python tools/restore_assets.py --archive <qinglan-source-models.zip>`（Windows PowerShell 中请将占位路径换为实际文件），完成后 `python tools/restore_assets.py --verify-only`。
- 具体差异见 `manifests/development-2026-12-24.json`。源码恢复校验不是新构建或新 GUI 回归，后续开发前请按构建指南隔离存档并验证。
- 不包含任何个人存档、账户凭据或本机工具缓存。单机开发者工具仅用于开发测试，不能据此推断多人或网络容量已达生产状态。
