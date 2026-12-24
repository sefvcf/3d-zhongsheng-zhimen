# 两份已有历史归档 · 校验与恢复

此索引只针对已有的 Game-Art-Source-Archive.zip 和 GameplayHistory-SourceAndStills.zip；不包括未上传的录像 ZIP、源片或分卷。

| 文件名（下载后保持） | 字节 | SHA-256 | GitHub 资产 ID |
|---|---:|---|---:|
| Game-Art-Source-Archive.zip | 437702809 | 4bfc7f3e04ea189aabc7d8e3b38b29ba8c0511a5ecff02944bea01d88dcfcac3 | 928325402 |
| GameplayHistory-SourceAndStills.zip | 110444780 | 27a1bac92a25b4885dea3ef5a69f1b693ed66af7b4bae9a8723d07a141e82ea4 | 928321515 |

真实 Release tag：snapshot-2026-12-23。ExistingArchiveIndex.json 内列有相应仓库下载 URL、实际文件名和每条恢复路径。美术 248 个源路径中，229 个实际存储、5 个归档内去重、14 个与单独交付的运行工程文件完全一致；3 项本机路径去标识、1 项便携候选脚本明确使用归档内版本，不宣称恢复被去除的原信息。历史实景/源码 573 个实际存储成员、47 条 SHA 一致的去重别名。筛选日志保留 .filtered.txt 后缀，不能当完整原始日志。两份共同索引共 868 条路径记录；全部是项目相对路径，7 个跨包共同目标内容一致，无不一致重名。

这不是现行运行工程。许可未确认的角色/UI 及衍生画面需要明确公开再分发授权；文件存在或哈希相符不是许可证。

使用 Python 3 标准库，无网络。仓库工具默认读取 manifests/archives/ExistingArchiveIndex.json。在仓库根可用 tools/Restore-ExistingArchives.py；如果单独把脚本及清单移到下载目录，额外指定 --index ExistingArchiveIndex.json。两个 ZIP 在当前目录时，默认只验证：

    python tools/Restore-ExistingArchives.py

如有另行交付的运行工程根目录，同时校验 14 个运行工程去重别名：

    python tools/Restore-ExistingArchives.py --runtime-root <运行工程根目录>

不要在运行工程覆盖恢复；单独创建恢复目录，再执行：

    python tools/Restore-ExistingArchives.py --output <已创建恢复目录> --runtime-root <运行工程根目录>

工具先核验 ZIP 整体、每个成员 SHA 再写。同名同内容跳过，异内容拒绝覆盖。缺少运行工程时仅标记相应别名待恢复，不猜测内容。脚本不运行游戏、不联网。