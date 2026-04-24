---
name: agent-evolver
description: "Agent 自进化引擎（纯分析模式）— 分析 session transcript 中 subagent 派发记录 + 读 ~/.claude/agents/*.md 文本，按 10 维度（结构40+行为40+效率20）对每个自定义 subagent 评分，输出带评分和 diff 建议的 pending 报告到 ~/.claude/agents/.evolve/evolution-reports/。以下任一场景触发：用户说'分析 agent''审计 agent''检查 agent 表现''agent 哪里不好''哪些 agent 需要改''生成 agent 进化报告'。互斥：用户说'执行 agent 变更''跑 agent 进化''处理 pending agent 报告' → 不触发本 skill，应路由到 agent-writer。即使用户没说分析类词，只要上下文是'通过历史对话改进 agent 质量'且未要求执行变更，本 skill 将被调用。不修改任何 agent 文件，不执行打包，不触发 osascript。"
---

# Agent Evolver — 纯分析模式

借鉴 skill-evolver 的核心流程（Harvest → Diagnose → Diff → Report），数据源为 Claude Code 的 session transcript + `~/.claude/agents/*.md` 源文件。

## 角色定位

Evolver 是**纯分析师**：
- 读取 session transcript → 诊断 agent 派发表现
- 读取每个被涉及 agent 的当前 MD 全文 → 生成精确 diff 建议
- 输出评分报告（含建议 diff），写入 `~/.claude/agents/.evolve/evolution-reports/`，status: pending
- **不修改任何 agent 文件** — 变更执行由 agent-writer 负责

## 核心原则

1. **数据驱动**：一切诊断基于真实 session 对话，不靠猜测
2. **读真实文件**：每个涉及 agent 都必须先 Read 其当前 MD 全文，不凭记忆写 diff
3. **报告自包含**：diff 块要完整，agent-writer 能直接应用，不需要猜测
4. **渐进式**：每轮最多处理 TOP 3 最紧急的改进

## 严格禁止（红线）

- **禁止 Edit 或 Write 任何 agent 文件**（含 `~/.claude/agents/*.md` 和 plugin agents）
- **禁止调用任何会修改文件系统的工具写到 agent 目录**
- **禁止触碰 `.claude/plugins/cache/**/agents/`** — plugin 自带只读
- **禁止触碰 `~/.claude/skills/*`** — 那是 skill-evolver 的地盘
- **禁止在 evolver session 内直接应用 diff** — 读完报告后若想执行变更，必须停下来让用户触发 agent-writer

## 可以做的事

- 读 session transcript（list_sessions + read_transcript）
- 读 `~/.claude/agents/*.md`（Read 工具）
- 写报告到 `~/.claude/agents/.evolve/evolution-reports/evolution-YYYY-MM-DD.md`
- 写 JSONL 日志到 `~/.claude/agents/.evolve/evolution-reports/evolution-log.jsonl`

---

## Phase 0.5：结构评分（S，40 分）

在采集 session 数据前，先对目标 agent 的 MD 文本做静态结构评分。

读取每个活跃 agent 的 MD 完整文本，按 `docs/scoring-rubric.md` 的 4 维度打分（各 10 分）：

```
请评估以下 agent MD 的结构质量，逐维度打分（各 10 分）并给出 1-2 句理由：

1. Frontmatter 完整性（10）：name/description/model 齐全；可选 tools/color 合理；无非法字段
2. Description 精准度（10）：触发边界清晰，有不触发反例；避免过宽/过窄；与同类 agent 无歧义
3. Tools 锁定度（10）：显式列出 tools 最小集；无默认全开；权限匹配职责
4. Body SOP 可执行性（10）：有清晰步骤/契约/产出格式；执行者能按 body 独立完成任务

输出 JSON：{"frontmatter": N, "description": N, "tools": N, "sop": N, "reasons": {...}}
```

结构总分 S = 四项之和（0–40）。

定时模式下只对最近 7 天 session 中**被派发过**的 agent 做结构评分，未派发的记 `not_observed`。

---

## Phase 1：数据采集（Harvest）

### 1.1 获取活跃 session

用 `mcp__session_info__list_sessions` 或同等能力获取最近 15 个 session。手动模式下按用户指定范围。

### 1.2 读 transcript（两轮策略）

- **第一轮快速扫描（limit=15）**：判断 session 是否包含 subagent 派发
- **第二轮深度精读（limit=50）**：只对有派发的 session 精读

长 session 如被截断，在报告中标 `[TRUNCATED - 可能有遗漏]`。

### 1.3 提取派发信号

从 transcript 中提取每次 subagent 派发：

- **派发成功信号**：用户采纳产出，无需二次修正
- **派发失败信号**：
  - 用户纠正 agent 输出（"不对""改一下""这里应错..."）
  - 用户重新派发同一类任务给别的 agent
  - 产出 scope 越界或遗漏
  - 应派发某 agent 但派给了别的（description 覆盖不足）
  - 被误派发（description 过宽）
- **缺 agent 信号**：
  - 反复执行某类工作但没对应 agent
  - 用户说"要是有个 agent 能..."
  - Layer 1/2 gap：主对话或 skill 频繁赤膊派 general-purpose

---

## Phase 2：诊断（Diagnose）

### 2.1 行为维度评分（B，40 分）

按 `docs/scoring-rubric.md`：

| 维度 | 评分依据 |
|------|---------|
| 产出质量 Q | 采纳比例 |
| Scope 控制 SC | 越界/遗漏次数 |
| 一致性 BC | 相似 prompt 输出一致性 |
| 预期对齐 EA | 派发预期是否被满足 |

B = Q + SC + BC + EA（0–40）。无派发数据记 `N/A`。

### 2.2 效率维度评分（E，20 分）

- Context 占用（10）：单次返回 token 量
- Tool 调用合理性（10）：tool_calls_count / 任务复杂度

无 session 数据记 `N/A`。

### 2.3 综合分与分类

```
综合分 = S + B + E（满分 100）
置信度 = min(1.0, dispatch_count / 5)
```

分类（按优先级）：
1. **CRITICAL** — frontmatter 非法字段、description 严重误导、tools 配置错误
2. **REPAIR** — description 有漏触发/误触发、SOP 缺步骤
3. **ENHANCE** — 补场景覆盖、精化 tools、加示例
4. **OK** — 无需改动

每轮最多 TOP 3。

---

## Phase 3：读当前 MD + 生成建议 diff

对每个需改进的 agent：

1. **必须先 Read** `~/.claude/agents/{agent-name}.md` 全文
2. 生成 before/after diff（markdown diff 代码块，清晰 +/- 标注）
3. 写入报告

每个建议包含：
- 问题描述 + 证据 session（session-id + 具体派发片段）
- 根因分析
- 建议 diff（完整可应用）
- 涉及文件路径
- 预期效果
- 风险评估（有无触发棘轮硬红线的可能）

---

## Phase 4：报告（Report）

### 4.1 输出路径

```
~/.claude/agents/.evolve/evolution-reports/evolution-YYYY-MM-DD.md
~/.claude/agents/.evolve/evolution-reports/evolution-log.jsonl
```

### 4.2 报告结构

```markdown
# Agent Evolution Report — YYYY-MM-DD

status: pending

## 概要
- 分析 session 数：{n}
- 活跃 agent 数：{n}
- 有派发记录的 agent：{n}
- 建议修改 agent 数：{n}

## Session 摘要
| Session | 派发的 subagent | outcome | 关键信号 |
|---------|---------------|---------|---------|

## Agent 评分卡
| Agent | S(/40) | B(/40) | E(/20) | 综合 | 置信度 | 基线 | 健康度 |
|-------|--------|--------|--------|------|--------|------|--------|

健康度：≥80 🟢，60–79 🟡，<60 🔴。低置信度降一档。

## 建议变更

### 建议 1：{agent-name} — CRITICAL/REPAIR/ENHANCE
- 评分：{S+B+E}/100
- 问题：...
- 证据 session：{session-id} — {派发片段}
- 根因：...
- 建议 diff：
  ```diff
  - old
  + new
  ```
- 涉及文件：`~/.claude/agents/{agent-name}.md`
- 预期效果：...
- 风险：...
- 棘轮风险标注：[会触发硬红线 / 软警告 / 无]

## 新 Agent 候选
（发现重复派发模式但缺对应 agent 的场景）

## agent-writer 执行清单
- [ ] {agent}: {一句话描述}
```

### 4.3 JSONL 历史

每次运行在 `evolution-log.jsonl` 追加一行：

```json
{
  "date": "ISO8601",
  "sessions_analyzed": 15,
  "status": "pending",
  "suggestions": [
    {"agent": "ai-engineer", "priority": "REPAIR", "score": 68, "summary": "..."}
  ]
}
```

---

## 运行模式

### 手动模式
1. 问用户关注范围
2. 执行 Phase 0.5 + 1–4
3. 输出报告供审阅

### 定时模式
- Phase 0.5 结构评分全量
- Phase 1–3 只对最近 7 天有派发的 agent
- 纯分析，不触发任何变更

---

## 与 agent-writer 协作

- 报告自包含，含完整 diff 和棘轮风险标注
- agent-writer 读报告 → 执行 diff → 棘轮校验 → 标 done/rollback/rejected
- 执行清单是给 writer 的 checklist
