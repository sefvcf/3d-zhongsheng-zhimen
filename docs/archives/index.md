# 项目全部已核验成果索引与恢复方法

本页按用途而非上传日期组织。保留正式版与最近开发源码的区别；不重复复制同 SHA 文件。当前公开项目包含两类历史发布：2026-12-23 正式版中的既有归档，以及 2026-12-24 补充历史档案。各归档不影响运行工程。

## 1. 版本与下载

- [正式 Windows 下载页](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/snapshot-2026-12-23)：优先[直接下载完整 EXE](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/Zhongsheng-Zhimen-Windows-x64.exe)，无需合并；固定源提交 `6d5fd2de50f5f925e0ee2e1e9d691c12289216ad`；游戏完整合并 EXE 为 781,721,032 字节，SHA-256 `ec62a93f73eb9cba6f985ea697424eeddd93d23fe65e0eb5dabd9874904f938b`。
- main 保存与正式版一致的运行工程及最新分类文档。原始标签不移动。
- [最近开发源码分支](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/development-2026-12-24)，提交 `09fcd2d1a85c7fb17b4cf3c3f942e17f02492a46`。475 文件均实际恢复及再次哈希验证；其中只有六个脚本与正式打包版不同。不是已重新导出的 EXE。
- [分类补充归档页](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/archive-2026-12-24)，只供项目归档，不是最新的可玩版本。
- [机器可读总清单](../../manifests/archives/catalog.json) 列出了每包真实 GitHub 文件名、资产 ID、SHA 和大小；分片详细清单为正式发行附件。每份历史归档均包含或附有逐文件表。

## 2. 获取可玩版本

**首选：[直接下载完整 Windows x64 EXE](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/Zhongsheng-Zhimen-Windows-x64.exe)。** 下载后在 PowerShell 用 Get-FileHash -Algorithm SHA256 -LiteralPath .\Zhongsheng-Zhimen-Windows-x64.exe 对照第1节完整文件摘要；无需 Godot/Python/PCK。

**分片备选：** 如果直接下载失败，下载正式发行页中的 EXE 八片及 `CurrentExe-SplitManifest.json`、`Restore-CurrentExe.py`，在文件所在目录：

```powershell
python Restore-CurrentExe.py --verify-only
python Restore-CurrentExe.py
```

Windows 也可在仓库根使用自带 PowerShell：
```powershell
& .\tools\Restore-CurrentExe.ps1 -PartsDirectory "D:\Downloads\Qinglan"
```
示例目录按实情替换。输出目录如需指定，请先创建并设置 `-OutputDirectory`；脚本不会覆盖不同已有程序。合并完成直接运行程序，无需其他 PCK 数据文件。

## 3. 还原可开发工程

先获得 Git 克隆和 `qinglan-source-models.zip`（255,681,254 字节、10 个完整大模型；它不是历史资源或缓存）。它对应 [运行源码清单](../../manifests/runtime-files.json)。以仓库根为工作目录：

```powershell
python tools/restore_assets.py --archive "D:\Downloads\Qinglan\qinglan-source-models.zip"
python tools/restore_assets.py --verify-only
godot --path outputs/Hamlet/Walk --editor
```

路径是例子。main 工程对应旧正式版；需要后续六脚本版本时另行克隆并切换开发分支，在该分支运行相同模型恢复命令。两版本10个大模型相同。等待 Godot 完成资源导入后按 F5。源文件哈希一致不表示所有显卡或联机环境已通过运行回归。

## 4. 美术源与玩法过程：旧发布中的两包

[恢复说明](existing-archives.md) · [868条逐文件索引](../../manifests/archives/ExistingArchiveIndex.json)

| 分类 | 文件 | 大小 |
|---|---|---:|
| Blender/建造及美术源 | Game-Art-Source-Archive.zip | 437,702,809 B |
| 玩法迭代源码与实机静态图 | GameplayHistory-SourceAndStills.zip | 110,444,780 B |

两个 ZIP 早已在正式版发布页。下载到单独目录后在仓库根调用工具（默认只校验，不写文件）：

```powershell
python tools/Restore-ExistingArchives.py --art "D:\Downloads\Qinglan\Game-Art-Source-Archive.zip" --history "D:\Downloads\Qinglan\GameplayHistory-SourceAndStills.zip" --runtime-root .
```

运行工程应先按第3节恢复到正式版本 SHA；14个运行工程去重别名从其取精确字节。
如需物理展开，先创建单独的空目录，再给上述命令添加 `--output "D:\Qinglan-Archive"`。同名同内容可跳过，不同内容拒绝覆盖。少数原本含个人路径的文件保留归档的脱敏版本，不声称还原被去掉的私人信息。程序只校验/写目标，不执行旧代码。

## 5. 程序化地图：新分类历史包

[地图归档说明](procedural-map-history.md) · [逐文件清单](../../manifests/archives/MAP_SOURCE_MANIFEST.json) · [下载发布页](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/archive-2026-12-24)

`Procedural-Map-History.zip` 2,024,994 字节，包含 230 个独立实存源文件、46个包内 SHA 别名（共276个可恢复路径），另外109个路径已由旧美术、玩法、正式运行清单覆盖。包括8区地貌相关程序化配置、地形/植被/岩石/水系/道路历史脚本及过滤测量结果；不含图像、音频、录像、第三方角色/UI原画或存档。

```powershell
python tools/restore_map.py --archive "D:\Downloads\Qinglan\Procedural-Map-History.zip" --verify-only
python tools/restore_map.py --archive "D:\Downloads\Qinglan\Procedural-Map-History.zip" --dest "D:\Qinglan-Archive\Map"
```

单独恢复后，可根据清单中的 existing_reference 定位伴随包同 SHA 的源文件。过滤记录的 .filtered.txt 不替换原始日志。276个文件实际写出、逐项 SHA 再验证成功。旧版程序化工具需要人工确认其对应时期的依赖，不能直接对正式地图执行。

## 6. 开发工具、设计与12月24日阶段测试摘要

[开发工具说明](development-tools-and-design.md) · [749项候选的筛选清单](../../manifests/archives/development-tools-and-design.json) · [下载发布页](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/archive-2026-12-24)

`categorized-development-tools-and-design-v2.zip`（2,320,437 字节）：404份主体脚本、设计和其他历史参考资料，其中401原样、3脱敏；其余345候选因同一内容已在其他包、分交地图分类、原始画面、隐私或权属等原因未重复存储。

```powershell
python tools/restore_development_tools.py --archive "D:\Downloads\Qinglan\categorized-development-tools-and-design-v2.zip" --verify-only
python tools/restore_development_tools.py --archive "D:\Downloads\Qinglan\categorized-development-tools-and-design-v2.zip" --dest "D:\Qinglan-Archive\Tools"
```

阶段测试摘要是部分历史样本，不等于新正式版验收。所有脚本均先阅读、审计、针对独立工程使用。不要直接执行旧回退或生成脚本、修改真实存档。

## 7. AI交接与质量验证

- 先读 [交接文档](../handoff.md)，明确本项目的区域边界、场景入口和既有设计决定；该文档记录12月23日基线，并用开发分支的 docs/development-2026-12-24.md 补充后续6个脚本改变。
- 地图有8个主要地貌区、25 km²及可行走路线；[5120地图 JPG](../media/world-map-5120.jpg) 与 [19页图册](../media/world-atlas.pdf) 是实际游戏导出视图，不是运行地图依赖。
- 保留正式版的隔离测试和验收边界：见 [构建指南](../build-windows.md)、[当前版校验](../current-version.md)、[qa](../../qa/README.md)。局部短测或旧版测试结果不能宣传长期稳定60 FPS、完成所有技能或生产多人服务。
- 引擎主许可与组件许可位于 [third-party](../third-party/)。工程本身未授予整体开源许可证。

## 8. 历史地图与玩法媒体归档（补充发行）

[历史媒体分类恢复指南](media-history.md) · [历史媒体发布页](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/media-history-2026-12-24) · [总下载分类清单](../../manifests/archives/download-catalog.json)

全部47段玩法历史录像、34部无声地图影片、470张旧地图实机图册与对应缩略图/离线索引、4个完整原历史图档（含2400张独有原始帧）、1895个额外地图图像及索引成员均已分块、分类、逐项远端核验。另补历史地图/网格/植被源码与旧AI交接稿、脱敏图像和测试摘要。

保留原始独立来源未核实的概念图 outputs/Qinglan.png（3,921,475 B）和外部原型，不新增公开私人存档、凭据、本机路径、原始网络日志、安装缓存、冗余中间帧。18张仅图片元数据涉及隐私的地图图已经无损剥除元数据并留存像素等同副本。详见[逐成员地图目录](../../manifests/archives/media/MapMediaCatalog.json)的精确排除和同SHA引用。早期区域大ZIP的损坏容器不直接发布；从有用原始成员重建分类小ZIP。

用户可使用下载清单一次选择多类，核验总字节及SHA，无需重复取旧版本数据。所有历史源只用于独立项目比对，禁止覆盖当前工程；仓库可见不等于授予所有素材再分发许可。

[最新按类别下载总清单](../../manifests/archives/download-catalog.json) 追加完整单EXE（playable-windows-direct），原 playable-windows 仍为8分片备选。最新清单共207条索引，连最新清单自身三个发行共208件有效附件，旧时点清单不被替换。
