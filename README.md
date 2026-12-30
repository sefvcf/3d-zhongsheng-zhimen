# 3D 众生之门 · Qinglan

**第三人称 3D 原野、城镇探索及战斗原型 | Godot 4.8 | Windows x64**

一片 5 km × 5 km、共 25 km² 的连续地图，连接青松城、赤沙城、林野、峡谷、湿地、湖岸、磨坊与雪山。项目包含可正常启动的离线游戏、角色和已有技能战斗、本地旅途存档，以及用于项目开发的隔离测试工具。

> 当前提供的“正式版”是 **2026-12-23 已打包、已校验的 Windows 发行快照**。项目仍在开发；并不意味着完整剧情、商业发布、所有技能、联网或多人服务已经完成。

**核显或低帧率设备**可以试用 [Windows x64 性能测试版（单文件 EXE）](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/performance-v2-20261230)。进入游戏后按 **Esc → 游戏设置 → 画质 → 流畅**。3D 分辨率选「自动」时，流畅、均衡、原画分别使用窗口宽高的 75%、85%、100%。画面偏糊可单独调高，仍卡顿可调到 67% 或 50%。设置自动保存在本机，不影响界面分辨率。

## 1. 正式版直接下载（先玩游戏）

### [下载 Windows x64 完整正式版 EXE](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/Zhongsheng-Zhimen-Windows-x64.exe)

直接下载这一个文件即可。**不需要合并分片，不需要安装 Godot、Python，也不用额外下载 PCK 或历史资料。**

| 文件与版本 | 信息 |
|---|---|
| 游戏 | 3D 众生之门（工程名 Qinglan） |
| 正式发行标签 | [snapshot-2026-12-23](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/snapshot-2026-12-23) |
| 平台 | Windows x64（64位，游戏数据已内嵌） |
| 完整文件名 | Zhongsheng-Zhimen-Windows-x64.exe |
| 文件大小 | **781,721,032 字节**（约 745.5 MiB / 781.72 MB） |
| SHA-256 | `ec62a93f73eb9cba6f985ea697424eeddd93d23fe65e0eb5dabd9874904f938b` |
| 原始源码快照 | [6d5fd2de50f5f925e0ee2e1e9d691c12289216ad](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/6d5fd2de50f5f925e0ee2e1e9d691c12289216ad) |

### 安装与运行

1. 点击上面的完整 EXE 链接，下载到自己指定的文件夹。
2. 建议先验证文件 SHA-256：在 EXE 所在文件夹打开 Windows PowerShell，运行：
   ```powershell
   Get-FileHash -Algorithm SHA256 -LiteralPath ".\Zhongsheng-Zhimen-Windows-x64.exe"
   ```
   返回值忽略大小写后应与上表一致。若摘要或字节数不同，不要运行半下载或错误文件，请重新下载或使用分片备选。
3. 双击完整 EXE。游戏中按 Esc 可打开暂停菜单、调整设置、查键位、保存旅途或退出。
4. 启动时 Boot 根据正常旅途存档进入村庄 Main 或原野 March。新档默认从村庄开始。

**运行环境：** 64 位 Windows、能够运行本项目 Godot 3D 图形场景的显卡和驱动；具体最低硬件要求、系统版本范围、各显卡兼容性尚未形成完整测试矩阵。建议为单文件下载及后续存档预留至少 1 GB 可用磁盘空间（仅磁盘规划建议，非已测最低运行规格）。历史测量使用 RTX 3050，但不是购买此显卡的要求。

本地导出程序没有商业代码签名，Windows 可能提示未知发布者。请只从本仓库获取文件并核对摘要，保留正常系统安全防护；如电脑策略阻止运行，先由设备管理员核实来源和策略。**不要为运行游戏关闭杀毒软件或系统安全功能。**

### 完整 EXE 下载不顺利时：保留八分片备选

进入[正式发行页](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/snapshot-2026-12-23)，下载所有 `qinglan-windows-x64.exe.part001` 至 `part008`，以及 [CurrentExe-SplitManifest.json](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/CurrentExe-SplitManifest.json)、[Restore-CurrentExe.py](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/Restore-CurrentExe.py)。全部放入同一文件夹。已安装 Python 3.9+ 时执行：

```powershell
python Restore-CurrentExe.py --verify-only
python Restore-CurrentExe.py
```

没有 Python 时，可使用 Windows 自带 PowerShell 5.1 或更新版本，从仓库获取 [Windows PowerShell 恢复工具](tools/Restore-CurrentExe.ps1)，在文件目录按 [分卷恢复说明](docs/archives/index.md#2-获取可玩版本) 执行：

```powershell
& .\Restore-CurrentExe.ps1 -PartsDirectory .
```

分片本身不能运行；合并输出文件名 qinglan-windows-x64.exe，完整游戏应为上表同一 SHA-256。合并期间分片与输出会同时占用磁盘，建议预留至少约 1.6 GB。脚本会校验每片和整体，不覆盖不同的旧文件。**两种下载方式完全是同一正式版本**，无需同时下载完整 EXE 和分片。

---

## 2. 游戏地图与实际画面

地图使用 5,000 m × 5,000 m 连续地形；世界坐标单位为米，东西坐标 x ∈ [-2500, 2500]，南北导航坐标 d ∈ [-1702, 3298]，d=-z（北向增加）。8 个导览片区并非 8 个独立加载地图，也不等于全部地点都有完整任务。

| 导览片区 | 当前可观察内容 |
|---|---|
| 北部雪山 | 北垭口、雪坡、山脊、雪松与既有上山道路 |
| 西部峡谷 | 西岭峡谷、石拱、瀑布、水系与山间路径 |
| 西南湿地 | 林地湿地、湖岸、木栈桥与林间转弯 |
| 南部湖群 | 水面、湖岸和相连低地 |
| 东部沙地与湖盆 | 沙地、裸岩、浅色地表和湖盆 |
| 农田及风车磨坊 | 牵连道路、田埂、磨坊入口 |
| 两座城 | 青松城与赤沙城，差异化建筑和街区 |
| 中部林野 | 青樟林、鹿鸣坡、北松岭、青芒甸、日照坪等原野风貌 |

登记地点：青松城(-405,432)、赤沙城(405,432)、青樟林(-330,645)、鹿鸣坡(314,817)、北松岭(-334,1282)、青芒甸(-285,907)、日照坪(264,1130)、回风泽(-92,1430)（坐标为 x,d）。另外保留 8 处原计划平地，不与 8 登记点混同。木栈桥(-1062.2,-918)、磨坊(1343,1141)、北垭口(-302,2893)是已实走的代表线路。完整地图约束、场地坐标和设计细节见 [项目交接文档](docs/handoff.md)。

### 真实引擎实景

以下为项目实际地图导览、角色走测画面；不是概念图、AI生成图或新版本画面。六张均与已公开历史图册同一源文件的 SHA 一致，[实景图来源表](docs/media/readme/provenance.json)。

| 青松城（实际导览） | 赤沙城（实际导览） |
|---|---|
| ![青松城真实场景](docs/media/readme/pine-town.jpg) | ![赤沙城真实场景](docs/media/readme/sun-town.jpg) |
| 湿地林地（实际玩家走查） | 农田与磨坊（实际玩家走查） |
| ![湿地](docs/media/readme/wetland.jpg) | ![磨坊](docs/media/readme/windmill.jpg) |
| 西部谷地道路（实际玩家走查） | 北部雪山山脊（实际玩家走查） |
| ![西部道路](docs/media/readme/western-route.jpg) | ![雪山山脊](docs/media/readme/snow-ridge.jpg) |

- [5120×5120 全地图实际渲染图，北朝上（约11.3 MB）](docs/media/world-map-5120.jpg)
- [19 页全地图分区实景图册（PDF，约7.56 MB）](docs/media/world-atlas.pdf)
- [全图覆盖校验证据](qa/evidence/atlas_coverage.json) · [湿地/磨坊路径校验](qa/evidence/map_routes.txt) · [雪山校验](qa/evidence/snow_routes.txt)
- 更早完整470图地图实机图册、飞览、历史图像及原始帧请看 [完整历史地图归档](docs/archives/media-history.md)。

全地图图为 March 场景 5×5 个等比例正交分块合成，约 0.9765625 m/px；覆盖8个登记点与8块保留场地，不能把图册覆盖误当成整张地图逐点碰撞验收。

---

## 3. 玩家操作和当前游戏功能

本项目以原野/城镇探索、角色移动、已有能力战斗与旅途存档为基础。目前存在村庄邻近委托、时辰切换、原野技能/属性页等原型功能。以下键位按正式版本源码和游戏内键位指南整理；技能长按操控时部分数字键、鼠标会优先服务当前技能，并非所有键在每个场景都同时可用。

| 场景 | 按键 | 功能 |
|---|---|---|
| 基础 | WASD / 鼠标 | 移动、看向 |
| 基础 | 空格 / Shift | 跳跃、疾跑 |
| 原野 | Ctrl / Alt | 慢步、闪避 |
| 原野 | 鼠标左键 | 攻击 |
| 原野 | Q / E | 轻按施法或长按进行已有能力操控 |
| 原野 | 右键 / R | 取消操控或收剑（视当前状态） |
| 村庄 | V / E / N | 全景、接取邻近委托、推进时辰 |
| 村庄 | B | 前往试战 |
| 原野 | H | 返回村庄 |
| 界面 | Tab / U | 图鉴、技能界面，按相应页的提示选择能力 |
| 原野界面 | M / F1；K / F2 | 地图/状态显示；属性/角色预设 |
| 通用 | Esc | 暂停菜单、旅途小结、游戏设置、键位指南、开发者模式、退出 |

村庄走出城门会进入原野；在边界可按住 Shift 留在当前场景。遇到键位冲突请以游戏的 **Esc → 键位指南** 四页（移动战斗、御行操控、角色界面、村庄与原野）为准。

游戏设置已有音量、鼠标灵敏度和反向、镜头晃动、全屏、垂直同步及帧率限制（30–240 或不限）。帧率上限设为60不意味着显卡能持续达到60。

### 存档与恢复

- 正常旅途按已有自动/手动保存方式保存本地进度，暂停可查看当前会话状态。
- Windows 通常将 Godot `user://` 存放在 `%APPDATA%\Godot\app_userdata\Qinglan`，包含旅途、原野角色/图谱或设置文件。实际路径遵循 Godot 的用户数据目录。更新EXE前可自行备份该目录，不需要打包或公开玩家存档。
- 如需做测试，按后文隔离测试流程使用独立合成档，不随意删除真实角色状态。

## 4. 单机开发者测试模式（仅测试）

游戏开发阶段提供本地测试面板。**不是联机功能、正式奖励或对其他游戏的修改工具。** 默认关闭，联网预览不应开启该模式。

进入方式：**Esc → 开发者模式 → 进入离线测试**。选择所需测试开关后恢复游戏操作。

| 测试页 | 已有功能 |
|---|---|
| 角色 | 临时免伤、无限灵力/体力、恢复血量/灵力/体力；原野已有能力临时解锁及冷却重置 |
| 地图 | 测试飞行（WASD 移动、空格上升、Ctrl 下降、Shift 加速），原野10处预设传送 |
| 敌人与训练 | 原野普通狼、狼王、训练靶、测试目标清理；上限12。传送/刷怪/清理需要恢复游戏后执行，不删除原有敌人 |
| 观察 | F3 性能显示、F6 PNG截图、F7离线0.35倍慢动作、F8清洁画面；原野可记录/返回落脚点 |

地图/刷怪及部分能力为原野专有；截图位置为 `user://captures`。测试会话暂停正常存档写入，结束该测试后恢复临时状态、位置及正常对象；换场时释放测试隔离门。结束测试再正常保存，并在独立合成档上检查退出、重启时临时状态清空。详细验收见 [QA](qa/README.md)。

---

## 5. 版本管理及开发接手

| 分支/发行 | 用途 | 实际状态 |
|---|---|---|
| [现行公开主分支 main](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/main) | 浏览最新README、归档/QA说明及已打包版的运行源码 | 运行工程仍对应12/23正式版；后续主要添加文档、恢复工具与索引 |
| [snapshot-2026-12-23](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/snapshot-2026-12-23) | 固定的正式EXE源码基线 | 475个原运行文件，逐项恢复哈希一致 |
| [development-2026-12-24](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/development-2026-12-24) | 在后续本机开发源码上继续工作 | 469项与正式版相同，6个GDScript有更新；475项恢复校验；**无新EXE、未完整进行新版本GUI回归** |
| [archive-2026-12-24](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/archive-2026-12-24) | 程序化地图及历史开发工具/设计归档 | 供独立参考，不是新发行游戏 |
| [media-history-2026-12-24](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/media-history-2026-12-24) | 历史实机、旧地图图册、源视频、独有帧及额外代码图档 | 供独立查看、核验与还原，不是新发行游戏 |

12月24日后续脚本包括 commons.gd、duel.gd、runtime/conduct.gd、runtime/field_link.gd、runtime/field_wolf.gd、runtime/river_root.gd。选择开发分支之前先读该分支的 [开发快照说明](https://github.com/sefvcf/3d-zhongsheng-zhimen/blob/development-2026-12-24/docs/development-2026-12-24.md)。本次补传的完整正式 EXE 与原分卷、原正式快照一致，不代表已重编译12/24开发分支。

### 给第一次接手项目的开发者 / AI

1. 先选版本：复现已打包版用 main/正式标签，继续最新开发选 development-2026-12-24；两者不要混合覆盖。
2. 读 [项目完整交接](docs/handoff.md)、[地图及历史资料索引](docs/archives/index.md)、[构建流程](docs/build-windows.md)、[测试证据](qa/README.md)。
3. 在独立克隆恢复运行必需模型并逐项校验；不要先下载全部历史影像。本项目真正的 Godot 工程是 `outputs/Hamlet/Walk/` 而不是仓库根。
4. 使用 Boot 正常入口，运行时使用隔离测试档；先复现实际问题，根据原约束做可核验的改动。
5. 历史生成脚本、旧备份、截图和影片仅作参考，不直接运行覆盖现行地图/用户存档。多人功能与单机测试必须区分。参见 [更详细的历史资料与AI五步路线](docs/archives/media-history.md)。

### 源工程的恢复和运行（不是只玩 EXE 的必要步骤）

依赖：Git、Python 3.9 或更新版本、官方 **Godot 4.8.stable.official.6b1d9928d** 普通 GDScript 版（不需要 .NET）。需导出 Windows EXE 才另外安装与引擎完全匹配的官方导出模板。

克隆 main 对应已打包工程：

```powershell
git clone https://github.com/sefvcf/3d-zhongsheng-zhimen.git
cd 3d-zhongsheng-zhimen
```

如果要继续最新开发，在另一个独立目录克隆开发分支，不直接改正式工程：

```powershell
git clone --branch development-2026-12-24 https://github.com/sefvcf/3d-zhongsheng-zhimen.git Qinglan-development
cd Qinglan-development
```

两种运行源码均需同一份 [qinglan-source-models.zip（10个必需原始GLB）](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/qinglan-source-models.zip)，该文件255,681,254 B，SHA-256 `61b4ae7ab5d1a6199e84cd8a40fbbfa00034cd632563b5b87cdb1b23e38a9dde`。从当前克隆的仓库根执行，示例路径换成实际下载路径：

```powershell
python tools/restore_assets.py --archive "D:\Downloads\qinglan-source-models.zip"
python tools/restore_assets.py --verify-only
godot --path outputs/Hamlet/Walk --editor
```

等资源导入结束，按 **F5**。如果已安装并认证 GitHub CLI，可省略 --archive 自动下载模型。若 godot 命令找不到，使用已安装官方 Godot.exe 的绝对路径；通过 Godot 编辑器导入 `outputs/Hamlet/Walk/project.godot` 也可打开。

- 正常入口：`Boot.tscn` 和 `runtime/boot.gd`。
- 村庄：`Main.tscn`；原野及完整地图：`March.tscn`。
- 现行运行清单：[runtime-files.json](manifests/runtime-files.json)。模型还原后的475条文件曾在独立克隆进行完整大小/SHA验证；新开发分支也做过同项源码还原核验。
- 游戏导出默认内嵌 PCK；不要提交缓存 `.godot/`、已导入大模型缓存或本机存档。

### 自行构建 Windows EXE

完整细节、依赖模板 SHA、资源导入和隔离验收在 [docs/build-windows.md](docs/build-windows.md)。以下从已恢复模型的仓库根 PowerShell 执行，示例假定 `godot` 已加入 PATH。否则修改 `$Godot` 为自己的官方普通版 Godot 控制台路径。

```powershell
$ErrorActionPreference = 'Stop'
$Godot = 'godot'
$Project = (Resolve-Path 'outputs/Hamlet/Walk').Path
& $Godot --version
& $Godot --headless --path $Project --editor --import
if ($LASTEXITCODE -ne 0) { throw 'Godot 资源导入失败' }

$Preset = Join-Path $Project 'export_presets.cfg'
if (-not (Test-Path -LiteralPath $Preset)) {
    Copy-Item -LiteralPath 'docs/export_presets.windows.cfg' -Destination $Preset
}
$OutDirectory = Join-Path (Get-Location).Path 'dist'
New-Item -ItemType Directory -Force $OutDirectory | Out-Null
$Exe = Join-Path $OutDirectory 'Qinglan.exe'
& $Godot --headless --path $Project --export-release 'Windows Release' $Exe
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $Exe)) {
    throw 'Windows 导出失败'
}
Get-FileHash -Algorithm SHA256 -LiteralPath $Exe
```

安装官方 [4.8 stable 导出模板](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable)。已有导出配置请人工合并，避免覆盖自己的设置；保留必需的 JSON 和 gdshaderinc 打包过滤。普通玩家完全无需这些构建操作。新机器或改变源码后生成的 EXE 摘要可能与原正式快照不同，应单独命名和记录。

---

## 6. 已经验证什么，以及什么还没有完成

严格区分开发版本测试、当前独立发行包、历史地图测量。详细证据：[qa/README.md](qa/README.md)，[当前版交付与校验](docs/current-version.md)。

| 范围 | 实际确认结果 |
|---|---|
| 独立Windows正式游戏 | 实际发行 EXE 能启动 Boot 并正常关闭（退出码0）；484项嵌入资源校验前后未增删，最终仅更改一个HUD文案字节码。发行模板忽略外部 --script，因此没有把外部脚本当作完整正式包UI验收。 |
| 原工程离线测试 | 32项核心PASS：测试默认关、免伤、无限体力/灵力、11项已有能力临时可用、冷却恢复与结束测试恢复原状态。 |
| Main/March 图形实测 | 95条PASS断言（非95个互相独立用例），包含真实受击、能力施放、临时状态、存档门禁与切场恢复；最终退出阶段曾出现内存不足，不能标注全流程退出PASS。 |
| 世界工具 | 实际雪山预设传送安全着地，飞行升高约7.0 m后降落，生成普通狼/狼王/训练靶并清理，恢复原怪物与状态。 |
| 湿地与磨坊双向路线 | 四段总约1,294.11 m，512.01 m×2、135.03/135.06 m；最终走测0离地帧。 |
| 北部雪山 | 北垭口上下各608.76 m、0离地帧；12 m宽道路1,010个点无阻挡、原高度不变，54处露岩实际碰撞命中。 |
| 保留地 | 8块平地共10,056个采样点，未阻挡、原高度最大差0。 |

### 帧率：历史短场景样本，不是最低配置或稳定帧率保证

实际历史测量环境为 RTX 3050、1920×1080、Godot Forward+、4×MSAA、关闭帧同步。不同点位、取样时长不能直接比较；不是最低规格，也不是所有玩家设备表现。

| 历史场景短测 | 平均 FPS（特定样本） |
|---|---:|
| 湿地树林优化前 → 后 | 32.1 → 54.4 |
| 湿地栈桥优化前 → 后 | 35.7 → 51.9 |
| 后续 MapPass 湿地 / 栈桥 / 磨坊 | 53.4 / 51.5 / 123.4 |
| SnowPass 上坡 / 弯道 / 山脊 | 127.4 / 125.7 / 102.1 |
| 雪区另一轮上坡 / 弯道 | 98.2 / 96.9 |

[历史性能记录](qa/evidence/perf.txt)。湿地与栈桥短样本未稳定达到60 FPS，雪区运行间有波动。尚未验证全地图、各硬件、长时间压力、所有技能组合和完整生产级多人容量；上线或加承诺前必须在真实入口、隔离数据和相关硬件上重新验证。如有复现问题，提交版本、设备/驱动、分辨率、图形设置、场景和操作步骤，日志中先去掉个人路径及凭据。

---

## 7. 全部公开资料如何查找（按需要下载）

当前仓库包含完整源工程与三个分类发行；截至本次补传，三个发行共208件有效附件、16,566,468,561 B（约16.57 GB），207件在最新SHA下载索引中，索引文件自身另核验。用户只玩游戏时无需下载历史归档；开发者也只需先获取必要模型，其他按任务逐类下载。

| 分类 | 位置与覆盖 |
|---|---|
| 正式游戏 | [完整单EXE](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/Zhongsheng-Zhimen-Windows-x64.exe)，原8分片保留备选 |
| 正式运行必需模型 | 正式发行中的 qinglan-source-models.zip（10个源GLB） |
| 现行地图 | 本仓库 docs/media 的全图和19页实景图册，项目交接文档与QA |
| 历史程序化地图源 | 12/24补充归档 Procedural-Map-History.zip：276个可独立恢复路径、109个伴随路径引用，地形/植被/水系/道路及测量 |
| 历史美术源 | Game-Art-Source-Archive.zip：Blender等原资料、建造与资源生成过程；同SHA文件只记引用 |
| 早期玩法源码与图 | GameplayHistory-SourceAndStills.zip，与美术归档联合868条路径索引，独立恢复861份去重复文件 |
| 旧开发设计/工具 | categorized-development-tools-and-design-v2.zip：404份历史工具、设计与测试摘要，另有筛选清单 |
| 历史地图与玩法影像 | [媒体发行](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/media-history-2026-12-24)：47部玩法历史录像、34部无声地图影片、470原图离线图册、2400张独有原始帧、1895额外图像/索引成员41包 |
| 其他源码/隐私安全补充 | Historical-Geometry-and-Code-v2.zip、脱敏历史地图画面和角色/HUD截图、测试摘要及早期AI交接文档；媒体发行提供 |
| QA、许可证与构建 | qa/README.md、qa/scripts、qa/evidence、docs/third-party、docs/asset-rights.md、docs/build-windows.md |

详细目录与逐文件 SHA：[分类成果索引](docs/archives/index.md) · [历史影像恢复指南](docs/archives/media-history.md) · [机器可读地图目录](manifests/archives/media/MapMediaCatalog.json) · [最新总下载校验清单](manifests/archives/download-catalog.json)。

### 一键按类别下载与校验

可以先不下载，查看各类文件件数和总字节：

```powershell
python tools/fetch_project_archives.py
```

只下载完整正式版 EXE 到指定文件夹（无需8分片），示例：

```powershell
python tools/fetch_project_archives.py --category playable-windows-direct --dest "D:\Qinglan"
```

原 `playable-windows` 类别仍表示八分片及恢复工具，不要重复同时选择这两种下载方式。需要完整模型用类别 `runtime-models`；想看地图历史影片/图档参照 [媒体类别表](docs/archives/media-history.md) 指定类别。可重复添加 --category，支持失败后续传和SHA校验，不覆盖不同的已有文件。

不克隆源码也可从[历史媒体发行下载工具](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/media-history-2026-12-24/Fetch-ProjectArchives.py)和[最新下载校验清单](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/Download-Catalog-Latest.json)，同目录运行：

```powershell
python Fetch-ProjectArchives.py --catalog Download-Catalog-Latest.json
```

然后显式指定 --category 和 --dest 才真正下载。历史媒体归档的原 Download-Catalog.json 保留原发布时点清单；新增直下载EXE以本页的最新清单为准。详细每个分片恢复命令及覆盖范围见[历史影像恢复指南](docs/archives/media-history.md)。

---

## 8. 常见问题

**下载后双击失败？**  
核对下载的是完整 EXE（不是 ZIP 或 part 文件），字节数和SHA必须完全匹配；确保系统为Windows x64，有足够空间及兼容的图形驱动。重新下载或使用分片恢复的同一正式EXE。不要绕过系统的安全警告。

**源码导入时报 GLB / 资源不存在？**  
先在仓库根恢复 qinglan-source-models.zip，再执行 restore_assets.py --verify-only。不要从历史包拿不同SHA的旧模型覆盖。完整依赖清单是 manifests/runtime-files.json。

**游戏运行正常但导出失败？**  
自行打包与直接玩无关。核对Godot完整版本与导出模板，保留导出配置中的原始JSON、gdshaderinc包含规则。参考 [构建指南](docs/build-windows.md)；不要直接用旧缓存当构建成功。

**帧率低或场景切换内存不足？**  
关闭其他大图形测试窗口，先在游戏设置中试较低帧率上限、合适窗口模式并保留显卡驱动正常。记录真实点位、分辨率和帧时间，不凭历史平均FPS保证硬件表现。QA测试退出阶段已观察过内存不足，当前需要继续覆盖验证。

**档案太多、不知道下什么？**  
只玩，请选择完整 EXE。开发先取 runtime-models，历史资料按类别选；无需下载超过十余GB媒体才能开始。每个历史档案都有恢复清单，不盲目解压到现行工程。见 [AI五步路线与分类指南](docs/archives/media-history.md)。

---

## 9. 协作约定、权属与隐私

- 先选择对应版本和开发分支。开发工作建议在独立分支进行，以可阅读提交及实际复测结果提交评审，不直接覆盖他人工作或移动正式版本标签。
- 地图优化不得擅自覆盖原地图25 km²范围、既定地貌与预留平地。历史脚本、回退文件、模型制作资料要在独立目录审查后使用。
- 用合成测试档验证新功能及恢复逻辑；不提交真实玩家存档、账户凭据、私人文件路径或日志中的真实网络标识。大型素材沿用分块/清单校验，不把导入缓存或重复副本直接提交Git。
- 本仓库公开可下载不等于项目全部代码、美术、角色模型或UI授予开源、商业使用、再许可或再分发许可。原型UI和部分模型的最初权属链仍待补证。独立来源未确认的概念参考图、外部原始UI资料、私密原件保持本地；脱敏副本及同SHA去重引用详见对应清单。
- Godot引擎自身使用MIT，见 [Godot许可证](docs/third-party/Godot-LICENSE.txt) 和 [引擎组件声明](docs/third-party/Godot-component-notices.json)。其许可不自动延伸至游戏源代码/模型/美术。使用或传播前请阅读 [资产权利说明](docs/asset-rights.md)。

**项目导航：** [正式版发行](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/tag/snapshot-2026-12-23) · [最近源码分支](https://github.com/sefvcf/3d-zhongsheng-zhimen/tree/development-2026-12-24) · [项目交接](docs/handoff.md) · [构建](docs/build-windows.md) · [QA与实际证据](qa/README.md) · [完整分类目录](docs/archives/index.md) · [历史媒体](docs/archives/media-history.md)
