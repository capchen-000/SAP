#!/usr/bin/env bash
# 每次开机：写会话文件、连公司 VPN、只把 10.0.0.0/8 送进隧道。
set -euo pipefail

SESS="/agent/repos/SAP/mcp-abap-adt/sessions"
SPLIT="/agent/repos/SAP/.cursor/cloud/vpn-split.sh"
LOG="/tmp/wik-vpn-start.log"
PIDFILE="/tmp/wik-vpn.pid"

write_env() {
  local file="$1" url="$2" client="$3" user="$4" password="$5"
  umask 077
  cat > "$file" <<EOF
SAP_URL=${url}
SAP_CLIENT=${client}
SAP_AUTH_TYPE=basic
SAP_CONNECTION_TYPE=http
SAP_SYSTEM_TYPE=onprem
SAP_USERNAME=${user}
SAP_PASSWORD=${password}
SAP_LANGUAGE=EN
EOF
}

need() {
  local name="$1"
  if [ -z "${!name:-}" ]; then
    echo "missing ${name}" >> "$LOG"
    return 1
  fi
}

mkdir -p "$SESS" /tmp
: > "$LOG"

need WID200_SAP_USER && need WID200_SAP_PASSWORD && need WIQ500_SAP_USER && need WIQ500_SAP_PASSWORD && need WIP800_SAP_USER && need WIP800_SAP_PASSWORD && need WIK_VPN_USER && need WIK_VPN_PASSWORD

write_env "$SESS/wid200.env" "https://10.9.10.57:44300" "200" "$WID200_SAP_USER" "$WID200_SAP_PASSWORD"
write_env "$SESS/wiq500.env" "https://10.9.10.65:44300" "500" "$WIQ500_SAP_USER" "$WIQ500_SAP_PASSWORD"
# 当前 MCP 配置读取 wiq600.env。云端只注入了 WIQ500 账号，先用同一账号登录 600。
write_env "$SESS/wiq600.env" "https://10.9.10.65:44300" "600" "$WIQ500_SAP_USER" "$WIQ500_SAP_PASSWORD"
write_env "$SESS/wip800.env" "https://10.9.10.62:44300" "800" "$WIP800_SAP_USER" "$WIP800_SAP_PASSWORD"

sap_ok() {
  local code
  code="$(curl -k -sS -o /dev/null -w '%{http_code}' --connect-timeout 8 https://10.9.10.57:44300/sap/bc/adt/discovery || true)"
  [ "$code" = "401" ] || [ "$code" = "200" ]
}

if sap_ok; then
  echo "sap already reachable" >> "$LOG"
  exit 0
fi

if [ -f "$PIDFILE" ]; then
  old="$(cat "$PIDFILE" || true)"
  if [ -n "$old" ] && ps -p "$old" -o args= 2>/dev/null | grep -q openconnect; then
    sudo -n kill "$old" || true
    sleep 2
  fi
fi

printf '%s\n' "$WIK_VPN_PASSWORD" | sudo -n openconnect \
  --protocol=anyconnect \
  --user="$WIK_VPN_USER" \
  --authgroup=WIK_VPN \
  --passwd-on-stdin \
  --script="$SPLIT" \
  --timestamp \
  --background \
  --pid-file="$PIDFILE" \
  vpn.wik.com.cn >> "$LOG" 2>&1

for _ in 1 2 3 4 5 6 7 8 9 10; do
  if sap_ok; then
    echo "sap reachable" >> "$LOG"
    exit 0
  fi
  sleep 2
done

echo "sap still unreachable" >> "$LOG"
exit 1
