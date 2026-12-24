# 3D 众生之门 · Qinglan

基于 Godot 4.8 的 25 km² 三维开放世界开发项目。这里汇集可玩 Windows 版、源工程、地图及程序化生成资料、美术与玩法迭代历史、开发设计和验收记录。**开发中版本不代表所有功能或多人服务已经完成。**

![25 平方公里实景地图（北朝上）](docs/media/world-map-5120.jpg)

[19 页实景地图图册](docs/media/world-atlas.pdf) · [AI/开发者交接](docs/handoff.md) · [构建与验收](docs/build-windows.md) · [完整分类清单及恢复指南](docs/archives/index.md)

## 选版本

| 使用目的 | 入口 | 状态 |
|---|---|---|
| 下载游戏直接玩 | [2026-12-23 Windows x64 正式版](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/snapshot-2026-12-23) | 已导出；8片按 SHA 校验合并为桌面正式 EXE |
| 修改已打包版本 | [2026-12-23 源码标签](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/snapshot-2026-12-23) | 475项原运行文件，可复原 |
| 接手最近开发 | [development-2026-12-24](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/development-2026-12-24) | 后续6个脚本迭代，475项源文件恢复校验；无新 EXE 或完整新版运行回归 |
| 下载分类补充历史资料 | [2026-12-24 项目资料归档](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/archive-2026-12-24) | 开发工具/设计及程序化地图源；不是新可玩版本 |

## 分类目录

- **01 游戏工程**：`outputs/Hamlet/Walk/`，Godot入口 `Boot.tscn`；从村庄 Main 或原野 March 正常进入游戏。需要发行页的10个大模型原件。
- **02 Windows 可玩版**：12月23日发布页有8个 EXE 分片、校验和恢复工具。正式 EXE 内嵌游戏数据，无需安装 Godot。
- **03 地图和设计**：`docs/media/` 的全图和19页分区图册；`docs/handoff.md`；补包 Procedural-Map-History.zip 保存地形/植被/岩石/水面/道路的建设脚本、配置与过滤测量历史。
- **04 美术制作源**：Game-Art-Source-Archive.zip（12月23日发布页），包含历史 Blender/生成器等；与运行工程相同的项目文件只记引用，详见 [索引](docs/archives/existing-archives.md)。
- **05 玩法过程**：GameplayHistory-SourceAndStills.zip（12月23日发布页），早期源码与实机静态图；并不承诺早期所有功能已经完成。
- **06 开发工具及设计**：categorized-development-tools-and-design-v2.zip（12月24日归档页），404份历史开发脚本/相关设计，含新阶段测试摘要。不得直接在现在正式工程上运行旧回退、生成或网络测试脚本。
- **07 测试、构建、许可证**：`qa/README.md`、`qa/scripts/`、`qa/evidence/`；`docs/build-windows.md`、`docs/current-version.md`、`docs/asset-rights.md`、`docs/third-party/`。

## 快速开始

**只想玩：** 在 12月23日发布页下载8个 `qinglan-windows-x64.exe.part001` 至 `part008`、`CurrentExe-SplitManifest.json` 和 `Restore-CurrentExe.py`，放同一个文件夹。打开该文件夹的终端，运行：

```powershell
python Restore-CurrentExe.py --verify-only
python Restore-CurrentExe.py
```

没有 Python 时可用 Windows 自带 PowerShell：从本仓库获取 `tools/Restore-CurrentExe.ps1` 执行 `-PartsDirectory` 选项，详情见 [恢复指南](docs/archives/index.md)。
合并后双击程序即可从 Boot 进入。不要覆盖不同的旧 EXE。

**接手开发：** 推荐普通版官方 Godot `4.8.stable.official.6b1d9928d`（GDScript，不需要 .NET）。Git 和 Python 3.9+。

```powershell
git clone https://github.com/sefvcf/3d-zhongsheng-zhimen.git
cd 3d-zhongsheng-zhimen
python tools/restore_assets.py --archive "<下载的qinglan-source-models.zip>"
python tools/restore_assets.py --verify-only
godot --path outputs/Hamlet/Walk --editor
```

此命令默认恢复 main 对应的已打包版本。需要继续最新开发时，建议**另开一个 checkout**，在恢复模型前执行 `git switch --track origin/development-2026-12-24`；若本地已建该分支，使用 `git switch development-2026-12-24`。把引号内的占位路径换成真实文件；如系统已安装并认证 gh，也可省略 --archive 自动下载。导入完成按 F5。正式开发前按验收说明使用隔离测试档。

**操作：** WASD 移动、空格跳跃、Alt 闪避、Shift 疾跑、Ctrl 慢走、Esc 暂停及键位指南。开发者模式仅供本地单机开发测试。

## 资料使用边界

版本标签/分支和各清单均有固定 SHA。历史资料并非运行依赖，不应覆盖正式工程。仓库可公开下载并不等同全部游戏代码、美术授予开源、再分发或商业许可；原型 UI、角色 rig 和部分模型权属证明尚需完善。新增尚未有公开再分发权依据的画面/外部原型、用户存档、凭据、个人路径、原始网络日志、安装器/缓存与无用重复帧不追加公开；保留原文件。详见 [资产与权利](docs/asset-rights.md) 及 [各类归档和未公开内容](docs/archives/index.md)。
