# 棘轮规则（Ratchet Rules）

核心思想：**每个 agent 的综合分只许上升，不许下降**。writer 在应用变更前必须校验，否则回滚。

## 基线机制

- 首次审计产出的综合分 = 该 agent 的 `baseline_score`，写入 `.evolve/baselines/baseline-scores.json`
- 每次 writer 应用变更后重新评分
- 新分必须 ≥ `baseline_score`，否则回滚 + 在报告中记录 `rollback_reason`

## 硬红线（自动判负，writer 必须拒绝）

触发任一条即拒绝，不看综合分：

1. **删除 frontmatter 必需字段** — `name` 或 `description` 被删
2. **放宽 tools 权限** — 新 tools 集 ⊋ 旧 tools 集（含从显式变成"省略=全开"）
3. **删除 body SOP 步骤** — body 行数减少且无对应的重构证据（evolver 报告需明确标注"可合并/冗余"）
4. **改动 plugin 自带 agent** — `.claude/plugins/cache/**/agents/` 下的文件一律不碰

## 软警告（需人工确认）

触发后 writer 暂停，要求用户在报告中勾选 confirm 字段后再继续：

1. **大幅改 description**（> 50% 字符变更）— 可能改变触发语义
2. **切换 model 档位**（sonnet ↔ opus ↔ haiku）— 改变成本与能力
3. **新增 tools**（未删但新加）— 权限扩张需显式批准

## 基线重置

默认每 30 天可重置一次基线（防止陈旧基线锁死优化空间）。重置规则：

- 以最近 7 天的综合分中位数作为新基线
- 重置事件写入 `.evolve/baselines/reset-log.jsonl`
- 重置动作由用户手动触发（writer 不自动重置）

## 校验流程（writer 执行）

```
1. backup.sh 快照 agents/*.md 到 baselines/
2. 按 pending 报告应用 diff
3. 对改动的 agent 重新评分（只评结构 S，因为变更后还没派发记录）
4. 若 new_S >= baseline_S：标 status: done，写 audit-log
5. 若 new_S < baseline_S：
   a. 从 backup 恢复 agent MD
   b. 在报告里记录 rollback_reason
   c. 标 status: rollback
6. 任何硬红线触发：直接拒绝，不执行变更，标 status: rejected
```

## 审计日志

每次 writer 运行后在 `.evolve/evolution-reports/audit-log.jsonl` 追加一行：

```json
{
  "date": "2026-04-30T10:15:00+08:00",
  "report": "evolution-2026-04-30.md",
  "agent": "ai-engineer",
  "baseline_score": 72,
  "new_score": 78,
  "delta": 6,
  "status": "done",
  "files_changed": ["ai-engineer.md"]
}
```
