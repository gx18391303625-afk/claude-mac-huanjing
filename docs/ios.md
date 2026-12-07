# iPhone / iPad（iOS）说明：本仓库范围之外

> ⚠️ macOS 的 fail-closed 方案依赖 LuLu 的**按程序防火墙**与 macOS 网络扩展，iOS 上不成立。
> iOS 只能做「出口与环境一致」和代理客户端层面的泄漏防护，**不承诺代理断开时浏览器/App 不回落直连**。
> 本页未在 iOS 上逐项验证，仅作流程参考；不同 iOS / App 版本设置项名称可能不同。

## iOS 能做什么

1. **代理客户端（如 Shadowrocket iOS）**
   - 导入**自己的**订阅/节点，选中美区节点
   - 打开「按需连接 / On-Demand」（断线自动重连）
   - 设置里若有 UDP/STUN 相关开关，打开 **Disable STUN**（版本不同名称可能不同）
   - 路由模式选「全局代理 / 所有网络」
2. **系统时区与语言/地区**
   - 设置 → 通用 → 日期与时间：时区与出口一致（关自动设置）
   - 设置 → 通用 → 语言与地区：地区 `United States`、首选语言 en-US（界面语言可保留中文）
3. **iCloud 私密转发**
   - 若与代理冲突可关闭；不要和代理同时开启导致解析路径混乱
4. **DNS**
   - 交给代理客户端接管即可，不需要安装描述文件
5. **验收**
   - 出口：Safari 打开 `https://www.ipify.org` 应为美区 IP
   - **IPPure（ippure.com/claude）**：看 WebRTC 不泄漏、DNS 解析器全在海外
   - **CheckCC（checkcc.org）**：控制项（时区/语言/Intl/时区偏移/WebRTC/DNS）应为 +0；剩余扣分通常是机房 IP、字体/Emoji
   - claude.ai 能正常打开并登录

## iOS 不能做什么

- **无法按程序阻断**浏览器 / Claude App 的直连（没有 per-app firewall）→ 代理断开时 iOS 可能回落直连；「断线不回落」只能靠代理客户端自身的 On-Demand / 全局路由
- 无法像 macOS 那样要求浏览器只走 `127.0.0.1` 代理
- Claude iOS App 的遥测/网络不能像桌面版那样按程序隔离
- 不能运行仓库里的 `scripts/verify.sh`（终端环境不存在）

## iPhone 上的建议顺序

1. 安装代理客户端 → 导入自己的美区节点 → 选全局路由 → 开按需连接
2. 设好时区、地区、语言（与出口一致）
3. 若客户端有 Disable STUN，打开
4. Safari 跑 IPPure + CheckCC，记录基线
5. 换节点/系统升级/App 升级后复测

## 提醒

- 节点、订阅、账号信息不要写进仓库、截图或聊天
- iOS 上的「防泄漏」主要是 STUN/WebRTC 与 DNS；**断线兜底做不到 macOS 那种程度**，这一点要心里有数
- 本页只用于自查自己的网络与隐私配置；不保证账号状态
