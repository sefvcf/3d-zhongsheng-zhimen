# 当前版本交付与校验

[直接下载完整 Windows x64 正式版 EXE](https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/snapshot-2026-12-23/Zhongsheng-Zhimen-Windows-x64.exe)。它是桌面已校验正式版的逐字节副本，仍为 781,721,032 B，SHA-256 ec62a93f73eb9cba6f985ea697424eeddd93d23fe65e0eb5dabd9874904f938b；无需 Godot 或分片合并。八个原分片和恢复工具继续保留为备用。

此版本提供可运行的 Windows x64 单文件游戏，以及可完整还原的 Godot 4.8.0 稳定版开发工程。当前交付不依赖历史视频、历次地图飞览、旧版模型或以往版本归档。

| 内容 | 说明 |
|---|---|
| Windows 游戏 | 正式版单个 EXE 为 781,721,032 字节，SHA-256 为 `ec62a93f73eb9cba6f985ea697424eeddd93d23fe65e0eb5dabd9874904f938b`。可直接下载完整 EXE；无法直接下载时按发行说明取得并核验8个分片再合并。 |
| 项目源码 | 当前 Godot 工程见 `outputs/Hamlet/Walk`。 |
| 当前项目必要的大模型 | 10 个源 GLB 放在 `qinglan-source-models.zip` 中；255,681,254 字节，SHA-256 为 `61b4ae7ab5d1a6199e84cd8a40fbbfa00034cd632563b5b87cdb1b23e38a9dde`。不要当成可选历史素材。 |
| 完整性 | 已从 GitHub 重新克隆并用源模型包还原；与原工程对照，475 个文件的尺寸和 SHA-256 均匹配。 |
| 使用说明 | 运行游戏后按 Esc → 开发者模式 → 进入离线测试。原野内开启临时能力、传送和测试目标；退出后不保留测试状态。 |

来源确认：发布的 EXE 是工作目录中已校验的桌面「正式版」文件的逐字节副本，不是调试版或启动器。原始实机包已验证原野、面板、生成与重开清空；正式版仅调整训练靶血条名称。两包中 484 个内嵌资源只有这一个 HUD 脚本不同。

引擎及组件许可证见 [Godot 主许可证](third-party/Godot-LICENSE.txt) 和 [第三方组件声明](third-party/Godot-component-notices.json)。这些许可证不等于项目源美术、角色、UI 或游戏代码的整体开源授权。
