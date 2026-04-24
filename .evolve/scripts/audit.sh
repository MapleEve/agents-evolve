#!/usr/bin/env bash
# agent-evolver 是 Claude Code skill，无法从 shell 直接触发 LLM 分析
# 此脚本只打印提示
cat <<'EOF'
触发 agent-evolver skill 的方式：

  1. 在 Claude Code 会话中说："分析 agent 表现" 或 "审计 agent"
  2. skill 会把 pending 报告写到 .evolve/evolution-reports/
  3. 审阅报告后，说 "执行 agent 变更" 触发 agent-writer

未来方向：接入 claude CLI / Agent SDK 后，本脚本可改为自动调度。
EOF
