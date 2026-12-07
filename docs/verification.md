# 验收结果样例与解读（脱敏）

> 这是一次真实复检的脱敏记录，用来判断「什么算配好了」。所有 IP 以 `<US-EXIT-IP>` 代替，不含账号/节点/资费信息。

## 1. 终端复检

| 项目 | 期望 | 本次结果 |
|---|---|---|
| 代理客户端 | 已连接 | Connected |
| 系统代理 | 指向本机端口 | 127.0.0.1:1082 |
| IPv4 出口（TUN 直连 / 系统代理两条路径） | 同一个美区 IP | `<US-EXIT-IP>` / 同一个 IP ✅ |
| IPv6 出口 | 不泄漏真实位置 | 经隧道，loc=US ✅ |
| claude.ai / claude.com `/cdn-cgi/trace` | loc=US | loc=US, colo=LAX ✅ |
| 时区 | 出口所在地 | America/Los_Angeles ✅ |
| 地区 / 语言偏好 | en_US / en-US | 一致 ✅ |
| 防火墙 | 运行且扩展 active | LuLu running；extension activated enabled ✅ |
| Claude 桌面版连接 | 只有 127.0.0.1 代理 | 无公网直连 ✅ |

## 2. CheckCC 结果解读（示例：58%）

一个「除了机房 IP 和字体/Emoji 外都干净」的台式环境通常是 55%~65%，因为**机房 IP 本身就是大风控项**。关键看细分项：

**应该为 +0 的（控制项）**

| 信号 | 期望 |
|---|---|
| 系统时区 | +0（America/Los_Angeles） |
| 浏览器语言 | +0（en-US,en） |
| 语言文字特征 / 厂商字体异常 | +0 |
| 设备地区特征 / Intl 区域设置 / 时区偏移 | +0 |
| 网络出口 / 代理出口国家 / IPv4 / IP 位置 / 网络组织 | +0（US） |
| 浏览器地区特征 / 操作系统 / 设备线索 | +0 |
| WebRTC 支持/候选/公网 IP/泄漏 IP 数/泄漏地区/与出口一致性 | 全 +0 |
| HTTP 语言偏好 / Client Hints / 请求头完整性 | +0 |
| 边缘访问国家 / 机房 / 城市 / ASN | +0（US / LAX） |

**通常无法清零的（机房 IP 或 macOS 自带）**

| 信号 | 典型扣分 | 说明 |
|---|---|---|
| 字体地区特征 | +16 | macOS 自带 PingFang/Hiragino，非泄漏；不卸载中文字体就存在 |
| Emoji 渲染风格 | +1~+2 | Apple Emoji 风格，同上 |
| 网络出口类型（数据中心/云厂商） | +13 | 你的节点是机房 IP；换住宅/静态家宽才可能消除 |
| 多源 IP 情报一致性 | +15 | 同一件事：机房 IP 的情报冲突 |
| claude.ai 浏览器侧可达性 | +6 | **常见误报**：检测页在浏览器里 fetch claude.ai 被 Cloudflare/超时挡住；手动打开 claude.ai 能正常显示登录页就说明不是本机问题 |
| DNS 需复核提示 / DNS 代理一致性 | +2 / +5 | 由「出口在风险地区」的启发式触发；以 IPPure 的解析器列表为准，全部海外 DNS 即为正常 |

> 判断标准：**控制项全 +0 就算配置到位**；剩下的扣分要么是节点质量（机房 IP），要么是 macOS 字体/Emoji，要么是检测页自身误报。

## 3. IPPure 结果解读（示例：22/100 低风险）

- Claude 出口 IP：claude.com 与 claude.ai 两个都显示同一个美区 IP
- WebRTC 隐私泄露隐患：**未发现真实 IP 泄漏**（「暂无 WebRTC 数据」也属于正常，说明 STUN 被禁用）
- DNS 区域泄露：解析器列表全部为美国地址（含 IPv6 的 Cloudflare/Google 美国节点），无国内 DNS
- 「你是 Claude 中国用户吗」：22/100 低风险（剩余即中文字体 + Emoji）

## 4. 断线保护（必须实断网）

步骤：

1. 完全退出 Chrome/Safari 进程
2. 在代理客户端断开 VPN（不是只关系统代理）
3. 重新打开浏览器访问带随机参数的新网址

期望：

- Chrome：`This site can't be reached` / `ERR_INVALID_HANDLE` 或类似错误
- Safari：`Safari Can't Open the Page … server unexpectedly dropped the connection`
- LuLu 日志可见 block 记录：
  ```
  log show --style compact --last 3m --predicate 'process CONTAINS "lulu.extension"' | grep -iE 'blocked.*(Chrome|Safari|WebKit)'
  ```
- 重新连接代理后，两个浏览器都能正常打开网页

## 5. 残余风险清单

| 风险 | 状态 |
|---|---|
| 机房 IP 触发 Cloudflare/风控 | 存在；换住宅/静态家宽节点可改善 |
| 中文字体/Emoji 环境指纹 | 存在；不卸载字体无法消除 |
| 有 Allow 规则的程序（紫鸟、DSH 等）在 VPN 断开时可直连 | 存在；属于其自身规则，与 Claude 无关 |
| LuLu 会询问新程序/系统服务联网（如 webprivacyd） | 预期行为；认识的点 Allow，不认识的 Block |
| Claude 桌面版「断网后发消息」未实测 | 规则已加，建议需要时补测 |

## 6. 何时需要重跑

- 换节点、换网络、系统大版本升级后
- 代理客户端/防火墙升级后
- 浏览器更新后（Chrome 资料夹、语言偏好可能变化）
- 每月一次例行复检
