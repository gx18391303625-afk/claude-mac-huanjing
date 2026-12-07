# Claude Mac 环境加固 / Claude-Mac-Hardening

> [English version](README.en.md)

在 macOS 上为 Claude（桌面版 / 网页版）搭建与所选美区出口一致、可验证、断线不回落中国大陆 IP 的使用环境。

> **English abstract**: A checklist + scripts to verify and harden a macOS setup for Claude: egress consistency (US), timezone/locale alignment, browser language and WebRTC leak checks, DNS leak checks, and a fail-closed outbound firewall for browsers and Claude.app when the proxy drops. Configuration only; no credentials, no node subscriptions, no guarantee against account enforcement.

## 这个项目解决什么

- **出口固定**：所有流量按你的代理配置出美区，并可用脚本复核
- **环境一致**：系统时区 / 语言 / 地区、Chrome 语言（本地 + 账号级）与 WebRTC 策略和出口对齐
- **防泄漏**：WebRTC 真实 IP 泄漏（含中国 STUN）、DNS 泄漏、Chrome 多资料/账号级覆盖
- **断线兜底**：代理断开时，Chrome / Safari / Claude.app 失败而不是回落直连
- **可验收**：终端脚本 + CheckCC / IPPure + 真断网测试

## 不在范围内

- **不保证账号状态**：还取决于行为、支付方式、节点质量与平台风控
- **不提供节点/订阅**：需要你自己的美区代理
- **不保证万能**：机房 IP 仍可能触发 Cloudflare 人机验证，住宅/静态家宽更稳
- **iOS 见 [docs/ios.md](docs/ios.md)**：iPhone/iPad 没有按程序防火墙，断线兜底做不到 macOS 这种程度
- **遵守服务条款**：这是网络/隐私自查指南，不是规避平台风控的教程

## 快速开始

```bash
git clone https://github.com/gx18391303625-afk/claude-mac-huanjing.git
cd claude-mac-huanjing
open docs/checklist.md        # 按步骤做
bash scripts/verify.sh <期望出口IP> America/Los_Angeles
```

然后做真断网测试：断开代理、重启浏览器，确认打不开网页；重连后恢复。

## 文档

| 路径 | 用途 |
|---|---|
| [docs/checklist.md](docs/checklist.md) | 完整步骤清单与每步验收标准（中文） |
| [docs/verification.md](docs/verification.md) | 验收结果样例与 CheckCC/IPPure 解读（中文） |
| [docs/troubleshooting.md](docs/troubleshooting.md) | 真实踩坑与修法（中文），含 CheckCC 误报、LuLu 弹窗等 |
| [docs/case-imac-2026-12.md](docs/case-imac-2026-12.md) | iMac 实测案例：STUN 定位、Chrome 资料、LuLu 自动化边界（中文） |
| [docs/ios.md](docs/ios.md) | iPhone / iPad 补充说明（范围外，仅作参考） |
| [docs/imac-dsh-prompt.md](docs/imac-dsh-prompt.md) | 给 iMac 上 DSH 会话的任务提示词（已在 iMac 实测完成） |
| [docs/recovery-card-template.md](docs/recovery-card-template.md) | 离线恢复卡模板 |
| [scripts/verify.sh](scripts/verify.sh) | 代理 / 出口 / 时区 / 语言 / DNS / 防火墙检查 |
| [scripts/chrome-profile.py](scripts/chrome-profile.py) | 定位**活动** Chrome 资料，查看/修正语言与 WebRTC 策略 |
| [scripts/webrtc-leak-test.html](scripts/webrtc-leak-test.html) | 本地 WebRTC 泄漏自测（含中国 STUN） |

## 常见坑（先看）

1. Chrome 可能有多个资料——改 `Default` 可能没用；活动资料在 `Local State` 的 `profile.last_used`，且 `account_values.intl` 会覆盖本地语言
2. 中国域名直连规则 + 页面用中国 STUN = 真实 IP 泄漏；在代理客户端打开 **Disable STUN**
3. LuLu 的 `Allow Apple Programs` / `Allow Already Installed Programs` 会**覆盖**按程序 Block 规则；要 fail-closed 必须关掉（代价：新程序会弹窗）
4. Safari 自己不联网，实际联网的是 `com.apple.WebKit.Networking.xpc`，只 Block Safari.app 不够
5. macOS 的 `/Applications/Safari.app` 是系统卷符号链接；规则可能需要真实路径或程序名
6. fail-closed 必须**真断网 + 重启浏览器**验收，只看规则表不算数

## 免责声明

仅供自查自己的网络与隐私配置。不含凭据、订阅，也不绕过平台安全机制。使用风险自负；请确保符合所用服务的条款与当地法律。不保证账号状态，配置错误可能导致断网——先看 [恢复卡模板](docs/recovery-card-template.md)。

## License

MIT — 见 [LICENSE](LICENSE)。
