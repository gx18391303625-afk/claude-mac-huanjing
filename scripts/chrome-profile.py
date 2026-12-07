#!/usr/bin/env python3
"""查看/修正 Chrome 活动资料的语言与 WebRTC 设置。

用法:
  python3 chrome-profile.py                 # 只查看
  python3 chrome-profile.py --fix-lang      # 把活动资料语言改为 en-US,en（需先退出 Chrome）
  python3 chrome-profile.py --fix-lang --lang en-US,en
"""
import argparse
import json
import os
import subprocess
import sys
import time

BASE = os.path.expanduser("~/Library/Application Support/Google/Chrome")


def load_json(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def active_profile():
    ls_path = os.path.join(BASE, "Local State")
    if not os.path.exists(ls_path):
        sys.exit("未找到 Chrome Local State；Chrome 可能未安装或从未启动过。")
    state = load_json(ls_path)
    profile = state.get("profile") or {}
    name = profile.get("last_used") or "Default"
    cache = profile.get("info_cache") or {}
    display = (cache.get(name) or {}).get("name") or name
    return name, display


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--fix-lang", action="store_true", help="写入 en-US 语言（需先退出 Chrome）")
    ap.add_argument("--lang", default="en-US,en", help="语言列表，默认 en-US,en")
    args = ap.parse_args()

    name, display = active_profile()
    pref_path = os.path.join(BASE, name, "Preferences")
    if not os.path.exists(pref_path):
        sys.exit(f"活动资料 {name} 没有 Preferences 文件。")
    prefs = load_json(pref_path)
    intl = prefs.get("intl") or {}
    acct = (prefs.get("account_values") or {}).get("intl") or {}
    webrtc = prefs.get("webrtc") or {}

    print(f"活动资料: {name}（显示名: {display}）")
    print(f"  intl.accept_languages : {intl.get('accept_languages')}")
    print(f"  intl.selected_languages: {intl.get('selected_languages')}")
    print(f"  account_values.intl   : {acct.get('accept_languages')}")
    print(f"  webrtc                : {webrtc.get('ip_handling_policy')}")

    problems = []
    if "en-US" not in (intl.get("accept_languages") or ""):
        problems.append("本地 intl 不是 en-US")
    if acct and "en-US" not in (acct.get("accept_languages") or ""):
        problems.append("账号级 account_values.intl 不是 en-US（会覆盖本地）")
    if webrtc.get("ip_handling_policy") != "disable_non_proxied_udp":
        problems.append("WebRTC 策略不是 disable_non_proxied_udp")

    if not problems:
        print("结论: 语言/WebRTC 设置正常（重启 Chrome 后可用 httpbin.org/headers 复核）")
        return

    print("问题: " + "；".join(problems))
    if not args.fix_lang:
        print("提示: 加 --fix-lang 可自动修正（需先完全退出 Chrome）")
        return

    running = subprocess.run(["pgrep", "-x", "Google Chrome"], capture_output=True)
    if running.returncode == 0:
        sys.exit("Chrome 仍在运行，请先退出后再执行 --fix-lang。")

    backup = pref_path + ".bak-" + time.strftime("%Y%m%d%H%M%S")
    with open(pref_path, "rb") as src, open(backup, "wb") as dst:
        dst.write(src.read())
    langs = [s.strip() for s in args.lang.split(",") if s.strip()]
    intl["accept_languages"] = ",".join(langs)
    intl["selected_languages"] = ",".join(langs)
    prefs["intl"] = intl
    if acct:
        acct["accept_languages"] = ",".join(langs)
        acct["selected_languages"] = ",".join(langs)
        prefs.setdefault("account_values", {})["intl"] = acct
    prefs["webrtc"] = {"ip_handling_policy": "disable_non_proxied_udp"}
    with open(pref_path, "w", encoding="utf-8") as f:
        json.dump(prefs, f, ensure_ascii=False, separators=(",", ":"))
    print(f"已修正：{args.lang} + WebRTC 策略；备份在 {backup}")
    print("请重新打开 Chrome，用 httpbin.org/headers 验证 Accept-Language: en-US")


if __name__ == "__main__":
    main()
