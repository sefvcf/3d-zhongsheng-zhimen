# QA / 回归验收指南

本目录只归档项目的测试方法与筛选后的项目证据，不包含玩家存档、用户数据、机器信息、构建临时目录或账号信息。历史结果说明已执行的测试范围；它不是对每个提交或全部地图的自动保证。

## 1. 现行工程与隔离原则

Godot 4.8 工程位于 `outputs/Hamlet/Walk/project.godot`，发行版默认 `Boot.tscn` 根据角色存档进入 Main 或 March；后者为完整原野。当前离线开发者模式用于**自有游戏本地测试**，不允许在联机状态启用。

- 正式项目名 `Qinglan` 对应玩家本地数据。所有会进行测试写入的 QA 必须在独立项目副本与独立 APPDATA（Windows）运行。
- 不使用正式玩家的任何存档作为测试样本。生成合成角色，核验关测试、切场景和重开之后没有临时进度。
- 测试脚本不进入发行 PCK；正式发布不依赖它们。外置脚本的 guard 和运行时逻辑的离线限制不是同一回事。
- 不同时运行多个图形测试。实际曾在大场景退出阶段出现内存不足；必须如实记录失败阶段，不把前段 PASS 等同正常退出。
- 不直接运行旧地图生成器或安装器；可能覆盖后来交付的地形及场景。

## 2. 已验证结果

| 对象 | 实测结果 | 证据 |
|---|---|---|
| Dev33 内存资源及能力 | 32 项 PASS：默认关闭、正常限制仍生效、免伤、无限体力冲刺/闪避与无限灵力消费、11 个已有能力临时可用、冷却重置、补满、会话退出恢复角色位置/状态/背包/UI。测试没有持久能力解锁。 | `evidence/core.txt` |
| Dev33 图形 Main/March | 95 项断言 PASS。真实 Main 敌人攻击，真实 March 受击、临时能力、实际施法、过热归零；自动存档、暂停菜单手动存档与灵力图谱写入均被测试隔离。切换场景释放隔离门、恢复原状态。最终退出时发生引擎内存不足，退出不是 PASS；重新读取隔离存档，期待文件的原始字节一致。 | `evidence/scenes.txt` |
| Dev33 世界动作 | 真实 March 中雪山传送后着地；飞行上升约 7.0 米，可降落；依次生成普通狼、狼王、训练靶；清理后原始怪物数量/血量/显隐/变换恢复，经最终世界测试 PASS。 | `evidence/world.txt` |
| 真实独立 Windows 发行包 | EXE 可启动默认 Boot，并经正常窗口关闭返回退出码 0。release 模板忽略外置 `--script`，所以不能把外置测试当作正式发行包自动 UI 验收。安装前后一致性检查：484 项包条目，无增删，最终补丁仅改变预期 HUD 字节码。 | `evidence/release.txt`，正式版本仍需手动菜单/原野和独立存档测试 |
| 湿地/磨坊地图 | 原玩家双向通行：湿地 512.01 m×2、磨坊 135.03/135.06 m；四段离地帧 0；8 个保留场地 10,056 点无遮挡、高程差 0。 | `evidence/map_routes.txt` |
| 雪山地图 | 原玩家上、下山各 608.76 m，离地帧 0；12 m 宽道路 1,010 点无障碍、与原地形高程差 0；54 个露岩面有碰撞；8 个保留场地 10,056 点无遮挡、高程差 0。 | `evidence/snow_routes.txt` |
| 25 km² 全地图覆盖 | 5,000 m × 5,000 m，5120² 像素，5×5 个等比例正交分块，平均边缘差 3.106 个 8 bit RGB 单位，与独立整图亮度相关度 0.99109。覆盖 8 处登记地点及 8 块场地，不等于全图逐点可通行。 | `evidence/atlas_coverage.json` |

### 性能口径（仅历史地图短样本）

按原生 1920×1080、Forward+、4× MSAA 实测，帧同步关闭。地图几何走查使用固定物理步长时不能用它的帧数声称实时 FPS。不同点位与时长不是完全可比数据。

|样本|平均 FPS|
|---|---:|
|湿地树林优化前/后|32.1 / 54.4|
|湿地栈桥优化前/后|35.7 / 51.9|
|MapPass：湿地/桥/磨坊|53.4 / 51.5 / 123.4|
|SnowPass：上坡/弯道/山脊完整短采样|127.4 / 125.7 / 102.1|
|SnowPass：另一轮上坡/弯道短采样|98.2 / 96.9|

原始数值摘录在 `evidence/perf.txt`，包括样本帧时 P95。湿地/栈桥未稳定 60 FPS；雪区运行间波动明显；未验证正式新版本全域、多人并发、不同设备的真实性能。视觉证据优先看实际场景图，不以概念图替代。

## 3. 本地重放方法（Windows PowerShell）

下面命令从仓库根目录执行。需事先安装正确的本地 Godot 4.8，并在当前 shell 将其可执行文件绝对路径写入 `GODOT_EXE` 环境变量；示例不假定用户安装目录。归档目录如果不叫 `qa`，只修改 `$QA` 一项。

~~~powershell
$Repo = (Get-Location).Path
$Walk = Join-Path $Repo 'outputs/Hamlet/Walk'
$QA   = Join-Path $Repo 'qa'
$Godot = $env:GODOT_EXE
if (!(Test-Path -LiteralPath $Godot -PathType Leaf)) { throw '请设置 GODOT_EXE' }
if (!(Test-Path -LiteralPath (Join-Path $Walk 'project.godot'))) { throw '项目缺失' }
& $Godot --version
$Scratch = Join-Path ([IO.Path]::GetTempPath()) ('repo-qa-'+[GUID]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $Scratch | Out-Null
$Trial = Join-Path $Scratch 'project'
Copy-Item -LiteralPath $Walk -Destination $Trial -Recurse
$ConfigPath = Join-Path $Trial 'project.godot'
$Config = Get-Content -LiteralPath $ConfigPath -Raw
if ($Config -notmatch 'config/name="Qinglan"') { throw '项目名不符，请核查' }
$Config = $Config.Replace('config/name="Qinglan"', 'config/name="QinglanDev33RepoQA"')
[IO.File]::WriteAllText($ConfigPath, $Config, [Text.UTF8Encoding]::new($false))
# 仅当前 PowerShell 环境及其子进程使用此目录。
$OriginalAppData = $env:APPDATA
$env:APPDATA = Join-Path $Scratch 'repo-qa-data'
$env:DEV33_QA_ISOLATED = '1'
New-Item -ItemType Directory -Path $env:APPDATA | Out-Null
Push-Location $Trial
try {
  # 先离线导入本地资产（项目副本）。
  & $Godot --headless --import --quit
  if ($LASTEXITCODE -ne 0) { throw '导入失败' }
  # 真实内存资源检查；这里不加载大型图形场景。
  & $Godot --headless --script (Join-Path $QA 'scripts/CoreTest.gd')
  if ($LASTEXITCODE -ne 0) { throw 'CoreTest 失败' }
  # 在独立进程对比青岚溪谷桥上三档画质。仅改动隔离副本的设置。
  & $Godot --resolution 1280x720 --disable-vsync --script (Join-Path $QA 'scripts/VillageQuality.gd')
  if ($LASTEXITCODE -ne 0) { throw 'VillageQuality 失败' }
  # 独占图形窗口，实际加载 March，不加 -- 或任何游戏参数。
  & $Godot --resolution 960x540 --disable-vsync --script (Join-Path $QA 'scripts/WorldTest.gd')
  if ($LASTEXITCODE -ne 0) { throw 'WorldTest 失败' }
} finally {
  Pop-Location
  $env:APPDATA = $OriginalAppData
  Remove-Item Env:DEV33_QA_ISOLATED -ErrorAction SilentlyContinue
}
~~~

这些为从已执行版本整理出的测试脚本，额外增加了隔离 guard；尚未在 Git 归档路径重新跑一遍。若 Godot 把另一个应用名称绑定到用户目录、资产导入失败或测试条件不符，应先核对路径，而不是取消 guard。测试结束后可在系统临时目录检查日志与合成档；人工确认再清理。

地图专用测试依赖项目相对路径。保留 `outputs/World25/Atlas`、`MapPass`、`SnowPass` 与对应脚本/路线资源；在同样隔离的完整目录副本里进入 `outputs/Hamlet/Walk`，再运行：

~~~powershell
& $Godot --headless --fixed-fps 60 --quit-after 22000 --script '../../World25/MapPass/Walk.gd'
& $Godot --headless --fixed-fps 60 --quit-after 50000 --script '../../World25/SnowPass/Walk.gd'
~~~

预期输出 `ROUTE` / `FIELDS`，雪区另查 `RELIEF` / `CORRIDOR` / `TALUS`。若归档未包含相应脚本或输入，应记为不可重放，不用不同脚本冒充。复测性能需独立使用相应 Perf.gd、保证同设置和走向、记录实际帧间隔与采样时长。

## 4. 发布前检查清单（手动，单独使用合成角色）

1. 从正式包开启独立 APPDATA，默认 Boot 进入与存档一致的 Main 或 March；测试开关默认全关。不要用外置 `--script` 模拟正式发布。
2. Esc → 开发者模式 → 进入离线测试。依次验证无敌、无限灵力/体力、临时解锁能力，再验证恢复与冷却。村庄中不显示原野才可用的能力和刷怪/传送。
3. 原野地图与敌人页：选择预设地点，恢复游戏后落地；飞行升降；生成两种测试敌人和训练靶，清理后普通敌人仍存在。
4. 测试中改变角色状态和技能槽、尝试自动及手动保存。关测试后检查位置、角色、背包、技能槽等恢复。关闭与重新启动，测试开关全关；比较原始基线角色和图谱文件字节。必须是合成档，不拿真实玩家存档做破坏性检查。
5. 联机预览不允许启用角色/地图/刷怪类离线工具。不要为验证绕过边界。发布版本只要上述真实 UI 检查未完成，应明确记为未验证。
6. 交付报告保留版本标识、实际测试范围、结果与负结果。不提交日志中的本机路径、设备标识、临时角色内容或账号信息。
