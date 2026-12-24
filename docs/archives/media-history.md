# 历史地图与玩法影像：分类下载和恢复

这是旧版本开发过程的地图实景、游戏演示、原始帧和脱敏测试资料库，不是另一个可玩的游戏版本。

- [历史媒体归档发行页](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/media-history-2026-12-24)
- [正式可玩版](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/snapshot-2026-12-23)
- [程序化地图与开发工具源包](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/archive-2026-12-24)
- [全部成果索引](index.md)
- [最新开发源码](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/development-2026-12-24)

## 推荐：按类别自动下载并逐文件校验

从[媒体发行页下载 Fetch-ProjectArchives.py](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/media-history-2026-12-24/Fetch-ProjectArchives.py) 与[正式发行页下载最新 Download-Catalog-Latest.json](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/Download-Catalog-Latest.json)，放同一目录，使用 Python 3.9+。媒体发行原 Download-Catalog.json 是旧时点快照，继续保留。终端在这两个文件所在目录：

```powershell
python Fetch-ProjectArchives.py --catalog Download-Catalog-Latest.json
```

先列出可选分类和精确总字节，不会下载。选择需要的分类，例如：

```powershell
python Fetch-ProjectArchives.py --catalog Download-Catalog-Latest.json --category atlas470 --dest "D:\Qinglan-History\Atlas470"
```

断点中断时重跑同一个命令即可。已在目标中且 SHA 一致的文件跳过；不同文件不覆盖。下载工具会验证每个文件字节数与服务器已核验摘要。若只需核验已有目录，添加 `--verify-only`。大体积影像不要一次全选，先确认磁盘空间。

| 分类代码 | 含义 |
|---|---|
| playable-windows-direct | 12/23同一正式版单个完整 EXE（推荐，无需合并） |
| playable-windows | 正式版八片及恢复附件（仅备用） |
| runtime-models | 10个大GLB完整源模型包，正式/后续开发共同使用 |
| art-source | 既有历史美术建造源档 |
| gameplay-source-stills | 既有早期玩法源码与静态图 |
| procedural-map-history | 较小的纯程序化地图历史源码包 |
| development-tools | 404份历史开发工具/设计及阶段测试摘要 |
| historical-geometry | 历史程序化植被资源、网格数据、代码及早期脱敏AI交接 |
| visual-test-excerpts | 54张历史游戏/角色/武器/HUD图和8份脱敏QA记录 |
| redacted-map-visuals | 18张仅剥离私人元数据的地图建模/对照图，16唯一+2别名，不重编码图像 |
| gameplay-videos | 9部玩法成片+38段源片及恢复附件（17个分卷） |
| atlas470 | 470张1080p游戏实景、470缩略图、5幅拼图和可离线浏览的HTML图册（6分卷） |
| world25-videos | World25 阶段的7部无声地图飞览/实机视频 |
| hamlet-videos | 早期 Hamlet 阶段的27部无声地图飞览/实机视频 |
| map-before-after | 旧地图前后对比ZIP（完整无损分卷） |
| map-frame-sequences | 三个独有帧序列共2400张原始JPG（完整无损分卷） |
| map-stills-world25 | World25额外独立地图/场景截图、索引 |
| map-stills-hamlet | Hamlet额外独立地图/场景截图、索引 |
| map-stills-early-map | 更早地图/场景截图、索引 |
| media-manifests | 额外公开清单、说明及恢复工具 |

## 1. 玩法录像：47个实际原视频

`GameplayHistory-FinalVideos.zip` 9部成片，`GameplayHistory-SourceClips.zip` 38部原始源片。共1,566,311,555字节，17个二进制无损分片；含3个恢复附件。用上述下载工具选 `gameplay-videos`，完成后在下载目录运行：

```powershell
python Restore-GameplayHistory.py --verify-only
python Restore-GameplayHistory.py
```

重组后的两个 ZIP 与本机旧原档哈希完全一致。解压到新目录，不覆盖正式工程。46部无音轨，另一部仅含项目已有剑挥/击打音效；不是外部背景音乐。画面为项目历史测试版本，并不承诺正式版具备全部演示功能。

## 2. 旧470张实机图册

`Qinglan-470.zip` 原包564,166,709 B、948成员（470张1080p画面、470缩略图、5拼图与3个静态网页/数据文件，共948项）。下载 `atlas470` 分类所有9个附件后：

```powershell
python Restore-Qinglan470.py --verify-only
python Restore-Qinglan470.py
```

把恢复 ZIP 解压到新目录，打开 `index.html` 离线阅读。历史 `Survey.zip` 948成员逐文件 SHA 与该包相同（仅多 Survey/ 路径前缀），不重复传。6分片已实际重组，948成员逐项校验。当前正式全地图与19页图册在仓库 `docs/media/` 中，二者不能混为一个版本。

## 3. 34部无声地图成片及4个原始图片ZIP

[MapVideoPartsManifest.json](../../manifests/archives/media/MapVideoPartsManifest.json) 列34部地图实机视频、原相对路径、完整原文件字节和SHA、82分片或单文件附件。
[MapArchivePartsManifest.json](../../manifests/archives/media/MapArchivePartsManifest.json) 列4个旧图像档（23分片，共1,976,562,424 B），含前后对照及三个独有未成片序列共2400帧。

先把 `media-manifests` 恢复工具、清单与相关分类一起下载到**同一个**目录，例如 `python Fetch-ProjectArchives.py --catalog Download-Catalog-Latest.json --category media-manifests --category world25-videos --dest "D:\Qinglan-History\World25"`，切换到该目录再运行以下示例。例：单独恢复一部小视频：

```powershell
python Restore-MapMedia.py --manifest MapVideoPartsManifest.json --parts-dir . --list
python Restore-MapMedia.py --manifest MapVideoPartsManifest.json --parts-dir . --source "outputs/World25/GrovePerf/GroveWalk.mp4" --verify-only
python Restore-MapMedia.py --manifest MapVideoPartsManifest.json --parts-dir . --source "outputs/World25/GrovePerf/GroveWalk.mp4" --dest "D:\Qinglan-History\Restored"
```

所有分片完整时可省略 `--source`。旧ZIP同理换用 MapArchivePartsManifest.json，以 `--list` 返回的 ZIP restore_name 为选择；工具保持原实际归档名，独立输出。它会逐片和完整原文件计算 SHA，不播放或转码影片。本项目已实测从 GitHub 取8.86MB GroveWalk并恢复，字节摘要与原始文件匹配。 四份原图档的23分片也已全部在GitHub核对大小/SHA；before-after档另做了三分片本地重建，176个ZIP条目CRC及完整ZIP SHA全通过。

## 4. 1895个不同历史地图图像与索引成员

三个 map-stills 分类共41个独立 ZIP，保留可独立比较的地图/城镇历史原图、生成过程图与图册索引；原成员总3,688,155,294 B。每包包含 `manifest.json`，记录原相对路径、字节及SHA。

选择已下载的一个ZIP，例如：

```powershell
python Restore-MapStills.py --catalog Download-Catalog-Latest.json --archive-dir . --asset map-stills-world25-001.zip --verify-only
python Restore-MapStills.py --catalog Download-Catalog-Latest.json --archive-dir . --asset map-stills-world25-001.zip --dest "D:\Qinglan-History\Restored"
```

支持重复传入 --asset；如整个分类已下载，可按 `--list` 找到精确ZIP名。在本机已对第1包重建并恢复66个图像路径、每项SHA完全一致。所有后续ZIP也由上传前逐成员校验、服务器摘要验证。旧的损坏大区域ZIP不作为附件直接传播，已从仍存在的有效原始图像/归档成员按新小ZIP重建同类历史素材。

## 5. 旧图像及原始源码额外补充

- `Historical-Geometry-and-Code-v2.zip`（19,329,380 B）75个实存、15同SHA映射、108已有包引用；另早期AI交接文档仅替换本机绝对路径。工具 `Restore-HistoricalGeometry.py`：`--archive Historical-Geometry-and-Code-v2.zip --verify-only`，或 `--dest <独立目录>`。90路径曾实际重组验证。
- `historical-visuals-and-test-excerpts.zip`（27,546,121 B）54张游戏/角色/武器/HUD历史图，14张仅去私有元数据；8份历史测试摘录。ZIP内含逐项清单及验证脚本。解压到独立目录后，在该目录执行 `python Verify.py --archive "<原ZIP的实际文件路径>"`；核验62条（54图+8摘录），仅验证且不重建原私人元数据。
- `Historical-Map-Visuals-Redacted.zip`（24,741,643 B）18张历史建筑建模与地图实景对照图；原图片像素、尺寸及模式逐项比对完全一致，PNG只去文本/EXIF块，JPEG只去元数据标记；16份唯一图、2同SHA映射。保留原件，去掉的私人元数据不会恢复。独立解压新目录，按内置 manifest 检查图像和映射。

## 6. 覆盖口径、去重复与不能公开的内容

地图素材清单记录完整的历史归档选取与重复/排除关系，并非无差别复制整个电脑：
- 原始独立概念参考效果图 `outputs/Qinglan.png`（3,921,475 B）不是游戏实景，来源/公开再分发权未确认，仍保留本机不新增公开。已授权游戏角色/UI本身的衍生实景并未仅因许可文件缺失而一律排除。
- 已把18张仅元数据敏感的地图图和14张旧Blender画面做了无损隐私处理并提供副本。原个人路径、日期、网络 peer 标识、用户存档、凭据、原始外部UI原型保持隔离；测试日志只分享有意义的脱敏实测摘要。
- 与已发布的成片、地图全图相比，部分原始中间帧和建造临时贴图属于重复过程文件。保留独立尚未成片的2400张原始帧序列，并为其余重复过程保留代表图/索引。不是把所有重复JPEG帧、安裝缓存、导出临时缓存或相同副本逐个传到GitHub。
- 早期版本、新开发版本、历史影视证据与12/23正式EXE区分，发布并不等于全部美术获开放再许可；参照 [资产权利说明](../asset-rights.md)。

各归档源清单存于 `manifests/archives/media/`，完整版下载总索引由真实GitHub回执生成。各ZIP/分片的校验不能代替游戏功能测试，请勿运行历史代码覆盖当前项目。

## 7. 给第一次接手的开发者或 AI

1. **确定版本。** 若复现上一个可玩版，固定标签 snapshot-2026-12-23；若继续本机12月24日源码，切换 development-2026-12-24。两者6个脚本不同，不把旧成片当当前功能。
2. **理解项目。** 先读仓库 docs/handoff.md、开发分支 docs/development-2026-12-24.md 和 qa/README.md。运行工程固定 outputs/Hamlet/Walk，入口 Boot.tscn。世界25km²，分区和预留场地以现行设计说明为准。
3. **先还原最小运行工程。** 只下载 runtime-models，用工具恢复10个大GLB并核验475项。官方Godot4.8导入并隔离测试档运行。需要可玩程序时首选 playable-windows-direct，不必下载十余GB历史。
4. **按当前任务取历史资料。** 地图施工先取 procedural-map-history，视觉参考按 World25/Hamlet 的视频或图包，角色/美术查看 art-source/既有玩法档，开发过程查看 development-tools/historical-geometry。先验证SHA，在工程外的新目录还原；不要一键运行历史脚本或覆盖其他人的新分支。
5. **用实际游戏验证。** 从正常入口复测相关场景、碰撞、反馈和真实运行性能，再写变更记录；历史验收、原地图图册与源哈希不等同现版本新构建或全稳定性测试。禁止把单机开发者模式视为联机生产能力。保持真实存档、用户配置、凭据与缓存不进入版本库。
