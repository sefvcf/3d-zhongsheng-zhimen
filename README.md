> **2026-12-26 开发快照** · 基于 12 月 24 日开发分支，补齐战斗、行囊、成长、工坊与狼群逻辑。运行 `python tools/restore_assets.py` 恢复十个大模型并校验 477 个工程文件。按 J 切换工坊、商路与身份。角色和场景的 [Blender 可编辑源文件及历史资料](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/dev-assets-2026-12-26) 单独下载，运行游戏无需下载这些美术原件。旧版 EXE 不含本次源码更新。以下为此前快照的说明。

> **开发源码分支：2026-12-24。** 对照 [开发快照说明](docs/development-2026-12-24.md)。正式版 EXE 对应原发行标签，不是本分支的新导出。

# 3D 众生之门 · Qinglan

一个基于 Godot 4.8 的三维开放世界地图与单机玩法原型。项目保留 25 km² 实际可行走原野、两座城、森林、湿地、沙地、湖盆、峡谷及北部雪山等地形。目前为开发中版本，不代表正式联网游戏或多人容量已经完成。

![25 平方公里实景地图（北朝上）](docs/media/world-map-5120.jpg)

- [完整分区实景图册（PDF，19 页）](docs/media/world-atlas.pdf)
- [项目结构、地图与后续开发交接](docs/handoff.md)
- [Windows 构建、导出与验收](docs/build-windows.md)

## 下载与恢复
- **只想玩：** 在 [私有发行页](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/snapshot-2026-12-23) 按「玩游戏」说明下载经过校验的当前版 EXE（Windows 64 位；内嵌游戏数据）。不需要安装 Godot。
- **开发工程：** 克隆本仓库并运行以下还原命令。10 个大型源模型随同一私有 Release 归档，不占 Git LFS 配额；它们不是可略过的缓存。脚本会检查 475 个原工程文件的大小和 SHA-256，拒绝覆盖现有的不同版本。
- [运行文件校验清单](manifests/runtime-files.json) · [测试证据](qa/README.md) · [当前版交付与校验](docs/current-version.md) · [资产与权利说明](docs/asset-rights.md)
  
```powershell
gh auth login   # 若已经用有访问权的 GitHub 账号登录，可跳过
gh repo clone sefvcf/3d-zhongsheng-zhimen
cd 3d-zhongsheng-zhimen
python tools/restore_assets.py
```
如已从发行页下载源模型包，最后一步也可使用 `python tools/restore_assets.py --archive path/to/qinglan-source-models.zip`（Python 3.9+，不依赖额外包）。整个项目可在离线下载之后还原。

## 快速运行

推荐官方 **Godot 4.8.stable.official.6b1d9928d**（GDScript/普通版，不需要 .NET）。从仓库根目录：

```powershell
$Godot = 'godot'
& $Godot --version
& $Godot --path 'outputs/Hamlet/Walk' --editor
```

在编辑器打开项目后等待资产导入，按 F5（运行项目），入口 `Boot.tscn` 会读取本地正常旅途存档并进入村庄或原野；新档默认从村庄开始。命令行运行：

```powershell
& $Godot --path 'outputs/Hamlet/Walk' --editor --headless --import
& $Godot --path 'outputs/Hamlet/Walk'
```

如 Godot 未加入 PATH，将 `$Godot` 指向所安装的官方 Godot 可执行文件。仅修改资源/地图时，不要直接运行早期地形生成历史脚本覆盖正式资源。

## 操作

WASD 移动、空格跳跃、Alt 闪避、Shift 疾跑、Ctrl 慢走；Esc 调出暂停菜单，详见菜单「键位指南」。野外包含地图、技能与敌人测试功能。

开发者模式（Esc → 开发者模式 → 进入离线测试）仅可用于本地单机测试。临时角色状态、飞行、位置、测试敌人和能力解锁与正式存档隔离；联机不使用这些测试能力。进入正式日常游玩前，请先结束测试并恢复状态。开发测试树不等于完成所有技能内容；只解锁既有可用能力。

## 仓库交付约定

- 可运行工程与资源在 `outputs/Hamlet/Walk/`。图册只记录实际场景外观，不是运行时地图。
- 截图、开发中间缓存、安装下载、调试临时文件、存档与本机配置不纳入版本管理。
- 按 [交接文档](docs/handoff.md) 的地图设计边界维护；按 [构建指南](docs/build-windows.md) 复测实际运行及 Windows 独立 EXE。
- 私有协作源代码，不声明开放素材授权或正式商业发行许可。
