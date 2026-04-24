#!/usr/bin/env bash
# 把 .evolve/skills-src/ 下的 agent-evolver / agent-writer 部署到 ~/.claude/skills/
# 覆盖式部署：先删除目标目录再 cp
set -euo pipefail
cd "$(dirname "$0")/.."
SRC="skills-src"
DST="$HOME/.claude/skills"
for skill in agent-evolver agent-writer; do
  if [ ! -d "$SRC/$skill" ]; then
    echo "SKIP: $SRC/$skill not found"
    continue
  fi
  rm -rf "$DST/$skill"
  cp -R "$SRC/$skill" "$DST/$skill"
  echo "Deployed: $DST/$skill"
done
