# Claude Mac Hardening

[中文版](README.md)

A checklist plus small scripts to verify and harden a macOS setup for using Claude (desktop app / web) with a consistent US egress:

- **Egress consistency** — everything leaves through your own US proxy; re-checked with `scripts/verify.sh`.
- **Environment alignment** — system timezone/locale, Chrome language (local *and* account-level), WebRTC policy.
- **Leak prevention** — WebRTC real-IP leaks (including Chinese STUN servers), DNS leaks, Chrome multi-profile / account-value overrides.
- **Fail-closed outbound firewall** — if the proxy drops, Chrome/Safari/Claude.app fail instead of falling back to a direct (mainland China) connection.
- **Verification** — terminal checks + CheckCC / IPPure + a real "disconnect the proxy" test.

## What it does NOT do

- **No guarantee against account enforcement.** Account risk also depends on behavior, payment method, node quality and platform anti-abuse systems.
- **No nodes or subscriptions.** You need your own US proxy.
- **Not universal.** Datacenter IPs may still trigger Cloudflare challenges; residential/static ISP nodes are more stable.
- **iOS is mostly out of scope.** iPhone/iPad cannot run the per-app firewall used here — see [docs/ios.md](docs/ios.md) for the partial setup that is possible.
- **Respect the terms of service.** This is a network/privacy hygiene guide, not a tutorial for evading anti-abuse mechanisms.

## Prerequisites

1. macOS (validated on macOS 27.x)
2. A proxy client (written for Shadowrocket for Mac; Clash/Stash are similar in spirit)
3. **Your own** US node/subscription
4. Admin password (macOS prompts when installing system extensions; only you can enter it)
5. Optional: Google Chrome, Safari, Claude desktop, LuLu firewall

## Quick start

```bash
git clone https://github.com/<you>/claude-mac-huanjing.git
cd claude-mac-huanjing
open docs/checklist.md   # follow step by step
bash scripts/verify.sh <expected-exit-ip> America/Los_Angeles
```

Then do the real test: disconnect the proxy, restart Chrome/Safari, and confirm they **cannot** load pages; reconnect and confirm they can.

## Layout

| Path | Purpose |
|---|---|
| `docs/checklist.md` | Full step-by-step checklist with acceptance criteria (Chinese) |
| `docs/troubleshooting.md` | 14 real-world pitfalls and fixes (Chinese) |
| `docs/recovery-card-template.md` | Offline recovery card template |
| `docs/verification.md` | What "good" looks like: sample results and how to read the scores (Chinese) |
| `docs/case-imac-2026-12.md` | Real iMac case study: STUN diagnosis, Chrome profiles, LuLu automation limits (Chinese) |
| `docs/ios.md` | iPhone/iPad notes — partial setup only, no per-app firewall (Chinese) |
| `scripts/verify.sh` | Proxy/egress/timezone/locale/DNS/firewall checks |
| `scripts/chrome-profile.py` | Detect the **active** Chrome profile; inspect/fix language and WebRTC policy |
| `scripts/webrtc-leak-test.html` | Local WebRTC leak test (includes Chinese STUN servers) |

## Key gotchas (read first)

1. Chrome may have multiple profiles — editing `Default` is useless if the active profile is another one; `account_values.intl` overrides local language settings.
2. Chinese-domain direct rules + a page that uses Chinese STUN servers = real-IP WebRTC leak. Enable **Disable STUN** in the proxy client.
3. LuLu's `Allow Apple Programs` / `Allow Already Installed Programs` **override** per-program Block rules; turn them off to get a fail-closed setup (cost: new programs prompt).
4. Safari itself does not do network I/O — `com.apple.WebKit.Networking.xpc` does; blocking Safari.app alone is not enough.
5. In macOS, `/Applications/Safari.app` is a symlink into the system volume; rules may need the real path or program name.
6. Always verify fail-closed behavior with the proxy actually disconnected and the browser restarted; config files alone prove nothing.

## Disclaimer

For self-check and hardening of your own network/privacy setup only. No credentials, subscriptions, or circumvention of platform security mechanisms are included. Use at your own risk; make sure your usage complies with the terms of the services you use and local law. No guarantee of account status; misconfiguration can break connectivity — see `docs/recovery-card-template.md` first.

## License

MIT — see `LICENSE`.
