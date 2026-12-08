#import "../lib.typ": thesis
#import "@preview/kouhu:0.2.0": kouhu
#import "@preview/codly:1.3.0": codly, codly-init, no-codly
#import "@preview/codly-languages:0.1.8": *

#import "@preview/lovelace:0.3.0": *

#show: codly-init.with()
#codly(languages: codly-languages)

#let (
  twoside,
  doc,
  preface,
  mainmatter,
  appendix,
  fonts-display-page,
  cover,
  committee-page,
  decl-page,
  abstract,
  abstract-en,
  bilingual-bibliography,
  outline-page,
  list-of-figures,
  list-of-tables,
  notation,
  acknowledgement,
  publication,
  decision,
) = thesis(
  doctype: "master",
  degree: "academic",
  anonymous: false,
  twoside: false,
  print: false,
  info: (
    title: "基于大语言模型的ABC音乐生成",
    title-en: "LLM-Based ABC Music Generation",
    grade: "2024",
    student-id: "2024103289",
    author: "谭盟",
    author-en: "Meng Tan",
    secret-level: "无",
    secret-level-en: "Unclassified",
    department: "信息科学与技术学院",
    department-en: "School of Information Science and Technology",
    discipline: "计算机科学与技术",
    discipline-en: "Computer Science and Technology",
    major: "计算机科学",
    major-en: "Computer Science",
    field: "深度学习",
    field-en: "Deep Learning",
    supervisor: ("杨贵福", "教授"),
    supervisor-en: "GuiFu Yang",
    submit-date: datetime.today(),
    reviewers: (
      (name: "张三", workplace: "工作单位", evaluation: "总体评价"),
      (name: "李四", workplace: "工作单位", evaluation: "总体评价"),
      (name: "王五", workplace: "工作单位", evaluation: "总体评价"),
      (name: "赵六", workplace: "工作单位", evaluation: "总体评价"),
      (name: "孙七", workplace: "工作单位", evaluation: "总体评价"),
    ),
    committee-members: (
      (name: "张三", workplace: "工作单位", title: "职称"),
      (name: "李四", workplace: "工作单位", title: "职称"),
      (name: "王五", workplace: "工作单位", title: "职称"),
      (name: "赵六", workplace: "工作单位", title: "职称"),
      (name: "孙七", workplace: "工作单位", title: "职称"),
    ),
  ),
  bibliography: bibliography.with("ref.bib"),
)

#set math.equation(numbering: (..nums) => {
  let count = nums.pos()
  "(" + count.map(str).join(".") + ")"
})

//* 文稿设置
#show: doc.with()

//* 字体展示测试页
// #fonts-display-page()

//* 封面页
#cover()

//* 委员会页
#committee-page()

//* 声明页
#decl-page()

//* 前言
#show: preface

//* 中文摘要
#abstract(
  keywords: ("符号音乐生成", "ABC记谱法", "因果Transformer", "扩展定律", "计算音乐学", "前缀条件生成"),
)[
符号音乐是一种兼具严格形式语法与长程审美结构的离散序列模态，在生成过程中同时受到调式排他性、小节时值守恒与跨乐句动机呼应的多重约束。然而，现有面向纯文本 ABC 记谱法的自回归生成研究仍面临四类突出瓶颈：语料切分缺乏跨移调同源曲目隔离，容易造成测试评估乐观偏差；通用子词切分易破坏乐理边界，且不同词表粒度之间缺乏统一的信息论比较尺度；异构序列架构、跨数量级容量扩展与十二平均律移调增强的定量边界尚不明确；单一困惑度指标难以全面刻画无修复语法保真、音乐学分布偏移与条件可控性。针对上述问题，本文围绕面向 ABC 记谱法的因果解码架构，构建了涵盖语料隔离、乐理分词、受控架构基准、跨规模扩展定律以及双轨可控评估的端到端研究体系。

在数据构建与符号表示层面，本文提出了保守旋律族零泄露划分协议与确定性可逆乐理分词器 ABCTokenizer，有效解决了移调同源泄露与词法边界破碎问题。针对公开语料 Folk-RNN data-v3，本文通过事件级规范化去重从 45,850 条原始记录中筛选出 44,304 条合规曲目，并构造移调不变的半音差分轮廓键将其聚类为 22,011 个保守旋律族，进而按族以 8:1:1 比例物理隔离为 35,442 条训练、4,425 条验证与 4,437 条测试样本，确保跨集合旋律族交集为空。在此基础上，本文设计了基于有限跨度最长前缀匹配（$K_"max" = 4$）与字符级回退的 ABCTokenizer，构建出容量为 118 的紧凑乐理词表（压缩比 1.7703），在隔离测试集上实现了 0.00% 的未登录词率与逐字无损往返还原。跨分词方案在固定解析路径下的统一每字符比特率（BPC）消融实验表明，ABCTokenizer 取得了 $0.7037 plus.minus 0.0013$ bpc 的编码效率，分别优于字符级基线（0.7360 bpc，降幅 4.4%）与 BPE-256 基线（0.7531 bpc，降幅 6.6%），并将端到端训练耗时由 17,072.5 s 缩短至 9,716.6 s（降幅 43.1%）。

在模型架构与底层实现层面，本文建立了统一协议下的四类异构序列架构受控基准，并自研了可数值交叉复核的原生 C++/CUDA 训练引擎。本文在统一词表（$|cal(V)| = 118$）、固定上下文窗口（$T = 256$）与三随机种子条件下，系统对比了 Vanilla RNN（0.78M）、双层 LSTM（4.45M）、Post-LN Transformer（9.60M）以及采用前置层归一化与权重绑定的 GPT2ABC（12 层，$d = 256$，$h = 8$，9.57M）；同时，本文基于 C++/CUDA 与 cuBLAS 从零实现了全部核心训练算子，并借助独立 PyTorch 路径加载原生权重完成了数值复核，两者的完整测试集平均负对数似然（NLL）最大差异不超过 $3.25 times 10^(-7)$。评测结果表明，GPT2ABC 在验证最优检查点上取得了 $0.8571 plus.minus 0.0015$ 的测试 NLL（困惑度 PPL $= 2.3562$，Top-1 准确率 73.97%，Top-5 准确率 95.00%），较 RNN、LSTM 与 Post-LN Transformer 分别降低了 37.54%、26.17% 与 4.29%，且在 $T = 256$ 处的前向延迟仅为 3.311 ms（LSTM 为 40.257 ms）；此外，验证最优（0.8571）与第 50 轮末轮（3.1314）双检查点的并行存档清晰揭示了小规模符号语料上的过拟合漂移机制。

在数据对称扩增与模型容量扩展层面，本文形式化证明了十二平均律整曲移调的代数不变性，并在跨三个数量级的容量梯队上完成了可证伪的神经扩展定律检验。本文论证了循环群 $bb(G)_"Pitch" = (bb(Z)_(12), +)$ 下的整曲无折叠平移算子 $cal(T)_k(p) = p + k$（$k in {-5, dots, +6}$）严格保持相邻旋律音程与小节时值守恒；该增强流水线将训练族扩增至 425,304 条呈现样本（78,028,625 个评分目标、232,278 条唯一事件序列，重叠率 45.4%），而 Mini 档预算匹配对照表明，移调增强虽将 $+5$ 半音压力测试 NLL 降低了 0.1038（由 1.3843 降至 1.2805），但也使原始域内测试 NLL 上升了 0.1120（由 1.1607 升至 1.2727），明确了域外鲁棒性与域内分布稀释之间的定量权衡。进一步地，本文构建了从 Nano（0.20M）至 XL（302.31M）的六档非嵌入容量梯队，在前五档训练轨迹上拟合出容量与累计目标联合幂律 $cal(L)(N, D) = E + A(N \/ 10^6)^(-alpha) + B(D \/ 10^6)^(-beta)$（$alpha = 0.248$，95% 置信区间 $[0.207, 0.297]$；$beta = 0.730$；$E = 0.380$），并在整档留出的未见 XL 模型（最终测试 NLL $= 0.8567$，PPL $= 2.3554$）上开展了外推检验。结果表明，与仅依赖目标数的基线相比，联合幂律模型在拟合目标范围内将 XL 留出预测 RMSE 降低了 39.4%，在全部留出点上降低了 8.0%，同时证实当非嵌入参数超过 85M 后边际似然收益迅速衰减。

在生成质量诊断与条件可控性验证层面，本文构建了统计似然与计算音乐学并重的双轨评估体系，并通过同提示配对干预量化了因果解码器的短旋律续写可控性。在拒绝后处理语法修补的严格协议下，GPT2ABC 与 XL 的 ABC 2.1 解析接受率分别达到 99.47% 与 99.8%，共同八小节窗口覆盖率随容量扩张由 Nano 的 90.4% 跃升至 Base 以上的 $gt.eq 98\%$ 与 XL 的 99.1%；九维 MusPy 特征对比表明，生成作品在音阶一致性（0.9987 对比真实 0.9926）与律动一致性（0.9758 对比 0.9727）上高度逼近真实语料，但在音域跨度（14.06–14.27 对比 15.51）与音高熵（2.73–2.76 对比 2.90）上呈现出持续的最大似然保守收缩效应。最后，本文基于来自 50 个未见测试旋律族的 100 条真实四小节提示开展了同提示配对续写实验（排除输入前缀，仅评分自主续写的第 5–8 小节，并执行 10,000 次按族聚类自助重采样）；实验表明，前缀条件使 GPT2ABC、Large 与 XL 的续写音级分布相似度分别由 0.4403、0.3678、0.4494 跃升至 0.9347、0.9223、0.9207（配对增量 $+0.473$ 至 $+0.559$，95% 置信区间严格大于零），起音密度相似度同步提升了 $+0.123$ 至 $+0.167$，且八小节续写自相似矩阵（SSM）呈现出清晰的平行对角重复带，证实了因果自注意力架构在跨小节主题延续上的显著可控性。
]

#abstract-en(
  keywords: ("Symbolic Music Generation", "ABC Notation", "Causal Transformer", "Scaling Laws", "Computational Musicology", "Prefix-Conditioned Generation"),
)[
Symbolic music is a discrete sequence modality characterized by both strict formal syntax and long-range aesthetic structure, governed simultaneously by modal exclusivity, bar-duration conservation, and cross-phrase motivic recurrence during generation. However, existing autoregressive studies on plain-text ABC notation still confront four prominent bottlenecks: corpus partitioning often lacks transposition-invariant melody-family isolation, introducing optimistic evaluation bias; general subword tokenizers tend to disrupt musical boundaries while differing vocabularies lack a unified information-theoretic comparison scale; the quantitative boundaries of heterogeneous sequence architectures, multi-order-of-magnitude capacity scaling, and twelve-tone transposition augmentation remain insufficiently characterized; and single perplexity metrics cannot comprehensively diagnose unrepaired syntactic fidelity, musicological distribution shift, or conditional controllability. To address these issues, this thesis establishes an end-to-end research framework centered on causal decoder architectures for ABC notation, spanning corpus isolation, domain-aware tokenization, controlled architecture benchmarking, cross-scale scaling laws, and dual-track controllable evaluation.

At the data construction and symbolic representation level, this thesis proposes a zero-leakage conservative melody-family partitioning protocol together with a deterministic, reversible musical tokenizer (ABCTokenizer), effectively resolving transposition-induced homology leakage and lexical boundary fragmentation. For the public Folk-RNN data-v3 corpus, this thesis applies event-level canonicalization and deduplication to filter 44,304 valid tunes from 45,850 raw records, constructs transposition-invariant semitone-difference contour keys to cluster them into 22,011 conservative melody families, and physically partitions the corpus by family at an 8:1:1 ratio into 35,442 training, 4,425 validation, and 4,437 test records with empty cross-split family intersection. On this foundation, this thesis designs ABCTokenizer based on bounded-span greedy longest-prefix matching ($K_"max" = 4$) with character-level fallback, forming a compact vocabulary of 118 musical primitives (compression ratio 1.7703) that achieves 0.00% out-of-vocabulary rate and exact character-level round-trip reversibility on the held-out test split. Cross-tokenizer ablation under a unified fixed-path bits-per-character (BPC) metric demonstrates that ABCTokenizer attains $0.7037 plus.minus 0.0013$ bpc, outperforming character-level ($0.7360$ bpc, -4.4%) and BPE-256 ($0.7531$ bpc, -6.6%) baselines while reducing end-to-end training wall-clock time from 17,072.5 s to 9,716.6 s (-43.1%).

At the model architecture and low-level implementation level, this thesis establishes a controlled benchmark across four heterogeneous sequence architectures under unified protocols and develops a numerically cross-verified native C++/CUDA training engine. Under a unified vocabulary ($|cal(V)| = 118$), fixed context window ($T = 256$), and three random seeds, this thesis systematically compares Vanilla RNN (0.78M), two-layer LSTM (4.45M), Post-LN Transformer (9.60M), and GPT2ABC featuring Pre-LN residual paths and input-output weight tying (12 layers, $d = 256$, $h = 8$, 9.57M); meanwhile, this thesis implements all core training operators from scratch in C++/CUDA with cuBLAS and cross-verifies numerical consistency by loading native weights into an independent PyTorch path, yielding a maximum full-test mean negative log-likelihood (NLL) discrepancy below $3.25 times 10^(-7)$. Evaluation results show that GPT2ABC achieves a test NLL of $0.8571 plus.minus 0.0015$ at its validation-best checkpoint (perplexity PPL $= 2.3562$, Top-1 accuracy 73.97%, Top-5 accuracy 95.00%), lowering NLL by 37.54%, 26.17%, and 4.29% compared with RNN, LSTM, and Post-LN Transformer respectively, while requiring only 3.311 ms forward latency at $T = 256$ (versus 40.257 ms for LSTM); furthermore, parallel archiving of validation-best (0.8571) and final epoch-50 (3.1314) checkpoints clearly exposes overfitting drift on small-scale symbolic corpora.

At the group-symmetric data augmentation and capacity scaling level, this thesis formally proves the algebraic invariance of whole-piece twelve-tone transposition and conducts falsifiable neural scaling-law validation across three orders of magnitude in model capacity. This thesis proves that the whole-piece non-folding shift operator $cal(T)_k(p) = p + k$ ($k in {-5, dots, +6}$) under the cyclic pitch group $bb(G)_"Pitch" = (bb(Z)_(12), +)$ strictly preserves both adjacent melodic intervals and bar durations; the augmentation pipeline expands the training split to 425,304 presentations (78,028,625 scored targets and 232,278 unique event sequences, 45.4% overlap), while a budget-matched Mini control reveals that transposition augmentation lowers $+5$-semitone stress-test NLL by 0.1038 (from 1.3843 to 1.2805) yet raises raw in-domain test NLL by 0.1120 (from 1.1607 to 1.2727), quantifying the trade-off between out-of-distribution robustness and in-domain distribution dilution. Furthermore, this thesis constructs a six-tier non-embedding parameter ladder from Nano (0.20M) to XL (302.31M), fits a joint capacity-target power law $cal(L)(N, D) = E + A(N \/ 10^6)^(-alpha) + B(D \/ 10^6)^(-beta)$ on the first five tiers ($alpha = 0.248$, 95% CI $[0.207, 0.297]$; $beta = 0.730$; $E = 0.380$), and evaluates extrapolation on the completely held-out XL tier (final test NLL $= 0.8567$, PPL $= 2.3554$). Results indicate that, relative to a target-only baseline, the joint power-law model reduces XL holdout RMSE by 39.4% within the fitted target range and by 8.0% across all holdout points, while confirming sharply diminishing likelihood returns beyond 85M non-embedding parameters.

At the generation quality diagnosis and conditional controllability verification level, this thesis constructs a dual-track evaluation framework combining statistical likelihood with computational musicology and quantifies short-motif continuation controllability via paired prefix intervention. Under strict unrepaired ABC 2.1 parsing without post-processing fixes, GPT2ABC and XL attain syntactic acceptance rates of 99.47% and 99.8%, while common eight-bar window coverage rises with scale from 90.4% (Nano) to $gt.eq 98\%$ (Base and above) and 99.1% (XL); nine-dimensional MusPy comparison shows that generated pieces closely match ground truth in scale consistency (0.9987 vs. 0.9926) and groove consistency (0.9758 vs. 0.9727), yet exhibit persistent maximum-likelihood conservative contraction in pitch range (14.06–14.27 vs. 15.51) and pitch entropy (2.73–2.76 vs. 2.90). Finally, this thesis conducts paired continuation experiments on 100 real four-bar prompts from 50 unseen test melody families (excluding the input prefix, scoring only newly generated bars 5–8, and applying 10,000 family-clustered bootstrap resamples); experimental results demonstrate that prefix conditioning elevates pitch-class similarity for GPT2ABC, Large, and XL from 0.4403, 0.3678, and 0.4494 to 0.9347, 0.9223, and 0.9207 respectively (paired gains $+0.473$ to $+0.559$, 95% CIs strictly above zero) and increases onset-density similarity by $+0.123$ to $+0.167$, while eight-bar post-prompt self-similarity matrices (SSM) exhibit clear parallel diagonal repetition bands, verifying the substantial controllability of causal self-attention architectures in cross-measure thematic continuation.
]


//* 目录
#outline-page()

//* 插图目录
#list-of-figures()

//* 表格目录
#list-of-tables()

//* 符号表
#notation[
  // ── 模型、架构与系统缩写 ─────────────────────────────────────────────────
  / RNN: 循环神经网络（Recurrent Neural Network）
  / LSTM: 长短期记忆网络（Long Short-Term Memory）
  / GPT-2: 生成式预训练 Transformer 第二版（Generative Pre-trained Transformer 2）
  / GPT2ABC: 本文提出的面向 ABC 记谱法的 Pre-LN 权重绑定因果解码音乐生成模型（12 层，9.57M）
  / ABCTokenizer: 本文提出的面向 ABC 记谱法的确定性可逆最长匹配分词引擎（$|cal(V)| = 118$）
  / BPTT: 沿时间反向传播算法（Backpropagation Through Time）
  / MHA: 多头因果自注意力机制（Multi-Head Causal Self-Attention）
  / MLP / FFN: 多层感知机 / 逐位置前馈网络（Multi-Layer Perceptron / Feed-Forward Network）
  / Pre-LN / Post-LN: 前置层归一化 / 后置层归一化残差拓扑结构
  / SSM: 自身相似度矩阵（Self-Similarity Matrix）
  / GEMM: 通用稠密矩阵乘法（General Matrix Multiply）
  / CEC: 恒定误差传输通道（Constant Error Carousel）
  / OOV: 未登录词（Out-of-Vocabulary）

  // ── 序列表示与词表空间 ───────────────────────────────────────────────────
  / $bold(x)$: ABC 记谱离散词元序列，$bold(x) = (x_1, x_2, dots, x_T)$
  / $x_t$: 序列第 $t$ 个离散时间步的 Token
  / $T$: 模型上下文窗口长度（本文统一取 $T = 256$）
  / $cal(V)$: 离散音乐词表集合
  / $|cal(V)|$: 词表规模，本文 `ABCTokenizer` 词表 $|cal(V)| = 118$（对照 Char 为 43，BPE-256 为 256）
  / $K_"max"$: 贪婪最长匹配分词的最大窗口长度，本文取 $K_"max" = 4$
  / $⟨"bos"⟩, ⟨"eos"⟩$: 序列起始与终止特殊标记（Beginning / End of Sequence）
  / $⟨"pad"⟩, ⟨"unk"⟩$: 序列填充标记与未登录符号标记（Padding / Unknown Token）
  / $C$: 规范乐谱文本的总字符数（用于跨分词器 BPC 熵率归一化）

  // ── 网络维度与张量表示 ───────────────────────────────────────────────────
  / $L$: Transformer 解码器堆叠层数
  / $d$: 模型隐层特征维度（$d_"model"$）
  / $h$: 多头注意力头数
  / $d_k$: 单注意力头的键/查询子空间维度，$d_k = d \/ h$
  / $bold(E), bold(P)$: 词嵌入张量与可学习绝对位置编码张量，$bold(E), bold(P) in bb(R)^(T times d)$
  / $bold(H)^((l))$: 第 $l$ 层 Transformer 解码块输出隐状态张量
  / $bold(W)_E$: 词嵌入权重矩阵（输入与输出投影头共享权重），$bold(W)_E in bb(R)^(|cal(V)| times d)$
  / $bold(z)_t$: 输出层第 $t$ 步未经归一化的词表对数几率向量（Logits）

  // ── 注意力投影与因果掩码 ─────────────────────────────────────────────────
  / $bold(Q)_m, bold(K)_m, bold(V)_m$: 第 $m$ 个注意力头的查询、键、值张量
  / $bold(W)_(Q,m), bold(W)_(K,m), bold(W)_(V,m)$: 第 $m$ 个注意力头的线性投影权重矩阵
  / $bold(W)_O$: 多头注意力拼接输出投影矩阵，$bold(W)_O in bb(R)^(d times d)$
  / $bold(M)$: 因果下三角掩码矩阵，$bold(M)_(i j) = 0$（$i >= j$）或 $-infinity$（$i < j$）

  // ── 代数对称性与移调增强 ─────────────────────────────────────────────────
  / $bb(G)_"Pitch"$: 十二平均律半音阶循环群，$bb(G)_"Pitch" = (bb(Z)_(12), +)$
  / $p$: 绝对半音阶整数音高值（MIDI Pitch，$p in [0, 127]$）
  / $cal(T)_k$: 整曲无折叠移调平移算子，$cal(T)_k (p) = p + k$（$k in {-5, dots, +6}$，严禁逐音八度折叠）
  / $Delta p_i$: 相邻旋律音符的相对半音音程，$Delta p_i = p_(i+1) - p_i$
  / $cal(M)_k$: 复合音乐事件整曲移调变换算子，$cal(M)_k (n_i) = (cal(T)_k (p_i), d_i, t_i)$

  // ── 神经扩展定律（Scaling Laws）参数 ─────────────────────────────────────
  / $N$: 模型非嵌入参数量，$N = L(12 d^2 + 13 d) + 2 d$（六档梯队跨越 $0.20 "M"$ 至 $302.31 "M"$）
  / $D$: 训练阶段累计处理的有效评分目标数（Scored Targets）
  / $cal(C)_"FLOPs"$: 自回归语言模型训练浮点运算总开销，$cal(C)_"FLOPs" approx 6 N D$
  / $cal(L)(N, D)$: 非嵌入参数量 $N$ 与累计目标数 $D$ 联合幂律预测的测试交叉熵损失
  / $alpha, beta$: 容量与累计目标标度指数，本文前五档联合拟合值 $alpha = 0.248$（95% CI $[0.207, 0.297]$）、$beta = 0.730$（95% CI $[0.610, 0.874]$）
  / $E, A, B$: 联合幂律不可约损失截距与尺度系数，本文拟合值 $E = 0.380$、$A = 0.700$、$B = 3.087$
  / $delta cal(L)$: 泛化差距 / 过拟合损失漂移，比较验证最优（Best）与末轮（Final）检查点

  // ── 单卡 FP32 训练静态显存预算对账（NVIDIA A40 48 GB） ────────────────────
  / $M_"param"$: 单精度权重参数常驻显存，$M_"param" = 4N " 字节"$
  / $M_"grad"$: 反向梯度张量显存，$M_"grad" = 4N " 字节"$
  / $M_"opt"$: AdamW 一阶与二阶矩状态显存，$M_"opt" = 8N " 字节"$
  / $M_"static"$: FP32 训练总静态显存，$M_"static" = 16N " 字节"$
  / $M_"total"$: 单步训练峰值显存占用（静态显存 + 动态前向激活缓冲区）

  // ── 采样控制与双轨计算音乐学评估指标 ─────────────────────────────────────
  / $tau$: 采样温度系数（本文固定评测协议取 $tau = 0.85$）
  / $p_"nuc"$: Top-$p$ 动态核采样概率质量阈值（本文固定评测协议取 $p_"nuc" = 0.95$）
  / $"NLL"$: 全集有效目标加权平均负对数似然（自然对数，单位 nats/token）
  / $"PPL"$: 困惑度（Perplexity），$"PPL" = exp("NLL")$
  / $"BPC"$: 固定解析路径下的等效每字符比特率（Bits per Character），$"BPC" = S \/ (C ln 2)$
  / $bold(S)$: 自身相似度矩阵（Self-Similarity Matrix），$S_(i j) = cos(bold(c)_i, bold(c)_j)$
  / $bold(c)_i$: 第 $i$ 小节的 12 维音级色度特征向量（Bar-Level Chroma Vector）
]


//* 正文
#show: mainmatter

#include "chapter1.typ"

#include "chapter2.typ"

#include "chapter3.typ"

#include "chapter4.typ"

#include "chapter5.typ"

#bilingual-bibliography(full: false)

//* 致谢
#acknowledgement(title: "致　　谢")[
时光荏苒，转眼间在东北师范大学信息科学与技术学院攻读硕士学位的求学生涯即将画上句号。回首这段潜心钻研与砥砺前行的岁月，本论文的顺利完成凝聚了众多师长、同门、挚友与家人的关心、指导与支持，在此谨致以最诚挚的谢意。

首先，衷心感谢我的导师杨贵福教授。从课题的选题立意、实验方案的严谨推敲、底层系统实现中的技术攻坚，到论文结构与文字表述的反复打磨，杨老师始终给予我悉心指导与充分信任。杨老师严谨求实的治学态度、敏锐深邃的学术洞察力以及宽厚温和的育人风范，不仅帮助我完成了本项研究工作，更让我受益终身。

其次，感谢信息科学与技术学院各位授课老师与论文开题、预答辩及评审专家。老师们在课程学习与各阶段汇报中提出的宝贵意见和尖锐质询，促使我不断审视实验假设的逻辑边界、完善统计复核与评测细节，使论文的科学性与规范性得以显著提升。

同时，感谢实验室的各位同门与并肩前行的同学们。在日常的学术研讨、算力资源协调与代码调试过程中，大家彼此鼓励、坦诚交流，营造了专注而温暖的科研氛围。感谢开源社区中 ABC 记谱法、Folk-RNN、MusPy 以及 Typst 论文模板的维护者与贡献者，正是这些开放透明的基础设施为本研究的可复现实验提供了坚实依托。

最后，深深感谢我的父母与家人。多年来他们始终给予我无条件的理解、包容与支持，是我面对科研瓶颈时最坚实的后盾。谨以此文献给所有关心、帮助和陪伴我成长的人，未来我将带着这份期许脚踏实地、继续前行。
]

//* 成果
// #publication()


//* 评价与决议书（博士限定）
// #decision(
//   comments: (
//     supervisor: kouhu(length: 500),
//   ),
// )
