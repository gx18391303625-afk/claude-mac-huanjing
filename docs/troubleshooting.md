# 踩坑与修法（实测）

## 1. Chrome 改了半天没生效：改错了资料夹

Chrome 可能有多个 profile（如“Default”“Profile 1”）。活动资料在
`~/Library/Application Support/Google/Chrome/Local State` 的 **profile.last_used** 字段，不在 `Default` 时容易改错。

修法：`python3 scripts/chrome-profile.py` 会自动找活动资料；改之前完全退出 Chrome。

## 2. 语言改成 en-US，浏览器又变回 zh-CN：账号级覆盖

Chrome 登录 Google 账号后，`Profile X/Preferences` 里除顶层 `intl` 外还有
`account_values.intl`（账号级值），启动时会覆盖本地设置。

修法：两处都写 en-US（脚本 `--fix-lang` 已包含），或到 chrome://settings/languages 把 English 放到第一位。

## 3. WebRTC 泄漏真实大陆 IP（IPPure 显示“CN 真实IP暴露”）

原因：页面用中国 STUN 服务器（bilibili/hitv/miwifi 等）做 WebRTC，而代理配置里这些中国域名走**直连**，直连出去的 UDP 源地址就是真实宽带 IP。

修法：代理客户端 设置 → UDP → **Disable STUN**（首选）；或给配置加
`DOMAIN-KEYWORD,stun,PROXY` / `DOMAIN-KEYWORD,turn,PROXY`（放在直连规则前面）。

验收：用 `scripts/webrtc-leak-test.html` 测，候选里不应出现真实 IP。

## 4. LuLu 按程序 Block 规则不生效：被全局放行覆盖

LuLu 设置里 `Allow Apple Programs` 和 `Allow Already Installed Programs` 是全局放行，实测会覆盖按程序的 Block 规则（Chrome 明明加了 Block 仍能直连）。

修法：关掉这两个开关（保留 Allow DNS / Allow Localhost）；关掉后新程序会弹窗要 Allow/Block，这是 fail-closed 的代价。

另外 LuLu 还有 `Block Mode`（默认拒绝一切）可作为更严格方案，但影响范围更大。

## 5. Safari 加了 Block 规则还是能上网：Safari 不自己联网

Safari.app 只负责渲染，实际 TCP/UDP 由 `com.apple.WebKit.Networking.xpc` 发起。只 Block Safari.app 不够。

修法：让 Safari 触发一次连接，弹出 LuLu Alert 时点 **Block**（会生成 WebKit.Networking 的 Block 规则）；或在 Add Rule 里直接为
`/System/Library/Frameworks/WebKit.framework/Versions/A/XPCServices/com.apple.WebKit.Networking.xpc/Contents/MacOS/com.apple.WebKit.Networking` 加 Block。

注意：这会影响所有使用 WebKit 网络的 App（内嵌网页等），遇到需要联网的 App 再 Allow。

## 6. Safari 规则加不进去 / Add 没反应

Safari 在 `/Applications` 是符号链接（指向 `/System/Cryptexes/...` 的系统卷），且是 Apple 签名。若 `Allow Apple Programs` 开着，规则可能不生效。

修法：先关 `Allow Apple Programs`；路径可以用程序真实路径（`/Applications/Safari.app/Contents/MacOS/Safari`）或系统卷路径；也可以直接对进程名加规则。

## 7. Claude 桌面版能打开但提示连不上

Claude 会同时用系统代理（127.0.0.1:1082）和系统 DNS fake-IP 路径（198.18.0.0/15）。如果防火墙只允许 localhost，应用可能失败；如果 Block 又没开 Allow Localhost，也会失败。

修法：防火墙保持 Allow Localhost；Block 规则覆盖 Claude 目录；确认应用连接里有 127.0.0.1 代理连接。改完规则要重启应用/防火墙再测。

## 8. Chrome 启动弹「Who's using Chrome?」资料选择页

Chrome 的 “Show on startup” 勾选后会每次弹资料选择页；自动化/测试前先手动选自己的资料，或在设置里关掉该选项。

## 9. verify.sh 偶发“未取得预期出口”

api.ipify.org / checkip.amazonaws.com 偶发被限流或解析波动；重试一次即可，不要据此判断 VPN 坏了。以“两条路径出口一致”为准。

## 10. 时区/语言改了但界面没变

系统语言变更需要注销/重启；Chrome 语言需要完全重启 Chrome。改前先备份 AppleLanguages / AppleLocale。

## 11. CheckCC 分数还是 50%+？

分清扣分项：字体（+16）、Emoji（+2）是 macOS 自带中文字体导致，可忽略；机房 IP（+13）、多源 IP 情报（+15）是节点质量；claude.ai 可达性（+6）和 DNS（+7）是环境/节点问题。语言、时区、WebRTC、DNS 这些能控的项目应该是 0 分。

## 12. Claude Code 遥测开关找不到

免费计划没有 Claude Code 入口（Settings → Code 会提示升级）。等升级 Pro/Max 后再配
`DISABLE_TELEMETRY=1` / `DISABLE_ERROR_REPORTING=1`。

## 13. 断线测试误判

代理客户端的按需连接会在几秒内自动重连；测“断线兜底”时先把 VPN 主开关关掉（或暂时关按需），不要以几秒的重连当成泄漏。必须同时退出浏览器进程再测，否则旧连接/缓存会误导。

## 14. 关掉全局 Allow 后大量弹窗

这是预期行为。新程序/系统服务首次联网都会询问：认识的 Allow，不认识的 Block。随时可在 LuLu → Rules 里修改。

## 15. CheckCC 的 claude.ai 浏览器侧可达性报「超时或异常」(+6)

检测页会在浏览器里 fetch claude.ai，容易被 Cloudflare/超时挡住，出现误报。
验证方法：直接用浏览器打开 https://claude.ai，如果能正常显示登录页，就不是本机网络问题；不要为了这个去改网络配置。

## 16. LuLu 关掉全局放行后，会弹出 Apple 系统服务的联网询问

例如 `webprivacyd → init.ess.apple.com`、`nsurlsessiond`、`trustd` 等。它们是 macOS 自身服务，属于预期弹窗：认识/系统服务点 Allow，不认识的再 Block。
若觉得太频繁，可在 LuLu → Rules 里为常用 Apple 服务补 Allow 规则，但不要重新打开 `Allow Apple Programs`（会重新覆盖浏览器 Block 规则）。
