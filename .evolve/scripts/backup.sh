#!/usr/bin/env bash
# 快照顶层 agent MD 到 .evolve/baselines/YYYYMMDD-HHMMSS.tar.gz
# writer 变更前必跑，evolver 不需要跑
set -euo pipefail
cd "$(dirname "$0")/../.."
TS=$(date +%Y%m%d-%H%M%S)
mkdir -p .evolve/baselines
tar -czf ".evolve/baselines/${TS}.tar.gz" --exclude='.git' --exclude='.evolve' --exclude='.github' *.md
echo "Backup written: .evolve/baselines/${TS}.tar.gz"
