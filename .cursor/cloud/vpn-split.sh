#!/bin/bash
# 只把 10.0.0.0/8 送进 VPN，保留默认上网路由。
set -euo pipefail
IFACE="${TUNDEV:-tun0}"
case "${reason:-}" in
  connect|reconnect)
    ip link set dev "$IFACE" up
    if [ -n "${INTERNAL_IP4_ADDRESS:-}" ]; then
      ip addr replace "${INTERNAL_IP4_ADDRESS}/32" dev "$IFACE" || true
    fi
    ip route replace 10.0.0.0/8 dev "$IFACE"
    ;;
  disconnect)
    ip route del 10.0.0.0/8 dev "$IFACE" 2>/dev/null || true
    ;;
esac
