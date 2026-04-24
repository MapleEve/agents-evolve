# Agents Evolve — Claude 会话操作手册

## 项目定位
这是 `~/.claude/agents/` 就地建的私有仓库（MapleEve/agents-evolve），对 38 个自定义 subagent 做棘轮进化。
镜像 skill-evolver 模式：evolver 只分析产报告，writer 只执行变更，两者职责分离。

## 仓库边界
- 管辖：`~/.claude/agents/*.md`（顶层 38 个自定义 agent）
- 不管：`.claude/plugins/cache/**/agents/`（plugin 自带，只读）
- 不管：`~/.claude/skills/*`（skill-evolver 的地盘）

## 目录约定
- 顶层只允许现有 38 个 agent MD（新增 agent 也放顶层，但必须走 agent-writer）
- 所有元数据、工具、报告放 `.evolve/` 下
- `.github/` 镜像 CLAUDE.md 和放 workflows
- 严禁在仓库顶层新增任何 .md（Claude Code 会把顶层 .md 当 subagent 加载，污染 agent 列表）

## 核心流程（棘轮三步）
1. **分析**（agent-evolver skill）：读 session transcript + 读 agent MD → 10 维度评分 → 产 pending 报告到 `.evolve/evolution-reports/evolution-YYYY-MM-DD.md`
2. **审阅**：用户看报告，决定是否执行
3. **执行**（agent-writer skill）：读 pending 报告 → 改 agent MD → 跑 ratchet-rules 校验（新分 ≥ 基线）→ 通过则标 status: done，不通过则拒绝回滚

## 红线
- 不得弱化 agent frontmatter tools 权限（放宽 = 退化，棘轮拒绝）
- 不得删除 agent body 已有 SOP 步骤（除非评分证明冗余）
- 不得改动 plugin 自带 agent
- 改动前必须跑 `.evolve/scripts/backup.sh` 快照到 `.evolve/baselines/`

## 未启用项（TBD）
- `.github/workflows/weekly-audit.yml.disabled` → 后续启用为 cron 自动审计
- `.evolve/scripts/audit.sh` 目前只提示用户手动触发 skill，未来可接 claude CLI 自动调度
- Layer 2 链路节点 agent（dev-router-executor 等）尚未创建，首轮进化会识别这个 gap
- 基线重置策略（当前 30 天一次）待实际运行后校准

## 下一步常见操作
- 跑首次审计：通过触发 `agent-evolver` skill（用户说"分析 agent"或"审计 agent"）
- 应用变更：触发 `agent-writer` skill（用户说"执行 agent 变更"或"处理 pending 报告"）
- 同步 skill-src 到 `~/.claude/skills/`：`bash .evolve/scripts/deploy-skills.sh`
- 手工快照：`bash .evolve/scripts/backup.sh`

## 与 skill-evolver 生态关系
- 同构不同源：结构同（Phase 0.5 结构分 / Phase 1-4 harvest-diagnose-diff-report），目标不同（agent vs skill）
- 共享数据源：都读 session transcript
- 独立运行：两者不互调，agent-writer 不碰 skill，skill-writer 不碰 agent

## 仓库布局速查
```
~/.claude/agents/
├── .gitignore
├── [38 个 agent .md]           # baseline，不随意动
├── .github/
│   ├── CLAUDE.md               # 本文件镜像，便于 GitHub Web 查看
│   └── workflows/
│       └── weekly-audit.yml.disabled
└── .evolve/
    ├── CLAUDE.md               # 本文件
    ├── README.md
    ├── docs/
    │   ├── architecture.md
    │   ├── scoring-rubric.md
    │   ├── ratchet-rules.md
    │   └── dispatch-trace-schema.md
    ├── baselines/              # backup.sh 快照
    ├── evolution-reports/      # evolver 产 pending 报告
    ├── skills-src/
    │   ├── agent-evolver/SKILL.md
    │   └── agent-writer/SKILL.md
    └── scripts/
        ├── deploy-skills.sh
        ├── backup.sh
        └── audit.sh
```
