# 三层 Agent 架构

## 现状（baseline 2026-04-24）

`~/.claude/agents/` 顶层 38 个 agent，均为扁平的领域专家（Layer 3），缺 Layer 1 通用基座和 Layer 2 链路节点。

## 目标三层架构

### Layer 1：通用基座（General-Purpose Locked）

替代赤膊 `general-purpose` subagent。三个定位清晰、tools 收紧的基座：

| Agent | 职责 | Tools 范围 |
|-------|------|-----------|
| `gp-executor` | 执行型：文件创建/修改、命令运行 | Read/Write/Edit/Bash/Glob/Grep |
| `gp-researcher` | 研究型：WebSearch/WebFetch/MCP 调研 | Read/Grep/Glob/WebSearch/WebFetch |
| `gp-validator` | 校验型：静态检查、测试、规则验证 | Read/Grep/Glob/Bash（只读命令） |

tools 锁定是红线：放宽 = 棘轮回滚。

### Layer 2：链路节点（Pipeline Node Agents）

与 `main-router` / `dev-router` skill 的节点一一对应。body 内嵌 SOP，**不依赖 dispatch prompt 注入**（因为 Claude Code frontmatter 不支持 skills 字段自动加载）。

例如：
- `dev-router-executor` — dev-router 决定派发后的执行节点
- `prd-writer-executor` — game-platform-pm 的 PRD 生成节点
- `prototype-fork-verifier-runner` — fork-verifier 的独立校验沙箱运行节点

> 关键原则：subagent body 就是 system prompt。SOP inline 到 body 里，让 agent"自带 skill"，避免调度时还要额外 prompt 注入。

### Layer 3：领域专家（Domain Specialists）

现有 38 个精简版，每个专注单一领域（`ai-engineer`, `backend-developer`, `architect-reviewer` 等）。

进化方向：
- 清理与 Layer 1/2 重叠的部分
- frontmatter 的 tools 从"缺省"改成显式列表
- description 精准化，避免被误触发

## 为什么不靠 dispatch prompt 注入 SOP？

Claude Code subagent frontmatter 官方只支持：`name`, `description`, `model`, `tools`, `color`。

没有 `skills:` 字段。`description` 里写再多也只影响路由决策，不会自动加载 skill 文件到 agent context。

因此**SOP 必须写在 body 里**，让每个 agent 在被派发时就带着 SOP 运行。

## 演进路径

1. **Phase A**（当前 baseline）：38 个 Layer 3 扁平 agent
2. **Phase B**：agent-evolver 首轮审计识别 gap，在报告里建议创建 Layer 1 三件套
3. **Phase C**：agent-writer 按报告创建 `gp-executor/researcher/validator`，新 agent 放顶层 .md
4. **Phase D**：根据 main-router / dev-router 的实际派发记录，建议创建高频 Layer 2 节点
5. **Phase E**：Layer 3 精简（去重叠、锁 tools、精化 description）
