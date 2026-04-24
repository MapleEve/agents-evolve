# agents-evolve

`~/.claude/agents/` 就地建的私有仓库，对 38 个自定义 subagent 做**棘轮式进化**——每次变更必须不劣于基线，否则拒绝。

与 `skill-evolver` 同构：evolver 只分析产报告，writer 只执行变更。

## 流程

```
 session transcript + agent MD
           │
           ▼
   [agent-evolver skill]   ← 用户说 "分析 agent"
           │
           ▼
 evolution-reports/*.md  (status: pending)
           │
           ▼        ← 用户审阅
   [agent-writer skill]    ← 用户说 "执行 agent 变更"
           │
           ├─ backup.sh 快照 baselines/
           ├─ 按报告 diff 修改 agent MD
           └─ ratchet 校验（新分 ≥ 基线 → 标 done / 否则回滚）
```

## 目录

- `agents/*.md` — 38 个 subagent 源文件（baseline）
- `.evolve/CLAUDE.md` — 未来 Claude 会话操作手册（★ 新会话先读）
- `.evolve/docs/` — 架构、评分、棘轮、trace schema
- `.evolve/skills-src/` — agent-evolver / agent-writer 的 SKILL.md 源
- `.evolve/scripts/` — 快照、部署、审计入口
- `.evolve/baselines/` — 变更前 tar.gz 快照（gitignore）
- `.evolve/evolution-reports/` — evolver 产出的进化报告

## 快速上手

```bash
# 部署 skills 到 ~/.claude/skills/
bash .evolve/scripts/deploy-skills.sh

# 手工快照
bash .evolve/scripts/backup.sh
```

然后在 Claude Code 会话里说「分析 agent」触发 evolver，审阅报告后说「执行 agent 变更」触发 writer。

详细操作手册见 [`.evolve/CLAUDE.md`](./CLAUDE.md)。
