# 给 iMac 上的 DSH 会话：任务提示词（Plan C）

> 状态：2026-12 已在一台 Apple Silicon iMac（macOS 27.x）上按本提示词完成实测，执行记录见 [case-imac-2026-12.md](case-imac-2026-12.md)。

> 把下面这段整段发给 iMac 上的 DSH（DeepSeek Harness）新会话即可。

---

你在一台 iMac（macOS 最新版）上，和 MacBook Air 在同一个 Wi-Fi。目标：把本机配置成与美区出口一致、防泄漏、代理断开时浏览器/Claude 不回落大陆 IP 的环境，做法参考已开源的仓库 `https://github.com/gx18391303625-afk/claude-mac-huanjing`。

**先做只读检查，再改系统。** 按下面顺序：

1. 克隆/打开仓库（若没有 git，可通过浏览器下载 zip）：
   ```
   cd ~/Desktop && git clone https://github.com/gx18391303625-afk/claude-mac-huanjing.git
   ```
   如果网络需要代理，先确认本机代理客户端（Shadowrocket）已连接并选中美区节点。

2. 读 `README.md`、`docs/checklist.md`、`docs/troubleshooting.md`，逐步执行。每步验收，不通过不要继续。

3. 终端能做的（你直接做）：
   - 出口/时区/语言/DNS：`bash scripts/verify.sh <期望出口IP> America/Los_Angeles`
   - 系统时区/语言/地区：用 `defaults` / `systemsetup`（需要管理员密码时，让用户在系统弹窗里输入，绝不代输）
   - Chrome 活动资料检查/修正：`python3 scripts/chrome-profile.py`；需要先完全退出 Chrome
   - 断线测试与 LuLu 日志核对（`log show --predicate 'process CONTAINS "lulu.extension"'`）
   - Claude 桌面版连接核对（`lsof -nP -a -p <pid> -iTCP`，应只有 127.0.0.1 代理连接）

4. **必须由用户在图形界面完成的事**（你负责引导，不要尝试代点/代输密码）：
   - Shadowrocket：导入用户自己的订阅/节点、开全流量 TUN + 按需连接、设置→UDP→Disable STUN
   - LuLu：安装（官方 DMG，校验签名）、允许系统扩展/内容过滤器、设置里关闭 Allow Apple Programs / Allow Already Installed Programs、加 Chrome/Safari/Claude 的 Block 规则、Safari 首次联网弹窗点 Block（WebKit.Networking）
   - 系统设置里改时区/语言若需要管理员密码

5. 做完后用真实断网测试验收：退出浏览器进程 → 断开 Shadowrocket → 打开新网址应失败 → 重连后应恢复。把结果（命令输出、日志、截图路径）整理给用户。

6. 输出要求：中文、先结论后证据；不要显示任何节点订阅/凭据；遇到不确定的步骤停下来问用户，不要猜着点系统弹窗。

---

## 给用户的说明

- iMac 上同样要**自己点**管理员密码、LuLu 系统扩展授权、代理节点导入这些弹窗。
- 如果 iMac 上还没有装 LuLu，先按 checklist 第 6 步装；如果不想装，至少保证代理断线时不用浏览器/Claude。
- 如果 iMac 的 DSH 不能操作图形界面（没有 cua/AX 能力），那 GUI 部分就只能你手动点，DSH 负责终端验收和排错。
