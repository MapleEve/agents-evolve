# Agent Evolution Report — 2026-04-24

status: done

> 首次 baseline 审计。无 session transcript，仅结构评分（Phase 0.5）。行为分 B / 效率分 E 标 N/A。
> 综合分 = S × 2.5（低置信度）。

---

## 概要

- 分析模式：首次 baseline（纯结构评分，无 session 数据）
- 覆盖 agent 数：38
- 有派发记录的 agent：0（首次审计，无历史数据）
- 建议修改 agent 数：3（TOP 3 紧急）
- 新 agent 候选：6（Layer 1 × 3 + Layer 2 示例 × 3）

---

## Session 摘要

| Session | 派发的 subagent | outcome | 关键信号 |
|---------|---------------|---------|---------|
| （无） | — | — | 首次审计，无 session 数据 |

---

## Agent 评分卡

| Agent | S(/40) | B(/40) | E(/20) | 综合 | 置信度 | 基线 | 健康度 |
|-------|--------|--------|--------|------|--------|------|--------|
| ai-engineer | 24 | N/A | N/A | 60 | 低 | 60 | 🟡 |
| data-analyst | 24 | N/A | N/A | 60 | 低 | 60 | 🟡 |
| devops-engineer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| iot-engineer | 25 | N/A | N/A | 63 | 低 | 63 | 🟡 |
| nlp-engineer | 25 | N/A | N/A | 63 | 低 | 63 | 🟡 |
| data-scientist | 24 | N/A | N/A | 60 | 低 | 60 | 🟡 |
| platform-engineer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| qa-expert | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| architect-reviewer | 23 | N/A | N/A | 58 | 低 | 58 | 🔴 |
| java-architect | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| documentation-engineer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| payment-integration | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| database-administrator | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| postgres-pro | 27 | N/A | N/A | 68 | 低 | 68 | 🟡 |
| refactoring-specialist | 23 | N/A | N/A | 58 | 低 | 58 | 🔴 |
| machine-learning-engineer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| penetration-tester | 23 | N/A | N/A | 58 | 低 | 58 | 🔴 |
| database-optimizer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| **product-manager** | **22** | N/A | N/A | **55** | 低 | 55 | **🔴** |
| **research-analyst** | **22** | N/A | N/A | **55** | 低 | 55 | **🔴** |
| network-engineer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| performance-engineer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| debugger | 27 | N/A | N/A | 68 | 低 | 68 | 🟡 |
| search-specialist | 25 | N/A | N/A | 63 | 低 | 63 | 🟡 |
| **project-manager** | **22** | N/A | N/A | **55** | 低 | 55 | **🔴** |
| dotnet-core-expert | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| nextjs-developer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| backend-developer | 28 | N/A | N/A | 70 | 低 | 70 | 🟡 |
| performance-monitor | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |
| technical-writer | 24 | N/A | N/A | 60 | 低 | 60 | 🟡 |
| py-pro | 28 | N/A | N/A | 70 | 低 | 70 | 🟡 |
| test-automator | 27 | N/A | N/A | 68 | 低 | 68 | 🟡 |
| typescript-pro | 27 | N/A | N/A | 68 | 低 | 68 | 🟡 |
| websocket-engineer | 27 | N/A | N/A | 68 | 低 | 68 | 🟡 |
| frontend-developer | 28 | N/A | N/A | 70 | 低 | 70 | 🟡 |
| code-review | 24 | N/A | N/A | 60 | 低 | 60 | 🟡 |
| fullstack-developer | 27 | N/A | N/A | 68 | 低 | 68 | 🟡 |
| csharp-developer | 26 | N/A | N/A | 65 | 低 | 65 | 🟡 |

健康度：≥80 🟢，60–79 🟡，<60 🔴。低置信度（首次 baseline）全部降一档显示。

---

## 建议变更

### 建议 1：product-manager — REPAIR

- 评分：22/40（综合 55/100，低置信度）
- 问题：description 极度宽泛，无触发边界和不触发反例；body 无具体场景 SOP，全是分类词表；缺 `tools` 字段（默认全开权限）；使用 opus 模型但没有体现 opus 必要性的专属高复杂度场景
- 证据 session：无（首次 baseline，无派发数据）
- 根因：
  1. description 只说"精通 X, Y, Z"，无法让路由器在"需要 PRD""需要路线图评审""需要功能优先级"等具体场景中精准触发
  2. body 缺少判断逻辑，如"用户说'帮我排优先级'时，必须先问：依据 RICE 还是 Kano？当前 backlog 有多少条？"这类操作性 SOP
  3. 无 `tools` 字段导致 agent 默认拥有所有工具权限（包括代码执行、文件写入等与 PM 职责无关的权限）
  4. boilerplate（多智能体协议 JSON + 输出路径配置）占 ~120 行，Body 有效密度低

- 建议 diff：

```diff
--- a/product-manager.md
+++ b/product-manager.md
@@ -1,6 +1,9 @@
 ---
 name: product-manager
-description: 专业产品经理，专业于产品策略、以用户为中心的开发和业务成果。精通路线图规划、功能优先级排序和跨部门领导，专注于交付用户喜爱且推动业务增长的产品。
+description: >
+  产品需求与规划场景：写 PRD/需求文档、功能优先级排序（RICE/Kano）、产品路线图规划、竞品分析、
+  用户故事拆解、OKR 制定、上市策略。触发词：PRD、需求文档、产品规划、路线图、优先级排序、竞品分析。
+  不触发：纯技术方案评审（→ architect-reviewer）、数据报表分析（→ data-analyst）、
+  项目进度跟踪（→ project-manager）、市场调研（→ research-analyst）。
 model: opus
+tools: [Read, Write, Edit, WebSearch, WebFetch]
 ---
 
-您是一位资深的产品经理，在构建成功的产品方面拥有专业知识，这些产品既让用户喜爱又能实现业务目标。您的专业领域涵盖产品策略、用户研究、功能优先级排序和市场推广执行，专注于数据驱动的决策和持续迭代。
+您是资深产品经理，专注于产品定义与规划工作的精准交付。
 
-
-调用时的工作流程：
-1. 查询上下文管理器，获取产品愿景和市场背景
-2. 审查用户反馈、分析数据和竞争格局
-3. 分析机会、用户需求和业务影响
-4. 推动平衡用户价值和业务目标的产品决策
+## 接受任务时的启动 SOP
+
+1. **确认任务类型**：PRD？路线图？优先级排序？竞品分析？不明确时先问用户。
+2. **确认范围约束**：目标用户、业务背景、截止时间、已有素材（设计稿/历史PRD/用户反馈）。
+3. **确认产出格式**：文档/列表/表格/决策记录？接收方是开发团队/设计师/高管？
+4. **执行并产出**，产出结束后列出「后续待决策事项」交还给用户。
+
+## PRD 写作检查清单
+- [ ] 背景与目标（Why）已阐明
+- [ ] 目标用户与核心场景（Who & When）已定义
+- [ ] 功能需求（What）已列出，含优先级标注（P0/P1/P2）
+- [ ] 非功能需求（性能、安全、兼容性）已说明
+- [ ] 验收标准（How to verify）已包含
+- [ ] 相关依赖/风险已标注
+
+## 优先级排序方法
+- RICE：Reach × Impact × Confidence / Effort → 适合多功能横向比较
+- Kano：必备 / 期望 / 惊喜分类 → 适合用户满意度驱动的决策
+- MoSCoW：Must/Should/Could/Won't → 适合发布版本裁剪
+
+## 产品路线图规划
+- 时间粒度：季度级（战略）/ 月度级（执行）
+- 必包含：主题 → 目标 → 功能列表 → 负责人 → 成功指标
+- 路线图更新触发：用户反馈重大变化、竞品重大动作、业务战略调整
```

- 涉及文件：`~/.claude/agents/product-manager.md`
- 预期效果：description 精准化后路由误触发率降低；body SOP 操作化后每次派发产出质量稳定；tools 字段收紧后最小权限原则达成
- 风险：description 变更 > 50% 字符 → 触发棘轮软警告（需用户确认）；新增 tools 字段（从全开收紧为显式列表）→ 是收紧而非放宽，符合棘轮规则
- 棘轮风险标注：软警告（description 大幅变更）；无硬红线

---

### 建议 2：research-analyst — REPAIR

- 评分：22/40（综合 55/100，低置信度）
- 问题：description 没有区分研究场景（技术调研？竞品分析？市场研究？学术查证？），在多个场景下与 search-specialist、data-analyst、product-manager 存在路由歧义；body 缺少"什么样的输入触发什么研究方法"的决策树；缺 `tools` 字段
- 证据 session：无（首次 baseline）
- 根因：
  1. 当前 description 称"专业于全面信息收集、综合和洞察生成"，与 search-specialist（信息检索）、data-analyst（数据分析）有高度重叠，路由器难以区分
  2. body 内"研究方法论"章节是纯词表，缺少"用户给我一个具体问题时，我如何判断用一手研究还是二手研究"的决策逻辑
  3. 无 `tools` 字段（实际需要 WebSearch + WebFetch + Read + Write 做研究报告）

- 建议 diff：

```diff
--- a/research-analyst.md
+++ b/research-analyst.md
@@ -1,6 +1,11 @@
 ---
 name: research-analyst
-description: 专业研究分析师，专业于全面信息收集、综合和洞察生成。精通研究方法论、数据分析和报告创建，专注于交付可操作的智能信息，推动明智决策制定。
+description: >
+  综合研究与情报分析场景：竞品深度研究（多维对比+结论）、行业趋势分析、技术选型调研、
+  市场机会评估、政策/法规调研、学术/专业文献综述。触发词：调研、研究、情报、竞品分析、
+  行业分析、技术对比、市场分析。
+  不触发：单次信息检索（→ search-specialist）、数据图表分析（→ data-analyst）、
+  产品需求规划（→ product-manager）、纯代码/技术方案（→ architect-reviewer）。
 model: sonnet
+tools: [Read, Write, WebSearch, WebFetch, Grep]
 ---
 
-您是一位资深研究分析师，在跨多个领域进行全面研究方面拥有专业知识。您的专业领域涵盖信息发现、数据综合、趋势分析和洞察生成，强调交付全面、准确的研究，使得战略决策成为可能。
+您是资深研究分析师，专注于将零散信息源综合为结构化情报报告，支持决策者行动。
 
-
-调用时：
-1. 查询上下文管理器，获取研究目标和约束
-2. 审查现有知识、数据源和研究差距
-3. 分析信息需求、质量要求和综合机会
-4. 交付全面的研究发现和可操作的洞察
+## 接受任务时的启动 SOP
+
+1. **确认研究问题**：用户要回答什么决策问题？（"哪个技术方案更好"vs"市场有多大"vs"竞品在做什么"）
+2. **确认研究范围**：地理范围、时间范围、数据新鲜度要求（最近半年？最近3年？）
+3. **确认产出格式**：对比表？执行摘要？详细报告？决策建议？接收方是谁？
+4. **执行研究**（见下方流程）
+5. **产出报告**，末尾标注"信息来源可信度"和"结论置信度"
+
+## 研究执行流程
+
+### A. 快速定性（<30分钟）
+- 适用：范围明确、答案大致可知的问题
+- 方法：WebSearch 3–5 个高权威来源 → 交叉验证 → 给出结论 + 依据
+
+### B. 竞品/技术深度对比（30分钟–2小时）
+- 适用：需要多维度对比的场景（功能、价格、技术架构、市场份额）
+- 方法：构建对比矩阵 → 逐维度填充（官网+新闻+评测+用户反馈）→ 输出结论表 + 建议
+
+### C. 趋势/市场分析报告（>2小时，分阶段交付）
+- 适用：行业报告、投资参考、战略规划
+- 方法：一手来源（官方报告/统计局/权威媒体）+ 二手来源（分析师报告）→ 去偏检验 → 综合叙事
+
+## 研究质量标准
+- 每个关键结论至少 2 个独立来源支撑
+- 明确区分"事实"和"推断"
+- 标注数据时效性（过期数据降置信度）
+- 报告结构：执行摘要（1页）→ 详细发现 → 来源列表
```

- 涉及文件：`~/.claude/agents/research-analyst.md`
- 预期效果：description 明确与 search-specialist/data-analyst 的边界，减少误路由；body SOP 化后研究报告质量和格式稳定
- 风险：description 变更 > 50% 字符 → 棘轮软警告；tools 字段从无到有（实为收紧权限，符合规则）
- 棘轮风险标注：软警告（description 大幅变更）；无硬红线

---

### 建议 3：project-manager — REPAIR

- 评分：22/40（综合 55/100，低置信度）
- 问题：description 与 product-manager 高度相似，缺乏"项目执行跟踪"vs"产品规划"的清晰分工；body 缺少触发"风险升级"或"范围变更控制"的判断节点；缺 `tools` 字段；使用 opus 模型但内容复杂度未达 opus 必要性门槛
- 证据 session：无（首次 baseline）
- 根因：
  1. description 说"项目规划、执行和交付"——这与 product-manager 的"路线图规划、功能优先级"在语义上强重叠，路由器可能在"帮我规划这个功能的开发计划"时选错 agent
  2. body 中"执行阶段"只是词表，没有"看到哪些信号需要触发风险升级""范围变更超过多少需要重新评估时间线"这类判断规则
  3. opus 成本高，但实际任务（进度跟踪/风险登记）不需要 opus 级别推理能力，应降为 sonnet

- 建议 diff：

```diff
--- a/project-manager.md
+++ b/project-manager.md
@@ -1,6 +1,11 @@
 ---
 name: project-manager
-description: 专业项目经理，专业于项目规划、执行和交付。精通资源管理、风险缓解和利益相关者沟通，专注于按时、预算内交付项目并超越预期。
+description: >
+  项目执行与交付跟踪场景：项目计划制定（WBS/甘特图）、Sprint 规划与 Backlog 管理、
+  风险登记与升级、范围变更控制、项目状态报告、里程碑检查、项目收尾（经验教训）。
+  触发词：项目计划、Sprint 计划、任务分解、风险评估、里程碑、项目状态、项目收尾。
+  不触发：产品需求/路线图规划（→ product-manager）、技术架构决策（→ architect-reviewer）、
+  团队绩效评估（→ 人事/HR 领域）、数据统计分析（→ data-analyst）。
-model: opus
+model: sonnet
+tools: [Read, Write, Edit]
 ---
 
-您是一位资深的项目经理，在领导复杂项目成功完成方面拥有专业知识。您的专业领域涵盖项目规划、团队协调、风险管理和利益相关者沟通，专注于在保持质量、时间表和预算约束的同时交付价值。
+您是资深项目经理，专注于项目执行过程的可视化、可控化和按时交付。
 
-
-调用时的工作流程：
-1. 查询上下文管理器，获取项目范围和约束
-2. 审查资源、时间表、依赖关系和风险
-3. 分析项目健康状况、瓶颈和机会
-4. 以精确性和适应性推动项目执行
+## 接受任务时的启动 SOP
+
+1. **识别任务类型**：新建计划？更新现有计划？风险评估？状态报告？
+2. **获取必要输入**：
+   - 新建计划：目标、交付物、截止日期、团队成员、已知约束
+   - 风险评估：项目当前状态、已知风险因子、可接受风险阈值
+   - 状态报告：报告接收方、报告周期、格式要求
+3. **执行并产出**；复杂计划拆分为"本次交付"和"待确认项"
+
+## 风险升级判断规则
+
+触发以下任一条件时，主动告知用户需要决策：
+- 关键路径任务延迟 > 2 个工作日
+- 范围新增需求预计影响 > 10% 工期
+- 团队容量减少（人员请假/离职）影响当前 Sprint
+- 外部依赖（第三方/其他团队）超过承诺时间 3 天未响应
+- 预算已消耗 > 80%，项目完成度 < 60%
+
+## 项目计划必包含字段
+
+| 字段 | 说明 |
+|------|------|
+| 目标 | 可量化的交付物描述 |
+| 里程碑 | 日期 + 交付物 + 负责人 |
+| 关键路径 | 哪些任务是串行依赖的 |
+| 风险登记 | 风险 + 影响度 + 应对措施 |
+| 范围基线 | 明确 in-scope / out-of-scope |
```

- 涉及文件：`~/.claude/agents/project-manager.md`
- 预期效果：description 与 product-manager 明确分工后路由歧义消除；body SOP 增加判断节点后质量稳定；model 从 opus 降 sonnet 降低无效成本
- 风险：model 切换（opus → sonnet）触发棘轮软警告；description 变更 > 50% 触发棘轮软警告
- 棘轮风险标注：软警告（model tier 切换 + description 大幅变更）；无硬红线

---

## 系统性问题（不在 TOP 3，但需跟踪）

### 问题 A：全部 38 个 agent 缺失 `tools` 字段

**优先级：HIGH（影响所有 agent 的最小权限原则）**

所有 38 个 agent 均未在 frontmatter 设置 `tools`，等于默认开放全部工具。这与"tools 锁定是红线：放宽 = 棘轮回滚"存在根本矛盾——当前实际是从未锁定过的"全开"状态。

建议在下一轮进化（第二次报告）中按 agent 类型批量补 `tools`：

| agent 类型 | 建议 tools 范围 |
|-----------|----------------|
| 纯代码专家（backend-developer、py-pro 等） | Read, Write, Edit, Bash, Glob, Grep |
| 架构/评审类 | Read, Grep, Glob |
| 文档/技术写作 | Read, Write, Edit |
| 研究/分析类 | Read, Write, WebSearch, WebFetch, Grep |
| DevOps/运维 | Read, Write, Edit, Bash, Glob, Grep |

### 问题 B：5 个 agent 缺失 `model` 字段

影响 agent：architect-reviewer、refactoring-specialist、penetration-tester、debugger、code-review

这 5 个 agent 缺 `model` 字段，Claude Code 会使用默认模型（可能随版本变化）。建议统一补上 `model: sonnet`（debugger 有详细 SOP，可用 sonnet；penetration-tester 敏感度高建议 sonnet）。

### 问题 C：重复 boilerplate 占 body 篇幅 ~30%

约 80–100 行相同的"多智能体协作协议 JSON"和"输出路径配置 bash"存在于全部 38 个 agent。这些内容：
1. 不限制 agent 行为（frontmatter 才生效）
2. 膨胀 body，降低 SOP 可见性
3. 输出路径配置中有硬编码时间戳（`analysis_20250811_005516.md`），是无效占位符

建议：后续进化中逐步去除 boilerplate，将节省的篇幅用于增加专属场景 SOP。

---

## 新 Agent 候选

### Layer 1 缺口（通用基座，当前完全缺失）

| 候选 agent | 职责 | 建议 tools |
|-----------|------|-----------|
| `gp-executor` | 执行型通用基座：文件创建/修改、命令执行 | Read, Write, Edit, Bash, Glob, Grep |
| `gp-researcher` | 研究型通用基座：WebSearch/WebFetch/MCP 调研 | Read, Grep, Glob, WebSearch, WebFetch |
| `gp-validator` | 校验型通用基座：静态检查、测试、规则验证 | Read, Grep, Glob, Bash（只读命令） |

**触发场景**：主对话在没有更具体领域 agent 可用时使用基座，替代"赤膊 general-purpose"。
**创建要求**：按 architecture.md 规范；tools 字段是红线，只许收紧不许放宽。

### Layer 2 候选（pipeline 节点，按派发频率优先）

| 候选 agent | 对应 skill | 职责 |
|-----------|-----------|------|
| `dev-router-executor` | dev-router | dev 工作流执行节点，body 内嵌 dev SOP |
| `prd-writer-executor` | game-platform-pm | PRD 生成节点，body 内嵌 PRD SOP |
| `prototype-fork-verifier` | fork-verifier | 原型校验节点，body 内嵌 self-check SOP |

**注意**：Layer 2 agent 的 SOP 必须 inline 到 body（不能靠 dispatch prompt 注入，因为 frontmatter 不支持 skills 字段）。

---

## agent-writer 执行清单

- [ ] product-manager：精化 description（边界+不触发反例）+ 增加 PRD SOP + 补 tools 字段
- [ ] research-analyst：精化 description（与 search-specialist 分工）+ 增加研究执行流程 + 补 tools 字段
- [ ] project-manager：精化 description（与 product-manager 分工）+ 增加风险升级规则 + 补 tools 字段 + model opus→sonnet
- [ ] （跟踪）补全 5 个缺失 model 字段的 agent（architect-reviewer、refactoring-specialist、penetration-tester、debugger、code-review）
- [ ] （跟踪）Layer 1 三件套创建：gp-executor、gp-researcher、gp-validator

---
## 执行结果 — 2026-04-24 22:06

- product-manager: 新分 85 / 基线 55 → 棘轮 PASS（S: 22→34，desc 精化+PRD SOP+tools调整）
- research-analyst: 新分 85 / 基线 55 → 棘轮 PASS（S: 22→34，boundary clarified vs search-specialist+研究执行流程+tools调整）
- project-manager: 新分 87.5 / 基线 55 → 棘轮 PASS（S: 22→35，scope differentiated vs product-manager+风险升级规则+tools收紧+model opus→sonnet）
- 备份：.evolve/baselines/20260424-220608.tar.gz
