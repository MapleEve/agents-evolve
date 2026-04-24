# Agent Dispatch Trace Schema v1

每次 subagent 派发的结构化记录。与 `main-router` trace 格式对齐，供 agent-evolver 分析行为维度。

## Schema

```json
{
  "task_id": "YYYYMMDD-HHMMSS-slug",
  "dispatched_at": "ISO8601",
  "dispatched_by": "main | <skill-name> | <agent-name>",
  "subagent_type": "ai-engineer",
  "prompt_summary": "一句话描述派发意图",
  "model": "sonnet | opus | haiku",
  "outcome": "success | partial | failed",
  "user_corrections": [
    {
      "at": "ISO8601",
      "snippet": "用户原话的一个片段",
      "category": "scope_violation | quality_issue | missing_coverage | other"
    }
  ],
  "duration_ms": 0,
  "tool_calls_count": 0,
  "tokens_in": 0,
  "tokens_out": 0,
  "notes": "可选：任何值得记录的异常"
}
```

## 字段说明

| 字段 | 说明 |
|------|------|
| `task_id` | 全局唯一；格式 `日期-时间-slug`，slug 取 prompt 前几个词 |
| `dispatched_by` | 派发来源：主对话、某个 skill、或某个父 agent（树状编排） |
| `prompt_summary` | 派发时的 prompt 摘要，供 evolver 判断一致性 |
| `outcome` | `success` = 用户采纳；`partial` = 部分采纳；`failed` = 被弃用或重做 |
| `user_corrections` | 用户后续纠正记录，evolver 用来算修正密度 |
| `tool_calls_count` | agent 执行期间调用的工具总数，用于算效率分 |

## 收集路径

当前 Claude Code 的 session transcript 已含 subagent 派发记录（工具调用形式）。evolver 读取 transcript 时：

1. 提取所有 `Task` 或 agent dispatch 工具调用
2. 解析出 `subagent_type` / `prompt` / `tool_calls_count`
3. 从后续用户消息推断 `outcome` 和 `user_corrections`
4. 拼装成本 schema 记录

## 未来扩展

- 若接入独立的 dispatch tracing（如 OpenTelemetry），可直接落到 `.evolve/traces/*.jsonl`，evolver 优先读这个
- 当前仅依赖 session transcript 即可，traces 目录暂为空
