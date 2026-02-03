1. 请你阅读 GitHub 仓库 GeminiLight/flag-vne 的 README 与目录结构，输出：
1) 项目入口（main.py / args.py）如何把 solver_name 映射到具体求解器；
2) vne_simulator 下的核心模块（base / data / solver / utils）的职责；
3) solver 体系里 “heuristic / learning / meta_heuristic” 的边界与调用关系；
4) 特别标注：vne_simulator/solver/learning/flag_vne 目录里都有哪些文件/类，哪些是 FlagVNE 主算法，哪些是它的 ablation/variation。
输出要求：用“目录→职责→关键类/函数→数据流”的结构写清楚，并给出代码定位（文件路径 + 关键类名/函数名）。

2. 请只聚焦 FlagVNE（不是其他 baseline）。根据论文/README 描述，FlagVNE 的关键设计包括：
- bidirectional action MDP（联合选择虚拟节点与物理节点）
- hierarchical decoder / bilevel policy（应对大且动态动作空间）
- meta-RL + curriculum scheduling（跨规模泛化 + size-specific policy）
请你在代码中逐一定位：每个设计对应哪些类/模块/函数/配置项；以及它们在一次决策/一次 episode 中的执行顺序（简要时序图或调用链）。

3. 请在代码里追踪 solver 的注册机制（例如 REGISTRY / registry.py / __init__.py 等），回答：
1) solver_name 字符串是如何被解析与实例化的？
2) flag_vne, flag_vne_meta_free_single_policy, flag_vne_meta_free_multi_policy, flag_vne_meta_policy, flag_vne_no_curriculum, flag_vne_unidirectional_action
这 6 个名字分别对应哪个类/文件？
3) 每个 solver_name 会启用/禁用哪些开关（例如 meta-learning、curriculum、动作定义、policy 数量等）？
输出要求：给出精确的代码入口与关键 if/flag 判断位置。

4. 请依据论文 Ablation Study 的定义 + 代码实现，给出一个“消融对照表”：
- flag_vne（完整模型）保留了哪些模块？
- flag_vne_unidirectional_action：具体把 bidirectional action 换成什么？NEA 排序在代码里怎么做、排序影响了哪一步决策？
- flag_vne_meta_free_single_policy：去掉 meta-RL 后，训练流程与 policy 结构如何变化（单一通用策略 + vanilla PPO）？
- flag_vne_meta_free_multi_policy：去掉 meta-RL 后，多策略是如何按 size 拆分、分别训练的？
- flag_vne_meta_policy：只用 meta-policy 不做 fine-tune / size-specific sub-policy 的部分具体在哪？
- flag_vne_no_curriculum：curriculum scheduling 去掉后，task list / size 采样策略如何变化？
输出要求：每一行都要落到“具体代码开关/类/函数”，不能只复述论文文字。

5. 请以 run_ablation_study.sh 或 run_overall_performance.sh 的典型配置为例，复盘训练流程：
1) 命令行参数如何注入 setting yaml（物理网/虚拟请求模拟器）与 solver；
2) 环境 state 是什么结构（图数据 / 特征张量）；是否用了 torch_geometric 的 Data/Batch；
3) policy 前向输出的 action space 定义是什么（对 bidirectional vs unidirectional 分别说明）；
4) reward / cost / success 统计指标在哪计算与记录。
输出要求：按“配置→初始化→rollout→update→log/save”的顺序说明，并给出关键函数定位点。

6. 请基于 FlagVNE 的代码结构，给出“我如果要改模型/策略”的最小改动点清单：
- 如果我想替换 encoder（比如把 GCN/GAT 换成 GraphTransformer），应优先改哪些文件/类？
- 如果我想改动作空间（仍保留 bidirectional 框架，但换一种 joint selection 方式），改哪些模块最合适？
- 如果我想改 reward shaping / 约束惩罚，改哪里不会影响 solver 的其它逻辑？
输出要求：每条建议都要指向具体文件路径与类名，并解释为什么这是“最小侵入”改法。

7. 请生成一个最小诊断脚本（或最小命令集）来验证环境与依赖是否正确：
- 打印 torch / torch.cuda / torch_geometric 是否可 import；
- 构造一个最小的 torch_geometric Data/Batch（如果项目需要）；
- 初始化一个 flag_vne solver（不训练），跑一小步前向/选动作；
并指出如果失败，最可能的原因与对应修复动作。

8. 请你阅读 GeminiLight/flag-vne 仓库代码，回答：FlagVNE 是否包含用于“提取图结构特征”的模块（例如 GNN/Graph Encoder/torch_geometric Data/Batch 等）？
要求：
1) 先给出明确结论：包含/不包含/部分包含（并说明原因）；
2) 用代码证据支撑：给出文件路径、类名/函数名、关键 import（如 torch_geometric、GCN/GAT、MessagePassing、Data/Batch）出现的位置；
3) 说明这些图特征用于哪里：是用于虚拟网络编码、物理网络编码、还是联合编码？在哪一步进入 policy 的前向计算？
4) 画出简化数据流：PN/VN → 图构建 → 节点/边特征 → encoder → policy 输出动作；
5) 如果存在多个 solver（如 flag_vne, pg_cnn 等），分别说明哪些用 GNN，哪些不用。
输出要点必须落到具体代码定位点，不要只复述 README/论文。
