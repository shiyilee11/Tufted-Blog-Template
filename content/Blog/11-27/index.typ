#import "../index.typ": template, tufted

#show: template.with(
  title: "Agentic AI（3）｜ 综合整理（基于2026 Google的5-Days Course）",
  description: "从任务执行与系统改进两条闭环出发，梳理 Agent 的工具契约、上下文与记忆、分层评估、权限和生产运行，并以病例与文献检索说明如何落地。",
  date: datetime(year: 2026, month: 8, day: 19),
  category: "工程实践",
  lang: "zh",
)

= Agentic AI（3）｜ 综合整理（基于2026 Google的5-Days Course）

#tufted.post-meta(
  date: datetime(year: 2026, month: 11 ,day: 27),
  tags: ("Agent", "MCP", "上下文工程", "评估", "生产部署"),
)

#tufted.margin-note[
  *阅读提示*：把Agent 基础，依旧是清理存货，终于清理完了。食用愉快～🧹
]

== *导言*
#figure(caption: "引言")[
  #image("imgs/1.png", width: 40%)
]
Agent 围绕目标，根据当前上下文提出下一步，通过工具获取信息或执行动作，再依据真实返回继续推进。应用程序则负责状态、权限、预算、校验和退出条件。

```text
任务执行：目标 → 组装上下文 → 决策 → 校验与执行 → 更新状态 → 继续或交付
系统改进：运行记录 → 评估与归因 → 修改 → 回归测试 → 发布 → 再次观察
```


== *模型*

=== *组件*
#figure[
  #image("imgs/2.png", width: 40%)
]
#table(
  columns: (auto, 1fr),
  table.header([*组件*], [*主要职责*]),
  [模型], [理解任务、选择工具、提出参数、解释结果、组织答案],
  [工具], [查询外部信息、运行计算或执行有明确边界的操作],
  [编排器], [维护状态、选择分支、管理预算、重试、暂停与停止],
  [运行服务], [身份认证、持久化、队列、部署、监控和审计],
)


=== *Agent*
#figure[
  #image("imgs/3.png", width: 40%)
]
- *一次生成*：输入输出明确，普通模型调用即可。
- *检索增强*：主要困难是找到资料依据，可先用固定 RAG 流程。
- *固定工作流*：步骤和分支可以提前规定，由程序控制更容易测试。
- *动态 Agent*：后续动作确实需要依据中间观察调整。
- *多 Agent*：独立上下文、权限隔离、并行或独立核验带来可测收益。

#figure[
  #image("imgs/4.png", width: 40%)
]

== *工具*

=== *完整的调用链*
#figure[
  #image("imgs/5.png", width: 40%)
]
```text
提供工具定义 → 模型提出调用 → 参数与权限校验 → 执行
                                              ↓
下一轮上下文 ← 结果筛选与记录 ← 成功 / 空结果 / 失败 / 部分成功
```

工具既要让模型理解何时使用，也要让程序可以验证和执行。合适的粒度是：*一个语义完整、输入输出明确、执行结果可检查的操作*。
#figure[
  #image("imgs/6.png", width: 40%)
]

=== *MCP*
#figure[
  #image("imgs/7.png", width: 40%)
]
MCP 中，Host 承载应用，Client 负责协议连接，Server 暴露能力并连接后端。它们是软件角色，不是三个语言模型。

Tools 表示可执行能力，Resources 表示可读取资源，Prompts 表示可复用提示模板；其他交互能力是否可用，取决于协议版本和双方协商。标准化可减少应用与外部系统之间重复编写适配器，但不会自动保证工具可靠、数据可信或访问安全。

*权限必须在执行时落实。* 参数 schema 校验之后，还要检查身份、资源归属和业务约束。凭证由服务管理，不交给模型保存。网页、文档和工具返回中的指令应视为不可信内容，不能覆盖系统规则或授权边界。

== *上下文工程*

=== *Context、Session、State 与 Memory*

#table(
  columns: (auto, 1fr, 1fr),
  table.header([*对象*], [*含义*], [*示例*]),
  [Context], [某一次模型调用实际收到的信息], [任务、规则、证据片段、工具定义],
  [Session], [连续交互中的事件记录及关联信息], [输入、调用、返回与时间顺序],
  [State], [当前任务的结构化进度与中间结果], [候选集合、已查来源、待补证据],
  [Memory], [面向以后使用而提炼和维护的信息], [用户确认的项目筛选标准],
  [知识库], [应用可检索、引用的资料来源], [论文、病例、本体与数据库],
)
#figure[
  #image("imgs/8.png", width: 40%)
]

== *评估*

#figure[
  #image("imgs/9.png", width: 40%)
]

#figure[
  #image("imgs/10.png", width: 40%)
]

== *生产运行*
#figure[
  #image("imgs/11.png", width: 40%)
]
=== *状态、恢复与副作用*

持久化状态应独立于短生命周期的执行进程；长任务使用后台执行和明确进度。恢复时要判断哪些操作已经完成，不能简单从头重跑。

重试必须有次数、时间和成本上限。对于写入、扣费和发送消息等动作，要使用幂等键、去重记录或其他业务机制；网络超时只说明结果未知，不说明动作没有发生。


=== *发布门禁与版本范围*

Agent 版本不仅包含代码，还包含提示词、模型配置、工具 schema、检索配置、记忆结构、业务规则和评测集。

```text
提交检查 → 关键行为回归 → 预发布集成与故障测试 → 小流量发布
                                                    ↓
                                       观察 → 放量 / 降级 / 回退
```





== *索引*

- _Introduction to Agents_：目标、执行循环与职责划分。
- _Agent Tools & Interoperability with MCP_：工具契约与能力接入。
- _Context Engineering: Sessions, Memory_：上下文、状态与记忆维护。
- _Agent Quality_：端到端评价、过程归因与观测。
- _Prototype to Production_：运行、发布与持续改进。

延伸阅读：#link("../information-decision/")[信息论｜信息价值与最优决策]，从决策收益与获取成本理解工具调用；#link("../10-25/")[评估系统｜Benchmark 的构建与评估标准]，补充评测设计。