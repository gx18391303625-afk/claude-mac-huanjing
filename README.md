# Claude Mac 环境加固 / Claude-Mac-Hardening

> [English version](README.en.md)

在 macOS 上为 Claude（桌面版 / 网页版）搭建与所选美区出口一致、可验证、断线不回落中国大陆 IP 的使用环境。

> **English abstract**: A checklist + scripts to verify and harden a macOS setup for Claude: egress consistency (US), timezone/locale alignment, browser language and WebRTC leak checks, DNS leak checks, and a fail-closed outbound firewall for browsers and Claude.app when the proxy drops. Configuration only; no credentials, no node subscriptions, no guarantee against account enforcement.

## 这个项目解决什么

- 出口固定：所有流量按你的代理配置出美区，并可用脚本复核
- 环境一致：系统时区/语言/地区、Chrome 语言与 WebRTC 策略与出口对齐
