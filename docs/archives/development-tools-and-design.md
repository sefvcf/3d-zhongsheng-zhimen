# 开发工具及设计资料（历史参考）

不是运行项目。不要对正式目录运行旧 build、回退、重烘、安装或网络测试脚本。现行源码独立交付。早期美术/玩法资料引用各自归档，不重复复制。

## 12月24日相关测试摘要
仅从指定阶段日志提炼明确结果；非当前正式版完整回归。原始网络/调试日志不纳入公开归档。

- work/Hud34/host.log
  - Two test peers disconnected as expected.
- work/Hud34/send.log
  - CHECK { "remote": true, &"sent": true, "own": true, &"interrupt": true, &"hurt": true }
- work/Re35/host.log
  - Two test peers disconnected as expected.
- work/Re35/send.log
  - CHECK { "remote": true, &"sent": true, "own": true, &"interrupt": true, &"hurt": true }
- work/Heat36/host.log
  - Two test peers disconnected as expected.
- work/Heat36/send.log
  - CHECK { &"sent": true, "own": true, &"interrupt": true, &"hurt": true }
- work/Heat36/view.log
  - Cooldown/heat test displayed 37%.
- work/Edge37/host.log
  - Two test peers disconnected as expected.
- work/Edge37/send.log
  - CHECK { &"sent": true, "own": true, &"interrupt": true, &"hurt": true }
- work/Edge37/view.log
  - Cooldown/heat test displayed 38%.
- work/Cover38/compare.log
  - CHECK 277/277 local 277 rock rays 236
- work/Cover38/host.log
  - Two test peers disconnected as expected.
- work/Cover38/send.log
  - CHECK { &"sent": true, "own": true, &"hurt": true, &"interrupt": true }
- work/Cover38/view.log
  - Cooldown/heat test displayed 38%.
- work/Sweep39/host.log
  - Two test peers disconnected as expected.
- work/Sweep39/send.log
  - CHECK { &"sent": true, "own": true, &"interrupt": true, &"hurt": true }
- work/Sweep39/view.log
  - Cooldown/heat test displayed 37%.

## 权属及个人数据隔离
原型 UI 原始数据、提示文本、外部 PSD/图标、可能含个人绝对路径或凭据的内容不发布。UIProto 整份早期报告因外部原型来源未确认而隔离；地图资料由独立分类处理。占位符需自行配置，未重建原作者私人路径。

见 manifest.json：原路径、原/存储 SHA、状态与排除理由。
