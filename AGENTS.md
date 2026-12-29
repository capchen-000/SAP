# SAP 仓库说明

这个仓库给 Cloud Agent 用。ABAP 源码在 SAP 系统里，不在 Git 里。

## 默认系统

- 开发：WID，客户端 200，主机 `10.9.10.57`，MCP `mcp-abap-adt`
- 质量：WIQ，默认只读。未点名时不要改
- 生产：WIP，客户端 800，默认只读。未点名时不要改

查质量或生产时，才改用 `mcp-abap-adt-wiq600` 或 `mcp-abap-adt-wip800`。用完回到 WID200。

## 必须遵守

- 改、建、删 SAP 对象之前，先说明对象、系统和风险。用户已说直接改时可以执行。
- 传输目标是 WIQ。创建传输请求用 ADT，目标系统 WIQ。
- 已释放传输导入 WIQ500 时，用 RFC `Z_BC_TMS_IMPORT_SINGLE_TR`，客户端 500。不要先走 STMS 界面。
- 密码只从环境密钥读取，不写进仓库、日志或回复。
- SAP GUI 脚本只能在装了 Windows SAP GUI 的机器上跑。这台 Ubuntu 云主机没有 SAP GUI。

## 完成标准

任务结束时写清：系统、客户端、对象名、做了什么、用什么结果核对。只读任务不要改对象。
