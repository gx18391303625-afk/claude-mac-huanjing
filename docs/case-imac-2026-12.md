# iMac 实测案例（2026-12，脱敏）

> 配套 `docs/checklist.md`（怎么做）与 `docs/verification.md`（怎么算做好了）。
> 本文只记录一次 iMac 上的真实执行过程、自动化方式和踩到的坑，方便下次复现。
> 所有 IP 用 `<US-EXIT-IP>` 代替，不含账号、节点、订阅信息。

## 环境

- Apple Silicon iMac，macOS 27.x（Apple M3 / 8 GB）
- 代理：Shadowrocket for Mac（全流量 TUN + 系统 HTTP/HTTPS 代理 `127.0.0.1:1082`）
- 防火墙：LuLu 4.6.0（官方 DMG，签名/公证已校验）
- 浏览器：Chrome 158、Safari
- Claude 桌面版 18.x

## 执行顺序

1. 克隆仓库 → 先跑 `bash scripts/verify.sh <US-EXIT-IP> America/Los_Angeles`
2. 系统层：时区 / 地区 / 语言偏好与出口一致（America/Los_Angeles / en_US / en-US）
3. Shadowrocket：设置 → UDP → 打开 **Disable STUN**
4. LuLu：安装 → 用户批准安全扩展 → 关闭两个全局放行 → 加 Block 规则 → 断线兜底
5. 国内应用补 Allow 规则（见下）
6. 验收：verify.sh + STUN 探测 + Claude 连接 + IPPure/CheckCC

## 关键实测 1：STUN 泄漏定位

- 症状：Chrome 的 WebRTC srflx 候选里同时出现代理出口 IP 和**真实宽带 IP**
- 定位：用 Python 直接给各 STUN 服务器发 binding 请求、解析 XOR-MAPPED-ADDRESS，逐台比对：
  - Google / Cloudflare / 芒果 / 小米 → 返回代理出口 IP（正常）
  - 某中国视频站 STUN → 返回真实宽带 IP（泄漏点：该域名走了直连规则）
- 处理：Shadowrocket 打开 **Disable STUN**
- 复测：五台 STUN 全部无响应；Chrome srflx 候选 = 无（只剩 mDNS host）
- 代价：依赖 STUN 的视频通话/游戏类应用可能异常，需要时临时关闭该开关

## 关键实测 2：Chrome 资料与自动化

- Chrome 有多个资料时，启动会弹 **「Who's using Chrome?」** 资料选择页，自动化会被挡住
  → 先手动选一次资料，或在 Chrome 设置里关闭 `Show on startup`
- macOS 26/27 的隐私保护会让终端/自动化进程读不到
  `~/Library/Application Support/Google/Chrome`、Safari 数据、以及第三方 App 的 Group Container
  → 需要给终端 / DSH「全盘访问」，或**改用临时资料**做验证（推荐后者，不动用户资料）
- Chrome 136+ 对**默认资料**禁止 `--remote-debugging-port`；用临时 `--user-data-dir` + CDP 验证：
  - 系统字体/时区/语言/WebRTC 结论与真实环境一致
  - `navigator.language`、`Accept-Language`、srflx 候选都能直接读到

## 关键实测 3：LuLu

- 安全扩展必须在系统设置里由**用户本人**批准（管理员密码/指纹）；批准后还要回 LuLu 完成 onboarding
- 规则（出站，Block 任意地址任意端口）：
  - `/Applications/Google Chrome.app/Contents/*`
  - `/Applications/Safari.app/Contents/*`
  - `com.apple.WebKit.Networking.xpc`（Safari 的真正联网进程）
  - `/Applications/Claude.app/Contents/*`
- 设置：关闭 `Allow Apple Programs`、`Allow Already Installed Programs`；保留 `Allow DNS Traffic`、`Allow Localhost Traffic`
- 自动生成的 `Chrome Helper (Aperitif)` Allow 规则建议 **Disable Rule**（避免绕过 Block）
- 验证分两层：
  1. 代理在线：Chrome 仍能打开网页（走 localhost 代理），国内网站也正常
  2. 代理断开：浏览器应报错而不是直连成功
- 用 AppleScript / Accessibility 可以自动点大部分界面，但**系统扩展批准与管理员密码必须用户操作**

## 关键实测 4：国内应用放行

LuLu 关闭全局放行后，国内应用首次联网会弹窗；建议提前加 Allow：

| 应用 | 进程 / 路径 |
|---|---|
| 微信 | `WeChat`、`WeChat.app/Contents/MacOS/WeChatAppEx.app`、`XPlayer.app` |
| 飞书 | `Feishu`、`Feishu Helper` |
| WPS | `/Applications/wpsoffice.app` |
| 紫鸟 | `ziniao`、`ziniao-gateway`、`ziniaobrowser Helper` |

> 紫鸟是独立的 Chromium 指纹浏览器，走自己的店铺代理；**不能用紫鸟窗口证明 Chrome/Safari 是否正常**，需要单独测。

## 验收结果

同次记录见 `docs/verification.md`：IPPure 22/100（字体 +20、Emoji +2），CheckCC 58%（控制项全部 +0，剩余为机房 IP、字体/Emoji、检测页自身误报）。

## 自动化边界

- 终端可直接做：克隆、verify.sh、STUN 探测、`scutil`/`defaults`、系统扩展状态、日志、`lsof`
- GUI 必须用户或受控自动化：代理节点导入、系统扩展批准、代理客户端设置
- 提交仓库前清理：真实 IP、节点名称、订阅链接、账号信息、含个人路径的截图

**iOS / iPhone 另见：[docs/ios.md](ios.md)**
