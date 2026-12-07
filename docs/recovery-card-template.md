# 离线恢复卡 · 网络保护（模板）

> 填好放桌面。出问题时按顺序试。

## 我的配置

- 代理客户端：________________（如 Shadowrocket）
- 节点/订阅：已导入（**不写在这里**）
- 出口 IP（验收时记录）：________________
- 系统时区：________________；语言/地区：________________
- 浏览器：Chrome / Safari
- 防火墙：LuLu（已关 Allow Apple / Allow Installed 全局放行）

## 出问题时按顺序试

1. 等 30 秒：按需连接通常几秒内自动重连
2. 检查代理客户端：是否“已连接”、节点是否选对
3. 临时放行某程序：防火墙 Rules → 找到该程序 → Disable Rule
4. 暂停整个防火墙：菜单栏防火墙 → Disable（恢复：Enable）
5. 想恢复省事模式：重新打开 Allow Apple Programs / Allow Already Installed Programs
6. 撤销 Disable STUN：代理客户端 → 设置 → UDP → 关闭

## 卸载/回退

- 防火墙：菜单栏 → Uninstall；或在系统设置移除网络扩展
- Claude：退出后 /Applications/Claude.app 拖废纸篓
- 时区/语言：系统设置改回，或用备份恢复

## 注意

- 不要退出防火墙，退出后拦截失效
- 新程序联网会弹窗：认识 Allow，不认识 Block
- 本卡不要包含密码、订阅链接、节点信息
