# 环境加固步骤清单

目标：出口固定美区、时区/语言与出口一致、WebRTC/DNS 不泄漏真实位置、代理断开时浏览器和 Claude.app 不回落中国大陆 IP。

> 原则：**先验收，再动系统**。每一步都有验收标准；不通过不要往下走。

## 第 1 步：代理与出口

- [ ] 安装代理客户端（本文按 Shadowrocket for Mac；Clash/Stash 思路一致）
- [ ] 导入**自己的**订阅/节点，选中一个美区节点
- [ ] 打开全流量 TUN（“包括所有网络”）、按需连接（On-Demand）
- [ ] 确认系统 HTTPS 代理已指向本机端口（如 127.0.0.1:1082）

**验收**
```
bash scripts/verify.sh <期望出口IP> America/Los_Angeles
```
- 隧道与系统代理两条路径出口都应是同一个美区 IP
- `claude.ai / claude.com /cdn-cgi/trace` 应显示 `loc=US`

## 第 2 步：系统时区 / 语言 / 地区

- [ ] 时区设为出口所在地（如 America/Los_Angeles），关闭“自动设置时区”
- [ ] 语言/地区设为 en-US / en_US（界面语言可以保留中文；**地区与语言偏好要一致**）
- [ ] 修改前备份：AppleLanguages、AppleLocale、时区当前值

**验收**：`date` 时区正确；`defaults read -g AppleLanguages` 首位 en-US；地区 en_US。

## 第 3 步：Chrome（重点：改的是活动资料）

- [ ] 确认**活动** Chrome 资料：读 `Local State` 的 `profile.last_used`，不要默认是 `Default`
- [ ] `python3 scripts/chrome-profile.py` 查看该资料的语言/WebRTC 状态
- [ ] 语言：`intl.accept_languages` 与 `account_values.intl`（账号级，会覆盖本地）都应是 en-US
- [ ] WebRTC：`webrtc.ip_handling_policy = disable_non_proxied_udp`
- [ ] 改之前**完全退出 Chrome**（含后台进程），改完重启再验证

**验收**
- httpbin.org/headers 显示 `Accept-Language: en-US`
- 本地页面 `navigator.language` 为 en-US
- `navigator.languages` 为 `["en-US","en"]`

## 第 4 步：WebRTC / STUN 泄漏加固

- [ ] 代理客户端：设置 → UDP → 打开 **Disable STUN**
- [ ] Chrome 的 WebRTC 策略已设（第 3 步）
- [ ] 本地测试：用 Chrome 打开 `scripts/webrtc-leak-test.html`（含中国 STUN）

**验收**：页面里不出现你的真实宽带 IP（尤其中国大陆运营商 IP）；只出现 mDNS 主机名或代理出口 IP 属于正常。

> 原因：很多代理配置让中国域名走直连；页面用中国 STUN（bilibili/hitv/miwifi 等）做 WebRTC 时，直连会让对方看到你的真实 IP。

## 第 5 步：DNS 验收

- [ ] 用 CheckCC / IPPure 的 DNS 区域检查，或本地验证

**验收**：IP 检测页显示解析器为海外 DNS（如美国）；不应出现国内运营商 DNS；`DNS 伪装正常/未泄漏`。

## 第 6 步：断线兜底（按程序防火墙，验证过的一种做法）

思路：让浏览器和 Claude.app 只能经本机代理（127.0.0.1）出网；代理一断，系统代理消失，这些程序就会尝试直连 → 被防火墙 Block，从而**失败而不是泄漏**。

> 本文按 LuLu 4.6.0 实测。其他防火墙（Little Snitch 等）思路相同，但 UI 不同。

### 6.1 安装并授权

- [ ] 安装 LuLu（官方 DMG，校验签名/公证），允许系统扩展 + 内容过滤器（管理员密码本人输入）
- [ ] 确认扩展状态 `activated enabled`，LuLu 加入登录项
- [ ] 设置保持：**Allow Localhost Traffic 开**、**Allow DNS Traffic 开**

### 6.2 关键一步：关闭全局放行开关

LuLu 的这两个开关会**覆盖**按程序规则；要实现断线兜底必须关掉：

- [ ] 关闭 `Allow Apple Programs`
- [ ] 关闭 `Allow Already Installed Programs`

> 代价：从今以后，新程序/新系统服务联网会弹 LuLu 窗口，需要人工 Allow/Block。这是 fail-closed 的必然成本。

### 6.3 加规则

**Chrome**
- [ ] 规则：Programs within `/Applications/Google Chrome.app/Contents/*` → Block 任意地址任意端口
- [ ] 把自动生成的 `Chrome Helper (Aperitif)` Allow 规则 **Disable**

**Safari**（Safari 自身不做网络 I/O，实际联网的进程是 WebKit Networking）
- [ ] 规则：Programs within `/Applications/Safari.app/Contents/*` → Block
- [ ] 触发一次 Safari 上网，LuLu 会弹出 `com.apple.WebKit.Networking.xpc is connecting to ...` → 点 **Block**
- [ ] 或者直接在 Add Rule 里为 `com.apple.WebKit.Networking.xpc` 加 Block 规则

**Claude 桌面版**
- [ ] 规则：`/Applications/Claude.app/Contents/*` → Block
- [ ] 把自动生成的 `Claude` Allow 规则 Disable

### 6.4 验收（必须真断网）

- [ ] 完全退出 Chrome / Safari（不是关窗口，是退出进程）
- [ ] 在代理客户端把 VPN 断开（不是只关系统代理）
- [ ] 打开浏览器访问新网址（带随机参数防缓存）
- [ ] 预期：Chrome 报错/一直转圈；Safari 显示「Safari 无法打开页面」
- [ ] 看 LuLu 日志确认确实是 blocked：
```
log show --style compact --last 2m --predicate 'process CONTAINS "lulu.extension"' | grep -i blocked | tail
```
- [ ] 重新连上代理：浏览器恢复可访问（通过本机代理）

> 只看规则表不算验收；必须断网实测。若断开代理后浏览器还能上网，说明全局放行没关或规则没生效。

### 6.5 可选：更严格的 Block Mode

LuLu 设置 → Mode → `Block Mode`：默认拒绝一切，只有 Allow 名单能通。
- 优点：最接近“默认拒绝”
- 缺点：改动最大，所有未明确允许的程序（含部分聊天/工具）都会被拦，需要逐个加白

## 第 7 步：Claude 桌面版

- [ ] 从官方渠道下载 DMG，校验签名（`codesign -dv`）与公证
- [ ] 安装后正常登录（登录过程必须保持代理连接）
- [ ] 若卡 Cloudflare 人机验证：说明出口 IP 被风控，换住宅节点更稳，不是本机设置问题
- [ ] 确认它只走 `127.0.0.1:<代理端口>`：`lsof -nP -a -p <pid> -iTCP` 应无公网直连

## 第 8 步：环境复测

- [ ] CheckCC（checkcc.org）：记录分数与各项得分
- [ ] IPPure（ippure.com/claude）：记录环境分、WebRTC、DNS
- [ ] 终端：`bash scripts/verify.sh <IP> America/Los_Angeles`
- [ ] 记录基线（日期、出口 IP、两项分数）

## 第 9 步：隐私与遥测

- [ ] Claude 桌面版 Settings → Privacy：按需关闭「Help improve our AI models」「Location metadata」
- [ ] 若用 Claude Code（需付费计划）：桌面版 Settings → Code 的本地环境编辑器里加
  `DISABLE_TELEMETRY=1`、`DISABLE_ERROR_REPORTING=1`
- [ ] 免费计划没有 Code 入口，跳过

## 第 10 步：恢复卡与分享

- [ ] 按 `docs/recovery-card-template.md` 填好放桌面
- [ ] 记住：**别退出防火墙、别断代理、别把配置文件发人**
- [ ] 分享前清理：不打包订阅链接、`.webloc`、含 VLESS/SS URL 的配置、带真实 IP/账号的截图
