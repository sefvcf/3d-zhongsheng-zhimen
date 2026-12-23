# Windows 构建与本地验收

## 依赖

- 正式地图项目使用普通版 Godot 4.8，已安装版本识别为 `4.8.stable.official.6b1d9928d`。
- 建议下载与该 Godot 版本严格匹配的官方导出模板，同版本、普通 GDScript 版（不是 .NET）。
- 官方 [4.8-stable 发布资源](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable)：`Godot_v4.8-stable_export_templates.tpz`，1,351,038,273 字节。官方发布 API 公布 SHA-256 为 `B8469C093E25FAB3B78C8E3E12474CD962550116BA363EAC7BB83ADC9C730C78`。已有下载按该 SHA 完整验证并提取了 Windows x86_64 release 模板（104,544,768字节，SHA-256 `582330ED96D4981BC408E6DB5CF2C46033C5E46C43254F229A6AB1EE1711F9EB`，PE Machine=0x8664）。
- 模板与引擎本体不提交仓库。可用 Godot 编辑器的「管理导出模板」安装官方 TPZ，或使用自定义模板；不要用网页来历不明的 EXE、不要关闭系统安全功能。

## 构建和导出

从仓库根运行 PowerShell：

```powershell
$ErrorActionPreference = 'Stop'
$Godot = 'godot'  # 若 PATH 未配置，改为官方 Godot 4.8 的 console.exe
$Project = (Resolve-Path 'outputs/Hamlet/Walk').Path
& $Godot --version
& $Godot --headless --path $Project --editor --import
if ($LASTEXITCODE -ne 0) { throw 'Godot 资源导入失败' }
```

项目包含必须作为原始文件打包的 `*.json`，并需要 `*.gdshaderinc`；保留预设中的显式 include_filter。

使用 [可移植 Windows preset](export_presets.windows.cfg) 作参照：若工程未配置 Windows Release，先复制到项目中的 `export_presets.cfg`；若已有预设，请比较和合并而非盲目覆盖。该预设默认走官方标准模板目录，避免依赖曾用于某台机器的绝对模板路径。也可在编辑器 Windows Desktop 的 Custom Template/Release 中选择自己已验证的官方 release EXE。

```powershell
$Preset = Join-Path $Project 'export_presets.cfg'
if (-not (Test-Path $Preset)) {
    Copy-Item -LiteralPath 'docs/export_presets.windows.cfg' -Destination $Preset
}
$OutDirectory = Join-Path (Get-Location).Path 'dist'
New-Item -ItemType Directory -Force $OutDirectory | Out-Null
$Exe = Join-Path $OutDirectory 'Qinglan.exe'
& $Godot --headless --path $Project --export-release 'Windows Release' $Exe
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $Exe)) { throw 'Godot 导出失败' }
Get-FileHash -Algorithm SHA256 -LiteralPath $Exe
```

默认内嵌 PCK，不需要把项目源码一并放入游戏目录。若采用 D3D12、ANGLE 或自定义架构，需要另行确认对应运行库，本预设面向原项目 Windows x64。产物为本地未签名 EXE，Windows 可能给出安全提示；使用可信的本地构建并核验摘要，不应绕过系统警告。

## 验收步骤

1. **资源导入**：检查加载错误，特别是运行时 JSON、地形 `.res`、贴图、GLB 资源和脚本。旧导出缓存必须能重建；不能依赖个人机器上的工作目录。
2. **正常 GUI**：以游戏 EXE 双击从 Boot 进入对应村庄/原野；使用隔离环境或新测试账户做 QA，不改真实玩家正常存档。正式存档走 Godot 的 `user://`，不要提交用户数据至 Git。
3. **离线开发模式**：开启角色测试项，验证实际移动/体力与能力行为而不只看选项；退出测试后复查角色、位置、背包、能力和保存恢复正常。测试当前已有技能与对象，非所有玩法完成验收。
4. **原野地图页**：验证飞行上升与下降、预设传送安全落点、普通狼与狼王、训练靶以及清理测试生成物；模式结束后恢复原始对象，不能将测试对象保存到正式正常状态。联机页面绝不能启用本地单机测试项。
5. **地图路线与性能**：从村庄/原野可定位到北垭口、湿地桥和磨坊。按原配置检查实际碰撞与道路连续性，保留预留平地。性能测试记录硬件、分辨率和抗锯齿等设置；不要只用静态贴图证明可玩性。

## 已验收及限制

现有本地工作记录显示：官方 Windows x64 release 模板和最终导出文件已完成校验；实际地图及单机开发工具已经过开发阶段测试，核心离线函数、已存在能力解锁、数值与角色状态隔离、自动保存/手动保存门禁、恢复流程和世界工具测试具备确认记录。世界工具测试退出时曾报告一个字体 RID 释放警告；这不等于对象生命周期、显存或持续运行的所有问题已消除。最终包资源条目检查无新增/删除，确认过的最后修改为 HUD 文案；其余资源与前次验证包一致。

尚未确认：跨操作系统/驱动的兼容性、全部场景与所有能力组合、长期压力稳定性、完整多人容量和生产网络部署。历史地图实测的FPS仅为具体机器与局部场景短样本，不代表正式最低帧率保证。
