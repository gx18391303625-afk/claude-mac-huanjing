#!/usr/bin/env bash
# Claude Mac 环境验收：代理/出口/时区/语言/DNS/防火墙
# 用法：bash verify.sh [期望出口IP] [期望时区]
set -u

EXPECT_IP="${1:-}"
EXPECT_TZ="${2:-America/Los_Angeles}"
PASS=0; FAIL=0
ok(){ printf '  [PASS] %s\n' "$1"; PASS=$((PASS+1)); }
bad(){ printf '  [FAIL] %s\n' "$1"; FAIL=$((FAIL+1)); }
note(){ printf '  [INFO] %s\n' "$1"; }

echo "== 1) 系统代理 =="
HTTPS_HOST=$(scutil --proxy 2>/dev/null | awk '/HTTPSProxy *:/{print $3}')
HTTPS_PORT=$(scutil --proxy 2>/dev/null | awk '/HTTPSPort *:/{print $3}')
if [ -n "${HTTPS_HOST:-}" ] && [ -n "${HTTPS_PORT:-}" ]; then
  ok "系统 HTTPS 代理：${HTTPS_HOST}:${HTTPS_PORT}"
else
  note "系统 HTTPS 代理未设置（TUN 全流量模式可继续）"
  HTTPS_HOST=""; HTTPS_PORT=""
fi

echo "== 2) 出口 =="
DIRECT_IP=$(curl -q -s --max-time 8 --noproxy '*' https://api.ipify.org 2>/dev/null || true)
echo "  直连/TUN 路径出口：${DIRECT_IP:-<失败>}"
if [ -n "${DIRECT_IP:-}" ]; then
  if [ -n "${EXPECT_IP:-}" ]; then
    if [ "$DIRECT_IP" = "$EXPECT_IP" ]; then ok "出口与期望一致（$EXPECT_IP）"; else bad "出口 $DIRECT_IP != 期望 $EXPECT_IP"; fi
  else
    ok "直连路径有出口（未给期望 IP，跳过比对）"
  fi
else
  bad "直连路径取不到出口（VPN/代理可能未连上）"
fi
if [ -n "${HTTPS_HOST:-}" ]; then
  PROXY_IP=$(curl -q -s --max-time 8 -x "http://${HTTPS_HOST}:${HTTPS_PORT}" https://api.ipify.org 2>/dev/null || true)
  echo "  系统代理路径出口：${PROXY_IP:-<失败>}"
  if [ -n "${PROXY_IP:-}" ] && [ -n "${DIRECT_IP:-}" ]; then
    if [ "$PROXY_IP" = "$DIRECT_IP" ]; then ok "两条路径出口一致"; else bad "两条路径出口不一致"; fi
  fi
fi

echo "== 3) Claude 域名出口 =="
for h in claude.ai claude.com; do
  TRACE=$(curl -q -s --max-time 12 --noproxy '*' "https://$h/cdn-cgi/trace" 2>/dev/null | grep -E '^(ip|loc|colo)=' | tr '\n' ' ' || true)
  if [ -n "$TRACE" ]; then
    echo "  $h: $TRACE"
    case "$TRACE" in *"loc=US"*) ok "$h 出口美国";; *) bad "$h 出口不是 US";; esac
  else
    bad "$h 取不到 /cdn-cgi/trace"
  fi
done

echo "== 4) 时区 / 语言 / 地区 =="
TZSTR=$(date "+%Z %z")
echo "  当前时间：$(date '+%Y-%m-%d %H:%M:%S') $TZSTR"
REAL_TZ=$(readlink /etc/localtime 2>/dev/null | sed 's|.*zoneinfo/||')
if [ -n "${REAL_TZ:-}" ]; then
  echo "  系统时区：$REAL_TZ"
  if [ "$REAL_TZ" = "$EXPECT_TZ" ]; then ok "时区=$EXPECT_TZ"; else bad "时区 $REAL_TZ != 期望 $EXPECT_TZ"; fi
fi
LOCALE_V=$(defaults read -g AppleLocale 2>/dev/null || true)
LANGS=$(defaults read -g AppleLanguages 2>/dev/null | tr -d '\n' | tr -s ' ')
echo "  AppleLocale：${LOCALE_V:-<空>}"
echo "  AppleLanguages：${LANGS:-<空>}"
if echo "$LOCALE_V" | grep -qiE 'en[_-]US'; then ok "地区=en_US"; else bad "地区不是 en_US（$LOCALE_V）"; fi
if echo "$LANGS" | grep -qi 'en-US'; then ok "语言偏好含 en-US"; else bad "语言偏好不含 en-US"; fi

echo "== 5) DNS =="
scutil --dns 2>/dev/null | awk '/nameserver/ {print $3}' | sort -u | head -5 | sed 's/^/  nameserver /'
note "若代理设置了 fake-IP，看到 198.18.x 属正常；关键看实际解析是否走国外 DNS"

echo "== 6) 防火墙（可选） =="
if pgrep -x LuLu >/dev/null 2>&1; then
  ok "LuLu 正在运行"
  if log show --style compact --last 30m --predicate 'process CONTAINS "lulu.extension"' 2>/dev/null | grep -qi blocked; then
    ok "LuLu 近 30 分钟有拦截记录（规则在工作）"
  else
    note "LuLu 近期无拦截记录（正常也可能是没触发）"
  fi
else
  note "未检测到 LuLu（若使用其他防火墙可忽略）"
fi

echo
echo "结果：PASS=$PASS FAIL=$FAIL"
[ "$FAIL" -eq 0 ]
