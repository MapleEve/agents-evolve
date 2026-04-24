---
name: agent-writer
description: "Agent 变更执行器 — 读 agent-evolver 产出的 pending 报告（位于 ~/.claude/agents/.evolve/evolution-reports/），按 diff 改 ~/.claude/agents/*.md，改前先 backup.sh 快照，改后跑棘轮校验（新综合分 ≥ 基线，否则回滚）。以下任一场景触发：用户说'执行 agent 变更''跑 agent 进化''处理 pending agent 报告''应用 agent diff''agent-writer 执行'。互斥：用户说'分析 agent''审计 agent''生成 agent 报告' → 不触发本 skill，应路由到 agent-evolver。红线：绝不修改 .claude/plugins/cache/**/agents/ 下任何文件，绝不修改 ~/.claude/skills/*，绝不放宽 frontmatter tools 权限，绝不删除 body SOP 步骤。"
---

# Agent Writer — 变更执行器

读取 agent-evolver 输出的 pending 报告，对 `~/.claude/agents/*.md` 应用 diff，并执行棘轮校验。

## 严格禁止（硬红线）

触发任一条立即拒绝，不执行变更：

1. **删除 frontmatter 必需字段**（name、description）
2. **放宽 tools 权限**：新 tools 集 ⊋ 旧集；或从显式列表改为省略（Claude Code 省略 tools = 全部继承）
3. **删除 body SOP 步骤** — 除非报告明确标注"可合并/冗余"并给出重构证据
4. **改动 plugin 自带 agent**（`.claude/plugins/cache/**/agents/`）
5. **触碰 `~/.claude/skills/*`**（skill-writer 的地盘）
6. **未跑 backup.sh 就修改**

## 执行流程

### Step 1：读 pending 报告

```
ls ~/.claude/agents/.evolve/evolution-reports/*.md | 最新的带 status: pending 的
```

Read 全文，提取：
- 涉及的 agent 列表
- 每个 agent 的 diff 块
- baseline_score（如报告中未含则从 `~/.claude/agents/.evolve/baselines/baseline-scores.json` 读）
- 棘轮风险标注

### Step 2：硬红线预检

对每个 diff 逐条检查：

```
for each diff:
  if (frontmatter.name or frontmatter.description 被删):
    reject + 记录 rejected_reason
  if (tools 集合扩张 / 从显式改为省略):
    reject + 记录 rejected_reason
  if (body 步骤行数显著下降 且 报告无重构证据):
    reject + 记录 rejected_reason
  if (文件路径在 .claude/plugins/ 下 或 在 ~/.claude/skills/ 下):
    reject + 记录 rejected_reason
```

任一 reject 则跳过该 agent，在执行摘要记录。

### Step 3：软警告确认

- description 变更 > 50%
- model 档位切换
- 新增 tools

在报告里看 `confirmed: true` 字段是否由用户打勾。若无，跳过该 agent 并提示用户。

### Step 4：备份

```bash
bash ~/.claude/agents/.evolve/scripts/backup.sh
```

确认 `baselines/YYYYMMDD-HHMMSS.tar.gz` 已生成。

### Step 5：应用 diff

用 Edit 工具对 `~/.claude/agents/{agent}.md` 应用每个 diff 块。

### Step 6：棘轮校验

对改动的 agent 重新做 Phase 0.5 结构评分（S）：

- 若 `new_S >= baseline_S`：通过
- 若 `new_S < baseline_S`：回滚

回滚方式：

```bash
cd ~/.claude/agents
tar -xzf .evolve/baselines/{最新快照}.tar.gz
```

### Step 7：更新报告状态

报告顶部 `status: pending` → 根据结果改为：
- `status: done` — 全部通过
- `status: partial` — 部分通过部分回滚/拒绝
- `status: rollback` — 全部回滚
- `status: rejected` — 全部拒绝（硬红线触发）

### Step 8：写审计日志

```
~/.claude/agents/.evolve/evolution-reports/audit-log.jsonl
```

每行一条：

```json
{
  "date": "ISO8601",
  "report": "evolution-2026-04-30.md",
  "agent": "ai-engineer",
  "baseline_score": 72,
  "new_score": 78,
  "delta": 6,
  "status": "done",
  "files_changed": ["ai-engineer.md"]
}
```

## 可以做的事

- Read 报告 + agent MD
- 跑 `.evolve/scripts/backup.sh`
- Edit `~/.claude/agents/*.md`（仅限报告涉及的 agent）
- 跑结构评分（LLM-as-Judge prompt）
- 改报告 status + 写 audit-log

## 不要做的事

- 不跑 `.evolve/scripts/deploy-skills.sh`（那是用户手工操作）
- 不主动分析 session（那是 evolver 的活）
- 不创建新的 evolution-report（只改已有的 pending 报告状态）
- 不碰 git（由用户决定何时 commit）

## 与 agent-evolver 协作

- evolver 产 pending 报告 → writer 读 → 执行 → 标状态
- writer 执行完成后提示用户：产出摘要 + audit-log 路径 + 建议 commit
- 若 evolver 报告有明显缺陷（缺 diff、路径错误），writer 不自行修正，标 rejected 要求重新分析
