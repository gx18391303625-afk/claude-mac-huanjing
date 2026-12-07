# Claude Mac 环境加固 / Claude-Mac-Hardening

在 macOS 上为 Claude（桌面版 / 网页版）搭建与所选美区出口一致、可验证、断线不回落中国大陆 IP 的使用环境。

> **English abstract**: A checklist + scripts to verify and harden a macOS setup for Claude: egress consistency (US), timezone/locale alignment, browser language and WebRTC leak checks, DNS leak checks, and a fail-closed outbound firewall for browsers and Claude.app when the proxy drops. Configuration only; no credentials, no node subscriptions, no guarantee against account enforcement.

## 这个项目解决什么

- 出口固定：所有流量按你的代理配置出美区，并可用脚本复核
- 环境一致：系统时区/语言/地区、Chrome 语言与 WebRTC 策略与出口对齐
- 防泄漏：WebRTC 真实 IP、DNS 泄漏、Chrome 多资料夹/账号级语言覆盖
- 断线兜底：代理断开时，浏览器和 Claude.app 宁可失败也不直连大陆网络
- 可验收：脚本 + CheckCC / IPPure + 真实断网测试

## 不解决什么（重要）

- **不保证账号不被封**：账号风险还取决于使用行为、账号本身、支付方式、节点质量与平台风控；本项目只是让本机环境与出口一致、减少泄漏。
- **不含节点/订阅**：你需要自己的美区代理与订阅，仓库里没有任何凭据。
- **不是万能**：机房 IP 仍可能触发 Cloudflare 验证；住宅或静态家宽节点更稳。
- **iOS 不在范围内**：iPhone/iPad 无法安装本文使用的按程序防火墙，保护强度低于 Mac。
- **请遵守服务条款**：本项目是网络与隐私卫生配置，不是规避平台反滥用机制的教程；使用前请确认你的使用方式符合 Anthropic 条款与所在地法律。

## 前置条件

1. macOS（在 macOS 27.x 验证，思路适用于较新版本）
2. 代理客户端（本文按 Shadowrocket for Mac 编写；Clash/Stash 类似，但 UI/路径不同）
3. **你自己的**美区节点/订阅
4. 管理员密码（安装系统扩展时 macOS 会弹窗，必须本人输入）
5. 可选：Google Chrome、Safari、Claude 桌面版、LuLu 防火墙

## 快速开始

```bash
git clone <this-repo>
cd claude-mac-hardening
# 1. 先读流程图和风险说明
open docs/checklist.md
# 2. 按步骤配置：代理 → 系统 → Chrome → WebRTC/STUN → 防火墙 → Claude
# 3. 每一步都跑验收
bash scripts/verify.sh <期望出口IP> America/Los_Angeles
# 4. 断网实测：关代理，Chrome/Safari 必须打不开网页；开代理必须恢复
```

## 目录

| 路径 | 作用 |
|---|---|
| `docs/checklist.md` | 完整步骤与每步验收标准 |
| `docs/troubleshooting.md` | 实测踩坑与修法（Chrome 资料夹/账号语言、中国 STUN 泄漏、LuLu 全局放行覆盖规则、Safari WebKit.Networking 等） |
| `docs/recovery-card-template.md` | 离线恢复卡模板 |
| `scripts/verify.sh` | 终端验收：代理/出口/时区/语言/DNS/防火墙 |
| `scripts/chrome-profile.py` | 识别 Chrome **活动资料**，检查/修正语言与 WebRTC 策略 |
| `scripts/webrtc-leak-test.html` | 本地 WebRTC 泄漏自测（含中国 STUN 服务器） |

## 关键结论（先说坑）

1. Chrome 可能有多个资料夹，改错 `Default` 没用；`account_values.intl` 会覆盖本地语言设置。
2. 中国域名走直连 + 页面使用中国 STUN 服务器 = WebRTC 泄漏真实宽带 IP；在代理客户端里开 **Disable STUN** 可解决。
3. LuLu 的 `Allow Apple Programs` / `Allow Already Installed Programs` 会**覆盖**按程序 Block 规则；要断线兜底必须关掉这两个全局放行（代价：新程序会弹窗）。
4. Safari 自己不做网络 I/O，实际联网的是 `com.apple.WebKit.Networking.xpc`；只 Block Safari.app 不够。
5. macOS 上 Safari 在 `/Applications` 是符号链接，加规则可能要用系统卷真实路径或直接 Block 程序。
6. 断线保护必须用「真断开代理 + 重启浏览器」验证；只看配置文件不算数。

## 合规与免责

本项目仅用于网络与隐私配置的自查与加固，不包含任何账号凭据、订阅、绕过平台安全机制的内容。使用后果自负；请确保你的使用方式符合你所使用服务的条款和当地法律。项目不保证任何账号状态，也不对因配置错误导致的网络中断负责（请先看 `docs/recovery-card-template.md`）。

## License

MIT（见 `LICENSE`）。
