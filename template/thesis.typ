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
符号音乐作为兼具形式化语法刚性与长程审美结构的离散序列模态，同时受调式音阶排他性、小节有理数时值守恒以及跨乐句动机呼应的多重约束。现有面向纯文本 ABC 记谱法的自回归生成研究普遍面临四方面共性瓶颈：语料划分缺乏跨移调同源曲目隔离导致评估乐观偏差；通用分词器与乐理边界错位且缺少跨词表统一信息论比较尺度；在可控变量下对异构神经架构、跨数量级参数扩展规律与移调增强边界的系统实证仍不充分；单一交叉熵评价难以同时揭示语法保真、音乐学分布偏移与条件可控性。

针对上述问题，本文围绕面向 ABC 记谱法的因果解码架构，构建了覆盖“数据隔离—乐理分词—受控架构基准—跨规模扩展与可控生成—双轨评测”的端到端研究体系，主要工作与贡献如下：

（1）构建保守旋律族零泄露语料协议与可逆乐理分词引擎 `ABCTokenizer`（第 3 章）。针对 `folk-rnn data-v3` 的 45,850 条原始记录，经事件级规范化去重得到 44,304 条合规曲目，并提出移调不变的半音差分轮廓键将其聚类为 22,011 个保守旋律族，按族 8:1:1 物理隔离为 35,442 条训练、4,425 条验证与 4,437 条测试样本（跨集合族交集为空）。在此基础上设计基于最长前缀匹配（$K_"max" = 4$）与字符级回退的确定性可逆分词器 `ABCTokenizer`（$|cal(V)| = 118$，压缩比 1.7703，测试集未登录词率 0.00%）。跨分词方案在固定解析路径下的统一比特率（BPC）消融表明，`ABCTokenizer` 取得 $0.7037 plus.minus 0.0013$ bpc，优于字符级基线（$0.7360$ bpc，降幅 4.4%）与 BPE-256 基线（$0.7531$ bpc，降幅 6.6%），并将端到端训练耗时由 17,072.5 s 缩短至 9,716.6 s（降幅 43.1%）。

（2）完成四类异构序列架构受控基准与原生 C++/CUDA 数值复核体系（第 3 章）。在统一词表（$|cal(V)| = 118$）、上下文窗口（$T = 256$）与三随机种子协议下，同步对比 Vanilla RNN（0.78M）、LSTM（4.45M）、Post-LN Transformer（9.60M）与采用前置层归一化及权重绑定的 GPT2ABC（12 层，$d = 256$，$h = 8$，9.57M），并从零实现原生 C++/CUDA + cuBLAS 训练引擎，经独立 PyTorch 路径加载权重复核，最大平均 NLL 差异不超过 $3.25 times 10^(-7)$。测试结果表明，GPT2ABC 在验证最优检查点上取得 $0.8571 plus.minus 0.0015$ 的平均 NLL（PPL $= 2.3562$，Top-1 $= 73.97\%$，Top-5 $= 95.00\%$），较 RNN、LSTM 与 Post-LN Transformer 分别降低 37.54%、26.17% 与 4.29%，且在 $T = 256$ 处前向时延仅为 3.311 ms（LSTM 为 40.257 ms）；验证最优（Best，0.8571）与末轮（Final，3.1314）双检查点并行存档清晰量化了小规模符号语料上的过拟合漂移机制。

（3）建立十二平均律群对称移调边界分析与跨三个数量级的能力扩展定律（第 4 章）。形式化证明基于循环群 $bb(G)_"Pitch" = (bb(Z)_(12), +)$ 的整曲无折叠移调算子 $cal(T)_k(p) = p + k$（$k in {-5, dots, +6}$）严格保持相邻音程不变性与小节时值守恒；将训练族扩增至 425,304 条呈现样本（78,028,625 个评分目标，232,278 条唯一事件序列，重叠率 45.4%）。在 Mini 档匹配预算对照下，移调增强使 $+5$ 半音移调压力测试 NLL 降低 0.1038（1.3843 降至 1.2805），但原始域内测试 NLL 上升 0.1120（1.1607 升至 1.2727），揭示了域外鲁棒性与域内分布稀释间的定量权衡。进一步构建从 Nano（0.20M）至 XL（302.31M）的六档非嵌入容量梯队，在前五档轨迹上拟合容量与累计目标联合幂律 $cal(L)(N, D) = E + A(N \/ 10^6)^(-alpha) + B(D \/ 10^6)^(-beta)$（$alpha = 0.248$，95% 置信区间 $[0.207, 0.297]$；$beta = 0.730$；$E = 0.380$），并在整档留出的未见 XL 模型（最终测试 NLL $= 0.8567$，PPL $= 2.3554$）上开展可证伪外推检验：相比仅依赖目标数的基线，联合模型在拟合目标范围内将留出 RMSE 降低 39.4%，全留出点降低 8.0%，同时证实参数超过 85M 后边际似然收益迅速衰减。

（4）建立统计似然与计算音乐学双轨评估及前缀条件可控性验证框架（第 3–4 章）。在拒绝后处理语法修补的严格协议下，GPT2ABC 与 XL 的 ABC 2.1 解析接受率分别达 99.47% 与 99.8%，共同八小节覆盖率由 Nano 的 90.4% 跃升至 Base 以上的 $gt.eq 98\%$ 与 XL 的 99.1%；九维 MusPy 指标表明生成样本在音阶一致性（0.9987 vs 真实 0.9926）与律动一致性（0.9758 vs 0.9727）上高度逼近真实语料，同时客观揭示了最大似然模型在音域跨度（14.06–14.27 vs 15.51）与音高熵（2.73–2.76 vs 2.90）上的保守收缩效应。最后，在来自 50 个未见测试旋律族的 100 条四小节提示上开展同提示配对干预实验（仅评分模型自主续写的第 5–8 小节，10,000 次按族聚类自助重采样），前缀条件使 GPT2ABC、Large 与 XL 的续写音级分布相似度分别由 0.4403、0.3678、0.4494 跃升至 0.9347、0.9223、0.9207（配对增量 $+0.473$ 至 $+0.559$，95% 置信区间严格远离零），起音密度相似度同步提升 $+0.123$ 至 $+0.167$，且八小节续写自相似矩阵（SSM）呈现出清晰的平行对角重复带，验证了因果解码器在跨小节主题延续上的结构可控性。
]

#abstract-en(
  keywords: ("Symbolic Music Generation", "ABC Notation", "Causal Transformer", "Scaling Laws", "Computational Musicology", "Prefix-Conditioned Generation"),
)[
Symbolic music is a highly structured discrete sequence modality governed simultaneously by strict formal syntax, rational bar-duration conservation, modal exclusivity, and long-range motivic recurrence across measures. Existing autoregressive studies on text-based ABC notation face four persistent challenges: data-splitting pipelines often lack transposition-invariant melody-family isolation, introducing optimistic evaluation leakage; general-purpose tokenizers misalign with musical boundaries and lack unified information-theoretic metrics across vocabularies; controlled empirical evidence covering heterogeneous sequence architectures, multi-order-of-magnitude capacity scaling, and transposition augmentation trade-offs remains fragmented; and single-track perplexity evaluation fails to jointly diagnose syntactic fidelity, musicological distribution shift, and conditional controllability.

To address these gaps, this thesis establishes an end-to-end, auditable framework for autoregressive ABC symbolic music generation spanning zero-leakage corpus isolation, domain-aware reversible tokenization, controlled architecture benchmarking, multi-scale capacity scaling, and dual-track controllable evaluation. The main contributions are fourfold:

(1) Conservative melody-family isolation and reversible music tokenization (`ABCTokenizer`, Chapter 3). Starting from 45,850 raw records in `folk-rnn data-v3`, event-level canonicalization and deduplication yield 44,304 valid tunes, which are clustered via transposition-invariant semitone-difference contour keys into 22,011 conservative melody families and partitioned strictly by family (8:1:1) into 35,442 training, 4,425 validation, and 4,437 test records with empty cross-split family intersection. We then design `ABCTokenizer` ($|cal(V)| = 118$, $K_"max" = 4$ greedy longest matching with character fallback, 1.7703 compression ratio, 0.00% test OOV). Evaluated under a unified fixed-path bits-per-character (BPC) metric, `ABCTokenizer` achieves $0.7037 plus.minus 0.0013$ bpc, outperforming character-level ($0.7360$ bpc, -4.4%) and BPE-256 ($0.7531$ bpc, -6.6%) baselines while reducing end-to-end training wall-clock time by 43.1% (from 17,072.5 s to 9,716.6 s).

(2) Controlled four-architecture benchmark and cross-verified native C++/CUDA engine (Chapter 3). Under a unified vocabulary ($|cal(V)| = 118$), context window ($T = 256$), and three-seed protocol, we benchmark Vanilla RNN (0.78M), LSTM (4.45M), Post-LN Transformer (9.60M), and GPT2ABC (12 layers, $d = 256$, $h = 8$, Pre-LN with input-output weight tying, 9.57M). All core models are trained via a custom C++/CUDA + cuBLAS engine cross-verified against an independent PyTorch evaluator (maximum mean NLL discrepancy $lt.eq 3.25 times 10^(-7)$). GPT2ABC achieves the best test NLL of $0.8571 plus.minus 0.0015$ (PPL $= 2.3562$, Top-1 $= 73.97\%$, Top-5 $= 95.00\%$), reducing test NLL by 37.54%, 26.17%, and 4.29% over RNN, LSTM, and Post-LN Transformer respectively, with a forward latency of 3.311 ms at $T = 256$ (vs. 40.257 ms for LSTM). Parallel archiving of Best (0.8571) and Final (3.1314) checkpoints explicitly quantifies overfitting drift on small-scale symbolic corpora.

(3) Group-symmetric transposition boundary analysis and three-order-of-magnitude scaling laws (Chapter 4). We formally prove that whole-piece transposition $cal(T)_k(p) = p + k$ ($k in {-5, dots, +6}$) under the cyclic pitch group $bb(G)_"Pitch" = (bb(Z)_(12), +)$ without per-note octave folding preserves both relative melodic intervals and bar durations. Expanding the training split to 425,304 presentations (78,028,625 scored targets; 232,278 unique event sequences, 45.4% overlap), a budget-matched Mini control reveals a clear trade-off: $+5$-semitone transposed stress NLL improves by -0.1038 (1.3843 to 1.2805) while raw in-domain test NLL rises by +0.1120 (1.1607 to 1.2727). Across a six-tier non-embedding parameter ladder from Nano (0.20M) to XL (302.31M), we fit a joint capacity-target power law $cal(L)(N, D) = E + A(N \/ 10^6)^(-alpha) + B(D \/ 10^6)^(-beta)$ on the first five tiers ($alpha = 0.248$, 95% CI $[0.207, 0.297]$; $beta = 0.730$; $E = 0.380$) and perform falsifiable holdout extrapolation on the unseen XL tier (final NLL $= 0.8567$, PPL $= 2.3554$). Compared with a target-only baseline, the joint model lowers XL holdout RMSE by 39.4% within the fitted target range and 8.0% across all holdout points, while showing sharply diminishing returns beyond 85M parameters.

(4) Dual-track musicological evaluation and paired prefix-conditioned controllability (Chapters 3–4). Under strict unrepaired ABC 2.1 parsing, GPT2ABC and XL attain 99.47% and 99.8% syntactic acceptance, with common 8-bar window coverage climbing from 90.4% (Nano) to $gt.eq 98\%$ (Base+) and 99.1% (XL). Nine-dimensional MusPy evaluation confirms close alignment with ground truth in scale consistency (0.9987 vs. 0.9926) and groove consistency (0.9758 vs. 0.9727), while documenting conservative maximum-likelihood contraction in pitch range (14.06–14.27 vs. 15.51) and pitch entropy (2.73–2.76 vs. 2.90). Finally, paired intervention on 100 four-bar prompts from 50 unseen test families (scoring only newly generated bars 5–8 with 10,000 family-clustered bootstrap resamples across GPT2ABC, Large, and XL) lifts pitch-class similarity from 0.4403/0.3678/0.4494 to 0.9347/0.9223/0.9207 ($Delta = +0.473$ to $+0.559$, 95% CIs strictly above zero) and onset similarity by $+0.123$ to $+0.167$, corroborated by clear parallel diagonal repetition bands in 8-bar post-prompt self-similarity matrices (SSM).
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

#bilingual-bibliography(full: true)

// 附录
// #show: appendix

// = 附录标题

// 第一个附录，引用@app:appendixB

// = 第二个附录<app:appendixB>

// 附录不允许有子标题

// 附录内容，这里也可以加入图片，例如@fig:appendix-img。

// #figure(
//   image("fig/ida-star-2.png", width: 20%),
//   caption: [图片测试],
// ) <appendix-img>

//* 后记
// #acknowledgement[
//   #kouhu(builtin-text: "zhufu", length: 200)

//   #kouhu(builtin-text: "zhufu", length: 100)
// ]

//* 成果
// #publication()


//* 评价与决议书（博士限定）
// #decision(
//   comments: (
//     supervisor: kouhu(length: 500),
//   ),
// )
