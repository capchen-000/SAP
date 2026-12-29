#!/usr/bin/env bash
# 在仓库目录安装 ADT MCP。会话密码不在这里写。
set -euo pipefail
ROOT="/agent/repos/SAP/mcp-abap-adt"
mkdir -p "$ROOT/sessions"
cd "$ROOT"
if [ ! -f package.json ]; then
  npm init -y >/dev/null
fi
npm install --no-audit --no-fund @mcp-abap-adt/core@26.5.14
test -f node_modules/@mcp-abap-adt/core/bin/mcp-abap-adt.js
