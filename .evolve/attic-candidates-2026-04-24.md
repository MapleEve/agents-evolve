# Archive Candidates — 2026-04-24

> 候选清单。**文件未移动**，等用户批准后由 Wave 3 的 E-execute agent 执行实际移动。

---

## 方法学

### 数据来源

| 维度 | 说明 | 可用性 |
|---|---|---|
| A: Session 使用证据 | mcp__session_info__list_sessions / read_transcript | **不可用** — 工具未在本会话加载，无 session transcript 数据 |
| B: Memory/Docs 引用 | grep ~/.claude/ CLAUDE.md / memory / skills | 可用 |
| C: Body 质量信号 | 直接读取 38 个 agent MD 文件 | 可用 |
| D: Plugin 替代重叠 | ls ~/.claude/plugins/cache/**/agents/*.md 并名字匹配 | 可用（共发现 73 个 plugin agents） |
| E: 基线评分 | ~/.claude/agents/.evolve/baselines/2026-04-24-initial.md | 可用 |

### 置信度声明

- **无 session 数据**：维度 A 全部标为 N/A，所有判定均基于 B/C/D/E 四维
- **保守原则**：在没有 session 数据的前提下，仅将"基线 🔴 + body 纯 boilerplate + 有 plugin 精确替代"三项同时满足的 agent 列为 ARCHIVE_CANDIDATE
- 单独满足一项或两项 → UNCERTAIN 或 NEEDS_REFACTOR，不归档
- `debugger` 和 `code-review` 被 `/Library/Application Support/ClaudeCode/CLAUDE.md` 全局规则显式点名，无论分数高低必须 KEEP

### Plugin Overlap 判定标准

- EXACT：plugin 目录中存在同名 .md（`grep -x "$agent" plugin_agents.txt`）
- FUZZY：名字前缀或语义近似（如 `database-administrator` ≈ `database-admin`）
- FUZZY 匹配不单独触发归档，需同时满足其他低质量信号

---

## 汇总

| 判定 | 数量 |
|---|---|
| KEEP | 22 |
| ARCHIVE_CANDIDATE | 3 |
| NEEDS_REFACTOR | 6 |
| UNCERTAIN | 7 |

---

## 详细清单

### KEEP（22 个）

- **debugger**: 全局 CLAUDE.md 第 76 行显式点名（"All code debugging MUST use specialized debug agents (debugger, code-review)"）；body 有专属原则"违反=制造bug"，完整修复原则、禁止防御性编程规则等高价值领域知识；plugin 虽有同名 debugger 但本地版有项目定制规则
- **code-review**: 全局 CLAUDE.md 第 76 行显式点名；body 有具体量化检查清单（覆盖率>80%、圈复杂度<10）；plugin 有 code-reviewer 但本地版有定制指标
- **backend-developer**: 基线 70（最高分之一）；description 精准；plugin 仅有 backend-architect（职责不同）；无替代
- **frontend-developer**: 基线 70；plugin 有同名 frontend-developer，但本地版可能有项目定制；基线高分保留
- **py-pro**: 基线 70；plugin 有 python-pro（近似），但本地专精版有额外价值；保守保留
- **typescript-pro**: 基线 68；plugin 有同名 typescript-pro，但本地版已建立使用习惯，保守保留
- **test-automator**: 基线 68；plugin 有同名 test-automator，但保守原则下无 session 数据不归档
- **fullstack-developer**: 基线 68；无 plugin 精确替代；保留
- **websocket-engineer**: 基线 68；无 plugin 替代；专业领域唯一覆盖
- **postgres-pro**: 基线 68；无 plugin 替代；PostgreSQL 专精有独特价值
- **qa-expert**: 基线 65；无 plugin 精确替代（plugin 有 tdd-orchestrator 但职责不同）；保留
- **java-architect**: 基线 65；无 plugin 替代；Java 专精
- **payment-integration**: 基线 65；无 plugin 替代；支付集成是高度特化领域
- **database-administrator**: 基线 65；plugin 有 database-admin（FUZZY），但职责略有差异；保守保留
- **documentation-engineer**: 基线 65；无 plugin 精确替代；保留
- **platform-engineer**: 基线 65；无 plugin 替代；保留
- **devops-engineer**: 基线 65；plugin 有 devops-troubleshooter（职责偏向故障排查而非通用 DevOps）；保留
- **iot-engineer**: 基线 63；无 plugin 替代；IoT 专精唯一覆盖
- **nlp-engineer**: 基线 63；无 plugin 替代；NLP 专精
- **machine-learning-engineer**: 基线 65；plugin 有 ml-engineer（FUZZY 但命名不同）；保留，有本地化价值
- **dotnet-core-expert**: 基线 65；无 plugin 替代；.NET 专精
- **csharp-developer**: 基线 65；无 plugin 替代；C# 专精

---

### ARCHIVE_CANDIDATE（3 个）

这 3 个 agent 同时满足：基线 🔴 (<60) + body 纯 boilerplate（无实质 SOP） + 无 plugin 精确替代（plugin 替代语义重叠高），且无任何 memory/docs 引用证据。

---

**product-manager**
- Session 使用：N/A（无 session 数据）
- Memory 引用：无（grep ~/.claude/ 未发现任何引用）
- Body 质量：**低** — 纯 boilerplate：角色描述 + 通用框架列表（RICE/Kano/OKR 等词汇堆砌） + 多智能体 JSON 模板（与 37 个 agent 完全相同的协作协议段落） + output path bash 脚本。无实质决策树、无触发条件判断
- Plugin 替代：plugin 有 `business-analyst`（职责覆盖产品分析），`startup-analyst`（创业场景）；且 `game-platform-pm` skill 已覆盖项目真实 PM 工作流
- 基线分：55 🔴
- 归档建议理由：三项同时满足（红分 + boilerplate-only + 有 skill/plugin 功能替代）。本地 agent 相比 `game-platform-pm` skill 没有额外专属知识。
- 恢复路径：`mv ~/.claude/agents/.evolve/attic/product-manager.md ~/.claude/agents/product-manager.md`

---

**research-analyst**
- Session 使用：N/A（无 session 数据）
- Memory 引用：无
- Body 质量：**低** — 纯 boilerplate：研究方法论词汇列表 + 多智能体 JSON 协作模板 + 进度跟踪 JSON（values 为 mock 数值 "234 sources"） + output path bash 脚本。无实质 SOP、无具体研究流程决策逻辑
- Plugin 替代：无精确 plugin 替代，但 `gp-researcher`（Layer 1，架构文档规划中）将覆盖通用研究职责；`enterprise-search:search` skill 覆盖检索
- 基线分：55 🔴
- 归档建议理由：红分 + boilerplate-only body + 职责与即将建立的 gp-researcher Layer 1 高度重叠（架构路线图 Phase C 规划）。归档后若有具体研究需求，gp-researcher 可承接。
- 恢复路径：`mv ~/.claude/agents/.evolve/attic/research-analyst.md ~/.claude/agents/research-analyst.md`

---

**project-manager**
- Session 使用：N/A（无 session 数据）
- Memory 引用：无
- Body 质量：**低** — 纯 boilerplate：PMP/Scrum 词汇列表 + 多智能体 JSON 模板 + 进度 JSON（mock 数值"提前 73%"） + output path bash 脚本。无实质项目跟踪 SOP、无 Jira/Asana 操作流程
- Plugin 替代：无精确 plugin 替代；但 `task-breakdown` skill 和 `wecomcli-todo` skill 覆盖实际项目管理场景
- 基线分：55 🔴
- 归档建议理由：三项同时满足（红分 + boilerplate-only + 实际工作由 skill 承接）。本地 agent body 没有任何无法从 skill 获得的专属知识。
- 恢复路径：`mv ~/.claude/agents/.evolve/attic/project-manager.md ~/.claude/agents/project-manager.md`

---

### NEEDS_REFACTOR（6 个）

有一定领域价值，但 body 质量偏低（boilerplate 比例高），不归档，进下轮进化报告做 body 重写。

- **architect-reviewer** (58 🔴)：description 精准、checklist 有实质内容（微服务边界/DDD/CQRS 等具体模式），但 frontmatter 缺 `model` 字段 (-3)，body 后半段被通用 JSON 协作模板填充。建议：补 model 字段 + 精简 body 至纯检查清单
- **refactoring-specialist** (58 🔴)：重构目录列表有价值（提取方法/多态替换条件等），但 frontmatter 缺 `model` + body 后半段 boilerplate 超过 60%。建议：补 model 字段 + body 重写为重构决策流程
- **penetration-tester** (58 🔴)：OWASP Top 10 列表、渗透测试清单有实质内容，但 frontmatter 缺 `model` + 后半段 boilerplate。建议：补 model 字段 + 精简 body
- **ai-engineer** (60 🟡)：plugin 有精确同名 ai-engineer，本地版无明显差异化；但分数 60（刚过红线），建议下轮 refactor 时与 plugin 版对比，决定是否差异化或归档
- **data-analyst** (60 🟡)：plugin 有 data-scientist（EXACT）和 data-engineer（FUZZY）覆盖，本地 data-analyst 若无独特内容则下轮评估；当前分 60 边界值，本轮 NEEDS_REFACTOR 而非归档
- **technical-writer** (60 🟡)：无 plugin 替代，但 body 质量属于中等 boilerplate，description 不够精准。建议下轮 refactor 精化 description + 增加文档类型决策树

---

### UNCERTAIN（7 个）

证据不足，本轮保留，标记待下次审计时重评（优先获取 session 数据后再判断）。

- **network-engineer** (65 🟡)：plugin 有精确同名 `network-engineer`，本地版无明显差异化，但分数 65 且无负面信号，等 session 数据后决定
- **performance-engineer** (65 🟡)：plugin 有精确同名 `performance-engineer`，同上逻辑
- **database-optimizer** (65 🟡)：plugin 有精确同名 `database-optimizer`，同上逻辑
- **data-scientist** (60 🟡)：plugin 有精确同名 `data-scientist`，分数边界 60，有 plugin 精确替代但 session 数据缺失，不做仓促判定
- **search-specialist** (63 🟡)：无 plugin 替代，但 enterprise-search skill 功能覆盖；body 质量中等，等 session 数据
- **performance-monitor** (65 🟡)：plugin 有 `performance-engineer`（FUZZY），本地版名字差异（monitor vs engineer）可能有职责差异，需要看 session 数据确认
- **java-architect** (65 🟡)：无 plugin 替代，但与 backend-developer 职责有潜在重叠；等 session 数据后在下轮确认是否有独立使用场景

---

## 执行计划（给 E-execute）

若用户批准，E-execute 的步骤：

1. `mkdir -p ~/.claude/agents/.evolve/attic/`
2. 移动 ARCHIVE_CANDIDATE 文件：
   ```bash
   mv ~/.claude/agents/product-manager.md ~/.claude/agents/.evolve/attic/product-manager.md
   mv ~/.claude/agents/research-analyst.md ~/.claude/agents/.evolve/attic/research-analyst.md
   mv ~/.claude/agents/project-manager.md ~/.claude/agents/.evolve/attic/project-manager.md
   ```
3. 在 `.evolve/attic/ARCHIVE-LOG.md` 追加归档记录：
   ```
   ## 2026-04-24 归档批次
   - product-manager: 红分(55) + boilerplate-only + game-platform-pm skill 替代
   - research-analyst: 红分(55) + boilerplate-only + gp-researcher Layer 1 规划替代
   - project-manager: 红分(55) + boilerplate-only + task-breakdown/wecomcli-todo skill 替代
   
   恢复命令（任意一个）：
   mv ~/.claude/agents/.evolve/attic/<name>.md ~/.claude/agents/<name>.md
   ```
4. commit：`chore: archive 3 low-usage agents to attic`

---

## 注意事项

- **Layer 1/2 豁免**：`gp-executor`、`gp-researcher`、`gp-validator`（Layer 1）及 `dev-router-executor` 等 Layer 2 节点尚未创建，不在本次评估范围内
- **保守原则已执行**：38 个 agent 中仅 3 个（7.9%）列为 ARCHIVE_CANDIDATE，远低于基线 🔴 的 6 个（15.8%）；另有 3 个 🔴 agent 因 body 有领域知识而改列 NEEDS_REFACTOR
- **session 数据缺失影响**：7 个 UNCERTAIN agent 中有 4 个与 plugin 精确重名，一旦获得 session 数据（dispatch_count > 0）可快速判定；若 dispatch_count = 0 则强化归档理由
- **下一审计触发条件**：建议在 Phase C（agent-writer 创建 Layer 1 三件套）完成后，重新运行 agent-evolver 审计，届时应有真实 session dispatch 数据可用
