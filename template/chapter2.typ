= 相关理论与关键技术

== 符号音乐表示与分词理论

=== 符号音乐表征与 ABC 记谱法

在计算机音乐生成与音乐信息检索（Music Information Retrieval, MIR）领域，音乐信息的数字化表征主要划分为三个层次：连续声学音频波形（Acoustic Waveforms）、时间—事件离散序列（如标准 MIDI 及其衍生事件格式）以及基于人类乐理语法的纯文本符号记谱（Symbolic Music Score Notation）#cite(<briot2020deep>)#cite(<carnovalini2020computational>)。连续声学波形完整保留了演奏微观表情、物理音色与空间混响，但高采样率（常见 44.1 kHz）导致序列极其冗长，使自回归模型难以在可控算力下捕捉长程曲式结构#cite(<dieleman2018challenge>)；MIDI 协议通过记录音符开启（Note-On）、关闭（Note-Off）、时间偏移与力度等物理事件实现抽象，但其本质仍是面向硬件合成器的演奏指令流，缺乏显式的调号、拍号、小节线与反复结构等乐理骨架#cite(<hawthorne2018maestro>)#cite(<zeng2021musicbert>)。

与上述格式相比，以 ABC 记谱法（ABC Notation）为代表的文本符号系统在自回归音乐建模中具有紧凑性与形式化可解析的双重优势#cite(<abcnotation2023>)。ABC 记谱法采用纯 ASCII 字符描述完整乐谱，兼具人类可读性与机器可解析性，被广泛用于爱尔兰、苏格兰及欧洲传统民间音乐的数字档案建设#cite(<sturm2016music>)。从语法结构上看，一份规范的 ABC 乐谱由头部元数据声明（Metadata Headers）与正文乐谱事件流（Score Body）紧密耦合而成：谱头通过 `X:`（曲目编号）、`T:`（标题）、`M:`（拍号，如 `M:4/4`、`M:6/8`）、`L:`（基准单位时值，如 `L:1/8`）、`Q:`（速度）与 `K:`（全局调号，如 `K:G`、`K:C`）声明整首乐曲的时间与调性基底；正文则以拉丁字母 `A–G` 与 `a–g` 配合后缀 `'`、`,` 表达跨八度音高，以前缀 `^`、`_`、`=` 表达升降与还原变音记号，以基于基准时值 $L$ 的整数或分数后缀（如 `2`、`/2`、`3/2`）表征有理数时值，并以 `|`、`||`、`|]`、`|:`、`:|` 及 `[1`、`[2` 界定小节与反复结构。

=== 序列分词的“有效性—无损性”双边界理论

将原始 ABC 字符流转化为神经网络可处理的离散词元序列，是整个自回归系统的核心接口。自然语言处理中常用的字节对编码（Byte Pair Encoding, BPE）#cite(<sennrich2016neural>)仅依据语料中的子串共现频率执行贪婪合并；将其直接迁移至符号音乐往往造成乐理边界破碎#cite(<fradet2023bpe>)#cite(<fradet2023impact>)——例如高频字符组合可能跨过小节线将 `|` 与下一小节的升降号 `^` 错误拼合，而反过来若退回到纯字符级切分，则会将单个复合音符 `^g2` 拆成三个孤立时间步，显著拉长序列长度并压缩注意力窗口的有效乐句视野。

针对“分词粒度应止步于何处”这一基础问题，王奕提出的“有效性—无损性框架（Effectiveness-Losslessness Framework）”以预测码长（Predictive Codelength）为统一度量，形式化界定了静态词表与动态隐状态计算之间的两条边界#cite(<wang2026howfar>)。为直观展示 ABC 记谱法的四层乐理结构如何映射到这两条信息论边界，@fig-abc-structure 将左侧的 ABC 2.1 纯文本谱面解耦结构与右侧的“事实—Token”及“Token—状态”双边界决策机制并置对照。

#figure(
  image("fig/fig-abc-structure.svg", width: 100%),
  caption: [ABC 记谱法四层语义结构与“有效性—无损性”分词双边界原理图。左侧展示谱头元数据与正文事件流的四维乐理要素，右侧刻画事实—Token 边界、Token—状态边界以及纯字符切分与通用 BPE 的典型失效反例],
) <fig-abc-structure>

结合@fig-abc-structure 可以清晰把握本文分词设计的两条核心准绳：
+ *边界一：事实—Token 边界（预测有效性原则）*。凡是可由局部文本完全静态观测决定的记谱事实（如谱头字段 `M:4/4`、带升降号与时值的复合音符 `^g2`、小节与反复记号 `|:`），将其固化为不可分割的原子词元能够为有限容量模型带来严格为正的编码增益 $G_"coord" > 0$，避免模型耗费宝贵参数去重复拼装底层字法碎片。
+ *边界二：Token—状态边界（关系无损性原则）*。凡是依赖全局上下文动态演化的和声功能、调性回归与跨小节动机呼应，严禁在静态词表阶段以人工几何拓扑（例如静态五度圈相位硬绑定）强行固化，否则会引入严格为正的关系冗余损失 $E_"rel" > 0$。因此，合理的分词器（如本文第三章构建的 `ABCTokenizer`，$|cal(V)| = 118$）既通过固化局部原子事实避免纯字符切分的低效拉长，又通过保持高层语义关系开放避免通用 BPE 破坏乐理边界，将跨小节结构推理完整交由深层因果自注意力动态完成。


== 循环序列模型与梯度动力学

=== 循环神经网络的时序展开与 BPTT

深度序列建模的核心任务是对离散符号序列 $bold(x) = (x_1, x_2, dots, x_T)$ 建立因果条件概率分布#cite(<bengio1994learning>)。循环神经网络（Recurrent Neural Network, RNN）通过在隐藏层引入跨时间步的递归反馈连接，使历史序列信息得以沿时间轴持续累积与传递。在任意离散时间步 $t$，标准 Elman 循环单元接收当前词嵌入输入向量 $bold(x)_t in bb(R)^d$ 与上一时刻隐状态 $bold(h)_(t-1) in bb(R)^h$，经仿射变换与非线性激活生成当前隐状态 $bold(h)_t in bb(R)^h$ 及输出概率分布 $bold(y)_t in bb(R)^(|cal(V)|)$：

$ bold(h)_t = tanh(bold(W)_(h h) bold(h)_(t-1) + bold(W)_(x h) bold(x)_t + bold(b)_h) $ <eq-rnn-forward-h>

$ bold(y)_t = "softmax"(bold(W)_(h y) bold(h)_t + bold(b)_y) $ <eq-rnn-forward-y>

式中 $bold(W)_(h h) in bb(R)^(h times h)$ 为隐藏状态自循环转移矩阵，$bold(W)_(x h) in bb(R)^(h times d)$ 为输入投影矩阵，$bold(W)_(h y) in bb(R)^(|cal(V)| times h)$ 为输出分类权重矩阵，$bold(b)_h$ 与 $bold(b)_y$ 为偏置向量。从状态机与信息瓶颈视角看，固定维度的隐状态 $bold(h)_t$ 必须充当全部历史上下文 $x_(<=t)$ 的有损压缩摘要，且各时间步计算呈严格串行依赖 $cal(O)(T)$。

为了直观揭示前向状态串行压缩与反向误差链式衰减之间的动力学耦合，@fig-rnn-unrolled 给出了 RNN 沿时间轴展开的计算图及其沿时间反向传播（Backpropagation Through Time, BPTT）梯度通路。

#figure(
  image("fig/fig-rnn-unrolled.svg", width: 100%),
  caption: [循环神经网络（RNN）时序展开与 BPTT 梯度弥散动力学原理图。上方为各时间步输出损失，中部通道展示隐状态沿 $bold(W)_(h h)$ 的串行递推，下方虚线回传路径刻画终端损失 $cal(L)_T$ 向远距历史步 $k$ 反向传播时的雅可比矩阵连乘衰减],
) <fig-rnn-unrolled>

如@fig-rnn-unrolled 所示，设全序列总交叉熵损失为 $cal(L) = sum_(t=1)^T cal(L)_t$。考察末端终止式时刻 $T$ 的预测损失 $cal(L)_T$ 对遥远起始动机时刻 $k$（$k << T$）循环权重矩阵 $bold(W)_(h h)$ 的梯度贡献，由链式法则可展开为跨时间步雅可比矩阵的连乘积：

$ frac(partial cal(L)_T, partial bold(W)_(h h)) = sum_(k=1)^T frac(partial cal(L)_T, partial bold(h)_T) paren(product_(j=k+1)^T frac(partial bold(h)_j, partial bold(h)_(j-1))) frac(partial bold(h)_k, partial bold(W)_(h h)) $ <eq-bptt-chain-rule>

=== 梯度弥散与爆炸的数理机制

@eq-bptt-chain-rule 的动力学性质完全取决于跨步雅可比连乘项 $product_(j=k+1)^T frac(partial bold(h)_j, partial bold(h)_(j-1))$。对@eq-rnn-forward-h 求偏导可得单步状态传递雅可比矩阵：

$ frac(partial bold(h)_j, partial bold(h)_(j-1)) = bold("diag")(1 - bold(h)_j^2) dot bold(W)_(h h)^T $ <eq-jacobian-single-step>

由于双曲正切导数 $1 - h_(j,i)^2 in (0, 1]$，设 $gamma = max_j norm(bold("diag")(1 - bold(h)_j^2))_2 in (0, 1)$，并记 $bold(W)_(h h)$ 的谱范数（最大奇异值）为 $rho = norm(bold(W)_(h h))_2$。对于时间跨度 $Delta t = T - k$，连乘雅可比矩阵的二范数满足指数上界：

$ norm(product_(j=k+1)^T frac(partial bold(h)_j, partial bold(h)_(j-1)))_2 <= product_(j=k+1)^T norm(bold("diag")(1 - bold(h)_j^2))_2 norm(bold(W)_(h h)^T)_2 <= (gamma dot rho)^(Delta t) $ <eq-gradient-bound>

由@eq-gradient-bound 可见#cite(<bengio1994learning>)#cite(<pascanu2013difficulty>)，当满足 $rho < 1 \/ gamma$ 时，随着跨度 $Delta t$ 增大，远程梯度项呈几何级数坍塌至零：

$ lim_(Delta t -> oo) (gamma dot rho)^(Delta t) = bold(0) $ <eq-gradient-vanishing-limit>

这一梯度弥散极限直接解释了朴素 RNN 在符号音乐生成中的结构性短板：传统舞曲与旋律段落的平行乐句呼应、调式回归与反复跳跃通常跨越数十至上百个词元（$Delta t > 100$），反向回传的远距调性与曲式误差信号在到达谱头前即被局部短程梯度淹没；反之，若训练扰动导致 $rho > 1 \/ gamma$，连乘项则会触发梯度爆炸，迫使优化器依赖激进梯度裁剪而损失长程建模精度。这一理论机理将在第三章四类架构受控对比中获得直接印证。

=== 长短期记忆网络的门控与加性通道

为缓解乘性雅可比连乘引发的指数级梯度衰减，Hochreiter 与 Schmidhuber 提出了长短期记忆网络（Long Short-Term Memory, LSTM）#cite(<hochreiter1997long>)。LSTM 在常规非线性隐状态 $bold(h)_t$ 之外引入一条准线性、加性更新的内部记忆通道——细胞状态（Cell State，$bold(C)_t in bb(R)^h$），即恒定误差传输通道（Constant Error Carousel, CEC），并通过遗忘门、输入门与输出门三组可微阀门动态调控信息的保留、写入与读取。LSTM 单时间步内部的完整门控拓扑与数据流如@fig-lstm-gate 所示。

#figure(
  image("fig/fig-lstm-gate.svg", width: 100%),
  caption: [长短期记忆网络（LSTM）三门控与加性细胞状态通道（CEC）原理图。顶部加粗主干构成近乎无损的加性状态恒等通道，下方遗忘门 $bold(f)_t$、输入门 $bold(i)_t$、候选态 $tilde(bold(C))_t$ 与输出门 $bold(o)_t$ 共享拼接输入 $[bold(h)_(t-1), bold(x)_t]$ 协同调控记忆写入与读出],
) <fig-lstm-gate>

对应@fig-lstm-gate 的数据流路径，LSTM 在时间步 $t$ 的前向状态方程组形式化表示为：

$ bold(f)_t = sigma(bold(W)_f [bold(h)_(t-1), bold(x)_t] + bold(b)_f) $ <eq-lstm-forget-gate>

$ bold(i)_t = sigma(bold(W)_i [bold(h)_(t-1), bold(x)_t] + bold(b)_i) $ <eq-lstm-input-gate>

$ tilde(bold(C))_t = tanh(bold(W)_c [bold(h)_(t-1), bold(x)_t] + bold(b)_c) $ <eq-lstm-candidate>

$ bold(C)_t = bold(f)_t dot.o bold(C)_(t-1) + bold(i)_t dot.o tilde(bold(C))_t $ <eq-lstm-cell-update>

$ bold(o)_t = sigma(bold(W)_o [bold(h)_(t-1), bold(x)_t] + bold(b)_o) $ <eq-lstm-output-gate>

$ bold(h)_t = bold(o)_t dot.o tanh(bold(C)_t) $ <eq-lstm-hidden-output>

式中 $sigma(z) = 1 \/ (1 + exp(-z))$ 为 Sigmoid 门控激活函数，$dot.o$ 为逐元素哈达玛积（Hadamard Product）。观察@fig-lstm-gate 顶部的加粗加性主干以及@eq-lstm-cell-update，细胞状态更新不再强迫历史记忆每步穿越稠密非线性权重矩阵，其相邻时间步的直接偏导雅可比简化为对角形式：

$ frac(partial bold(C)_t, partial bold(C)_(t-1)) = bold("diag")(bold(f)_t) $ <eq-lstm-additive-grad>

由@eq-lstm-additive-grad 可知，当遗忘门偏置正向初始化且 $bold(f)_t -> bold(1)$ 时，细胞通道近似退化为恒等映射，使误差信号能够稳定跨越数十至上百步回传，从而奠定了早期蓝调与民谣生成系统（如 folk-rnn）的基础#cite(<eck2002finding>)#cite(<liang2017automatic>)#cite(<sturm2016music>)。然而，正如@fig-lstm-gate 底部所指出的，LSTM 仍无法摆脱两项本质制约：其一，时间步 $t$ 必须等待 $t-1$ 完成后方可执行，串行递归无法充分发挥 GPU 的全序列并行算力（第三章实测在 $T = 256$ 时双层 LSTM 前向时延高达 40.26 ms，约为同序列长度 Transformer 的 12 倍）；其二，历史信息仍被迫压缩进固定维度的单一向量 $bold(C)_t$，面对复杂跨小节主题复用时依然面临容量瓶颈。


== 因果自注意力与现代大语言模型

=== Transformer 解码器与因果自注意力机制

为彻底消除循环拓扑的串行计算瓶颈与距离衰减壁垒，Vaswani 等人提出了完全基于自注意力（Self-Attention）的 Transformer 架构#cite(<vaswani2017attention>)。在单向自回归音乐生成中，系统采用纯解码器（Decoder-only）架构（即 GPT 系列基座范式#cite(<radford2019language>)），并衍生出面向长程乐段重复的相对位置 Music Transformer#cite(<huang2018music>)与稀疏注意力变体#cite(<child2019generating>)。

设输入词元序列经词嵌入矩阵 $bold(W)_E in bb(R)^(|cal(V)| times d)$ 与可学习位置编码 $bold(P) in bb(R)^(T times d)$ 相加后得到初始表征 $bold(H)^((0)) = bold(E) + bold(P) in bb(R)^(T times d)$。在每一层解码块中，隐状态分别投影为查询（$bold(Q)$）、键（$bold(K)$）与值（$bold(V)$）张量：

$ bold(Q) = bold(X) bold(W)_Q, quad bold(K) = bold(X) bold(W)_K, quad bold(V) = bold(X) bold(W)_V $ <eq-qkv-proj>

因果缩放点积注意力（Causal Scaled Dot-Product Attention）定义为：

$ "Attention"(bold(Q), bold(K), bold(V)) = "softmax"(frac(bold(Q) bold(K)^T, sqrt(d_k)) + bold(M)) bold(V) $ <eq-attention-core>

其中 $d_k = d \/ h$ 为单头特征维度，缩放因子 $1 \/ sqrt(d_k)$ 用于抑制高维内积方差膨胀导致 Softmax 梯度饱和；$bold(M) in bb(R)^(T times T)$ 为严格下三角因果掩码矩阵：

$ bold(M)_(i, j) = cases(
  0 & i >= j,
  -oo & i < j,
) $ <eq-causal-mask>

多头因果自注意力（Multi-Head Attention, MHA）将表示空间拆分为 $h$ 个并行子空间以同步捕捉节拍骨架、局部音程与跨小节动机呼应，经拼接与输出矩阵 $bold(W)_O in bb(R)^(d times d)$ 融合：

$ "MHA"(bold(X)) = "Concat"("head"_1, "head"_2, dots, "head"_h) bold(W)_O $ <eq-mha-concat>

$ "head"_m = "Attention"(bold(Q) bold(W)_m^Q, bold(K) bold(W)_m^K, bold(V) bold(W)_m^V) $ <eq-single-head>

在残差堆叠拓扑上，前置层归一化（Pre-LN）将 LayerNorm 置于各子层入口而非残差求和之后#cite(<preln>)，形成从输入到深层的无遮挡梯度恒等主干，其单层前向更新由@eq-pre-ln-mha 至@eq-mlp-gelu 给出：

$ bold(X)_("mid") = bold(X) + "MHA"("LayerNorm"(bold(X))) $ <eq-pre-ln-mha>

$ bold(X)_("out") = bold(X)_("mid") + "MLP"("LayerNorm"(bold(X)_("mid"))) $ <eq-pre-ln-mlp>

$ "MLP"(bold(Z)) = "GELU"(bold(Z) bold(W)_(f c 1) + bold(b)_(f c 1)) bold(W)_(f c 2) + bold(b)_(f c 2) $ <eq-mlp-gelu>

同时，输入词嵌入矩阵与输出分类头之间常采用权重绑定（Weight Tying）策略#cite(<tying>)，在紧凑词表下共享同一语义空间并降低参数冗余。@fig-attention-mask 将 Pre-LN 残差解码块堆栈与因果下三角可见性掩码并置呈现，直观展示其数据流与路径长度优势。

#figure(
  image("fig/fig-attention-mask.svg", width: 100%),
  caption: [因果自注意力 Transformer 解码块与下三角可见性掩码原理图。左图展示 GPT2ABC 所采用的 Pre-LN 双残差恒等通路；右图以 ABC 乐谱片段 `K:G |: ^g2 a | b` 为例，刻画下三角掩码矩阵 $bold(M)$ 对未来词元的严格屏蔽与任意历史步 $j <= i$ 间的 $cal(O)(1)$ 直连交互],
) <fig-attention-mask>

从@fig-attention-mask 可以直观看出因果 Transformer 超越循环网络的两重本质原因：一方面，右侧下三角灰底可见区（$M_(i j) = 0$）使当前查询音符 `b` 仅需单次矩阵点积即可直接检索谱头调号 `K:G` 与反复记号 `|:`，将信息交互最大路径长度由循环网络的 $cal(O)(T)$ 压缩至常数 $cal(O)(1)$#cite(<geerlings2020interacting>)，同时将全部 $T$ 个时间步的训练前向转化为高吞吐稠密矩阵乘法（GEMM）并行执行#cite(<loshchilov2017decoupled>)#cite(<karpathy2024llmc>)；另一方面，左侧 Pre-LN 的两条外侧残差跳连绕过了注意力与前馈非线性变换，使梯度在深层网络与训练早期保持平稳幅值，这也是第三章中 Pre-LN GPT2ABC 显著优于同深度 Post-LN Transformer 的核心结构机理。

=== 现代大语言模型底层算子演进

在经典 GPT-2 解码器架构确立之后，经由数万亿词元预训练的现代开源大语言模型（以 LLaMA 家族为代表#cite(<brown2020language>)#cite(<touvron2023llama>)#cite(<touvron2023llama2>)）在归一化、位置编码与门控前馈三个底层算子层面完成了协同演进。为清晰梳理这三项现代算子的计算原理及其对长序列符号建模的启发意义，@fig-llm-operators 并列给出了 RMSNorm、RoPE 与 SwiGLU 的内部算子结构。

#figure(
  image("fig/fig-llm-operators.svg", width: 100%),
  caption: [现代大语言模型三大底层算子演进原理图（RMSNorm、RoPE 与 SwiGLU）。分别展示均方根标量归一化、二维复平面正交旋转相对位置注入以及双路门控前馈网络的数据流与核心工程收益],
) <fig-llm-operators>

结合@fig-llm-operators 的三列结构，三项算子演进的数理本质如下：
+ *均方根层归一化（RMSNorm）*：移除传统 LayerNorm 中的均值中心化步骤，仅依据输入向量的均方根标量执行归一化并乘以可学习增益向量 $bold(g)$：
  $ "RMSNorm"(bold(x)) = frac(bold(x), "RMS"(bold(x))) dot.o bold(g), quad "RMS"(bold(x)) = sqrt(frac(1, d) sum_(i=1)^d x_i^2 + epsilon) $
  该简化在保持表征精度的同时省去一次全维度均值归约，约降低 20% 的归一化访存带宽开销。
+ *旋转位置编码（Rotary Position Embedding, RoPE）*：摒弃绝对可学习位置查找表，将查询向量 $bold(q)_m$ 与键向量 $bold(k)_n$ 按相邻维度两两分组并施加角度为 $theta_i = 10000^(-2i\/d)$ 的正交旋转矩阵 $bold(R)_(Theta, m)$，使二者内积严格满足 $(bold(R)_m bold(q)_m)^T (bold(R)_n bold(k)_n) = bold(q)_m^T bold(R)_(n-m) bold(k)_n$，从而仅依赖相对位置差 $(m - n)$，为长乐段上下文外推提供原生几何不变性。
+ *门控前馈激活（SwiGLU）*：如@fig-llm-operators 右栏所示，SwiGLU 将单路前馈拆分为门控分支 $"Swish"(bold(z) bold(W)_"gate")$ 与值投影分支 $bold(z) bold(W)_"up"$，经逐元素乘积调制后再由 $bold(W)_"down"$ 投影回隐维 $d$，在同等参数量下较单路 ReLU/GELU 提供更强的非线性特征选择能力。

在推理生成阶段，自回归因果模型通常结合温度缩放（Temperature $tau$）、Top-$k$ 截断#cite(<fan2018hierarchical>)与动态核采样（Top-$p$ / Nucleus Sampling）#cite(<holtzman2019curious>)对每步词表概率分布进行重塑，以在语法确定性与旋律多样性之间取得平衡。本文第三、四章的受控实验聚焦于经典 GPT-2（Pre-LN + 权重绑定 + GELU）基座以剥离架构变量并支持与纯原生 C++/CUDA 算子的精确数值对齐，而 RMSNorm、RoPE 与 SwiGLU 为后续长曲式多声部扩展提供了明确的算子升级方向。

=== 参数高效微调与 LoRA 原理

当下游任务需要直接复用数十亿参数的通用预训练大语言模型基座时，全参数微调不仅面临严峻的优化器显存壁垒（FP32 AdamW 需为参数、梯度与一二阶动量分配 $16N$ 字节静态显存），而且在小规模垂直领域音乐语料上极易诱发过拟合与通用序列知识遗忘。在适配器调优（Adapter）#cite(<houlsby2019adapter>)与前缀微调（Prefix-Tuning）#cite(<li2021prefix>)等参数高效微调（PEFT）路线基础上，Hu 等人提出的低秩自适应（Low-Rank Adaptation, LoRA）#cite(<hu2021lora>)#cite(<hu2022lora>)依托“任务适配权重增量具有极低内在秩（Intrinsic Rank）”的几何假设#cite(<aghajanyan2021intrinsic>)，成为当前大模型垂直迁移的主流范式。

设线性投影层的冻结预训练权重为 $bold(W)_0 in bb(R)^(d_"out" times d_"in")$，LoRA 将权重更新量 $Delta bold(W)$ 参数化分解为秩 $r << min(d_"out", d_"in")$ 的降维矩阵 $bold(A) in bb(R)^(r times d_"in")$ 与升维矩阵 $bold(B) in bb(R)^(d_"out" times r)$ 之积：

$ bold(W) = bold(W)_0 + Delta bold(W) = bold(W)_0 + frac(alpha, r) dot bold(B) bold(A) $ <eq-lora-formulation>

前向激活映射与非对称初始化分别定义为：

$ bold(h) = bold(W)_0 bold(x) + frac(alpha, r) dot bold(B) bold(A) bold(x) $ <eq-lora-forward>

$ bold(A) ~ cal(N)(0, sigma^2 bold(I)), quad bold(B) equiv bold(0) $ <eq-lora-init>

为直观阐明冻结主干、低秩旁路、无损部署融并以及该技术在本文中的角色边界，@fig-lora-architecture 给出了 LoRA 的完整架构与压缩比剖析。

#figure(
  image("fig/fig-lora.svg", width: 100%),
  caption: [低秩自适应微调（LoRA）参数旁路与推理无损融合原理图。左中区域展示冻结主干 $bold(W)_0$ 与可训练低秩旁路 $(alpha\/r) bold(B) bold(A)$ 的并联前向路径，右侧说明推理零延迟融并公式、参数压缩比示例及本文的实验定位],
) <fig-lora-architecture>

结合@fig-lora-architecture 可得三点关键性质：其一，非对称初始化 $bold(B) equiv bold(0)$ 保证训练第 0 步时恒有 $Delta bold(W) equiv bold(0)$，避免冷启动阶段破坏预训练表征，同时支持跨任务权重的线性算术组合#cite(<ilharco2023editing>)；其二，以 $d = 4096$、$r = 16$ 为例，单层可训练参数量由 $d^2 approx 1.68 times 10^7$ 骤降至 $2 d r approx 1.31 times 10^5$，压缩比达 $rho = d \/ (2r) = 128 times$，将全模型微调显存降至不足 $1\%$；其三，推理部署阶段只需执行单次静态加法 $bold(W)_"deploy" = bold(W)_0 + (alpha\/r) bold(B) bold(A)$ 即可无损融并入主干，引入零额外推理延迟。正如@fig-lora-architecture 右下模块所界定，本文第三、四章为了彻底隔离外部文本语料泄露并精确测算符号音乐自身的标度规律，所有实验均采用从零随机初始化训练，LoRA 则作为未来将通用大模型基座迁移至多风格乐谱创作的重要工程路径予以储备。


== 神经语言模型扩展定律

=== 幂律缩放假说与联合容量—目标模型

Kaplan 等人通过对不同规模因果 Transformer 的大范围实证研究，首次确立了语言模型测试交叉熵损失与非嵌入参数量 $N$、数据规模 $D$ 及训练算力 $cal(C)_"FLOPs" approx 6 N D$ 之间的幂律扩展定律（Scaling Laws）#cite(<kaplan2020scaling>)。在单一容量维度上，充分训练包络下的损失近似满足：

$ cal(L)(N) = (frac(N_c, N))^(alpha_N) + cal(L)_oo $ <eq-ch2-kaplan-n>

式中 $alpha_N$ 为参数标度指数，$N_c$ 为特征尺度常数，$cal(L)_oo$ 为目标序列的不可约信息熵下界。随后 Hoffmann 等人（Chinchilla 定律）进一步提出同时刻画参数容量与训练词元进展的联合加法幂律形式#cite(<hoffmann2022training>)：

$ cal(L)(N, D) = E + A dot (frac(N, 10^6))^(-alpha) + B dot (frac(D, 10^6))^(-beta) $ <eq-ch2-joint-scaling>

而在数据受限场景下，Muennighoff 等人指出必须严格区分独立样本量与多轮重复呈现形成的累计训练目标数#cite(<constrained>)。

在扩展定律统计中，参数规模 $N$ 须剥离仅充当静态查找表的词嵌入与位置嵌入矩阵，聚焦直接参与序列计算与非线性推理的 Transformer 骨干层与最终归一化层。对于包含 $L$ 层解码器、隐维为 $d$ 的标准 Pre-LN 因果模型，非嵌入参数量精确计为：

$ N = L dot (12 d^2 + 13 d) + 2 d $ <eq-ch2-exact-nonemb>

其中每层包含多头注意力投影与偏置（$4 d^2 + 4 d$）、四倍宽前馈网络（$8 d^2 + 5 d$）以及两处 LayerNorm 仿射参数（$4 d$），外加末端 LayerNorm 的 $2 d$ 参数。在 FP32 单精度 AdamW 训练下，权重（$4N$）、梯度（$4N$）与一二阶优化器动量（$8N$）共同构成 $M_"static" = 16 N$ 字节的静态显存刚性基线，直接限定单张 GPU 可承载的容量上限。

=== 数据协同边界与符号音乐熵下界

当模型容量 $N$ 持续增长而有效数据规模 $D$ 未同步扩展时，过拟合损失增量 $delta cal(L) = cal(L)_"val" - cal(L)_"train"$ 服从幂律耦合关系#cite(<kaplan2020scaling>)#cite(<hoffmann2022training>)：

$ delta cal(L) approx (frac(N^(alpha_N / alpha_D), D))^sigma $ <eq-ch2-overfit-ratio>

由实证临界比 $alpha_N \/ alpha_D approx 0.74$ 可得抑制过拟合所需的数据协同下界：

$ D_("min") prop N^(0.74) $ <eq-ch2-dmin>

@eq-ch2-dmin 意味着参数量每扩张两个数量级，有效训练数据规模需扩张超过 30 倍；面对高保真标注乐谱稀缺的现实瓶颈#cite(<wang2020pop909>)，这在理论上构成了第四章引入十二平均律群对称移调增强的直接动因。

另一方面，香农信息论指出平稳遍历离散信源存在固有条件熵率：

$ H(cal(X)) = lim_(T -> oo) frac(1, T) H(X_1, X_2, dots, X_T) $ <eq-ch2-entropy-rate>

为阐明为何开放域自然语言的经验扩展常数不能直接照搬至符号音乐，@fig-scaling-law-principle 从三元缩放建模框架与跨领域结构差异两个层面给出了原理对照。

#figure(
  image("fig/fig-scaling-law-principle.svg", width: 100%),
  caption: [神经语言模型扩展定律与符号音乐熵下界原理图。上层展示非嵌入参数 $N$、累计评分目标 $D$ 与联合幂律模型 $cal(L)(N, D)$ 的定量框架；中线标示数据协同下界约束；下层对比开放域自然语言与 ABC 离散符号音乐在词表规模、实测标度指数、不可约熵界与语法刚性上的结构差异],
) <fig-scaling-law-principle>

如@fig-scaling-law-principle 下层对照所示，开放域自然语言面对 $3 times 10^4$ 至 $5 times 10^4$ 量级的开放词表，大量模型容量消耗于广义世界知识与多义词映射，其充分包络参数指数约 $alpha_N approx 0.076$、不可约熵界约 $1.5 ~ 1.8 " nats"$，且语义容错空间较大；相比之下，ABC 乐理词表仅包含 $|cal(V)| = 118$ 个紧凑原语，序列演化受到调式音阶排他性与小节拍值守恒的强代数约束。正如第四章在跨三个数量级六档容量梯队（$0.20 "M"$ 至 $302.31 "M"$）上的整档留出实测所证实的，ABC 符号音乐在联合幂律下的参数标度指数达 $alpha = 0.248$、不可约截距 $E = 0.380$，呈现出显著陡峭的早期容量收益与更低的熵下界，同时在 85M 以上呈现出明显的边际收益衰减特征。


== 统计似然与计算音乐学双轨评估体系

=== 统计学习层度量：NLL、PPL 与跨词表 BPC

评估自回归序列生成模型的首要统计准则是未知测试集上的掩码负对数似然（Negative Log-Likelihood, NLL）与困惑度（Perplexity, PPL）。对于包含 $T$ 个有效目标的规范乐谱序列 $bold(x) = (x_1, x_2, dots, x_T)$，模型赋予的平均交叉熵损失与困惑度分别定义为：

$ H(P, Q) = - frac(1, T) sum_(t=1)^T log_e Q(x_t | x_1, x_2, dots, x_(t-1)) $ <eq-ch2-cross-entropy>

$ "PPL" = exp(H(P, Q)) = exp(- frac(1, T) sum_(t=1)^T log_e Q(x_t | x_(<t))) = (product_(t=1)^T frac(1, Q(x_t | x_(<t))))^(1 / T) $ <eq-ch2-ppl>

在物理含义上，困惑度表征模型在每个预测步面临的“等价有效分支选择数”。在本研究的紧凑乐理词表（$|cal(V)| = 118$）下，若测试困惑度从 Vanilla RNN 的 3.94 与 LSTM 的 3.19 压降至 GPT2ABC 与 XL 的 2.36 附近，说明模型已将单步候选不确定性压缩至两个多有效乐理选项之内。

然而，不同分词器切分同一规范文本所得的词元步数 $T$ 截然不同，直接比较每词元 NLL 或 PPL 会引入严重的尺度失真。为此，本文引入与词表粒度无关的每字符比特率（Bits per Character, BPC）：

$ "BPC" = frac(S, C dot ln 2) $ <eq-ch2-bpc>

其中 $S$ 为模型在整个测试集有效目标上累计的总自然对数负似然，$C$ 为固定解析路径下的规范乐谱总字符数。该指标将字符级、BPE 与专用乐理分词统一折算至每原始字符所需编码比特数，构成了第三章跨分词方案公平消融的唯一信息论标尺。

=== 事件音乐层度量：无修复解析、9 维 MusPy 与自相似矩阵

单一统计似然指标存在天然盲区：一方面，低交叉熵可能伴随模型向高频“安全模式”坍缩（表现为音域收窄、休止符减少与熵值偏低）；另一方面，单个非法语法字符对整段序列平均 NLL 影响微弱，却足以导致整首乐谱无法被下游解析器编译或破坏小节拍值守恒。为此，本文建立“统计学习层 + 事件音乐层”并行的双轨评估架构，如@fig-eval-dual-track 所示。

#figure(
  image("fig/fig-eval-dual-track.svg", width: 100%),
  caption: [统计似然与计算音乐学双轨评估架构原理图。顶部统一接入未知测试旋律族与固定采样协议生成的无修复乐谱；左轨度量 NLL、PPL、BPC 与 Top-1/Top-5 统计拟合；右轨经确定性 ABC 2.1 解析器量化语法接受率与八小节覆盖率，并联输出 9 维 MusPy 特征与小节级自相似矩阵（SSM）],
) <fig-eval-dual-track>

结合@fig-eval-dual-track 右轨所示结构，事件音乐层评估由三个互补模块组成：
+ *无修复确定性解析与窗口覆盖*：在严格禁止任何后处理语法修补的前提下，采用 ABC 2.1 确定性解析器对批量采样输出进行校验，同步记录语法接受率（$a \/ n$）、满足至少完整八小节可评窗口的共同八小节覆盖率（$b \/ n$）以及小节时值守恒一致性。所有音乐学描述符必须与覆盖率联合解读，避免以少数成功样本掩盖低覆盖缺陷。
+ *9 维 MusPy 客观计算音乐学指标*#cite(<dong2020muspy>)：将通过解析的有效曲目与真实隔离测试集参照（Ground Truth, GT）在九个正交维度上进行分布均值与标准差对账：
  1. *音高跨度（Pitch Range）*：全曲最高与最低 MIDI 音高的半音差，衡量旋律纵向活动音域；
  2. *独特音高数（Number of Unique Pitches）*：全曲出现的不同绝对半音音高种类数；
  3. *独特音级数（Number of Unique Pitch Classes）*：折叠至模 12 纯八度空间内的音级种类数（自然七声音阶通常接近 7）；
  4. *多音织体度（Polyphony）*：单位时间切片内平均并发音符数（单声部民谣理论值恒为 1.0）；
  5. *调式音阶一致性（Scale Consistency）*：落入最优拟合调式音阶内的音符占比，衡量调性纯净度；
  6. *音高信息熵（Pitch Entropy）*：全曲绝对音高概率分布的香农熵；
  7. *音级信息熵（Pitch Class Entropy）*：模 12 音级分布的香农熵，反映调内各音级均衡度；
  8. *空白节拍率（Empty Beat Rate）*：有效节拍网格中未发音空白拍的比例，用于诊断休止符保守收缩；
  9. *律动一致性（Groove Consistency）*：相邻小节起音与时值节奏模式的余弦相似度，衡量节拍骨架稳定性。
+ *小节级自相似矩阵（Self-Similarity Matrix, SSM）*#cite(<foote2000visualizing>)：将生成曲目按小节提取 12 维音级色度向量 $bold(c)_i$，计算任意两小节间的余弦相似度矩阵 $S_(i j) = cos(bold(c)_i, bold(c)_j)$。矩阵中平行于主对角线的高亮亮带直观对应乐句重复与二段体回环结构，为第四章前缀条件续写的长程曲式诊断提供可视化的结构证据。此外，通过解析校验的 ABC 符号乐谱还可直接输入 Karplus-Strong 离散弦振动物理合成管线#cite(<karplus1983digital>)完成从文本到音频波形的闭环校验。


== 本章小结

本章系统构建了支撑全文实验设计的五大理论与技术模块，并针对每项核心技术给出了原理架构分析。首先，解析了 ABC 记谱法的谱头—正文解耦结构，结合王奕“有效性—无损性”双边界理论阐明了局部原子事实固化与高层和声关系开放之间的分词接口准则；其次，从雅可比连乘范数上界出发推导了朴素 RNN 的 BPTT 梯度弥散动力学，并从加性细胞状态通道（CEC）剖析了 LSTM 缓解梯度衰减却仍受限于串行步进的机理；再次，形式化推导了 Pre-LN 因果多头自注意力 Transformer 解码器及其 $cal(O)(1)$ 跨小节交互通路，系统梳理了 RMSNorm、RoPE、SwiGLU 三大现代大模型算子与 LoRA 低秩旁路微调的数学原理及本文定位；随后，阐述了神经语言模型联合扩展定律、非嵌入参数统计公式（$N = L(12 d^2 + 13 d) + 2 d$）、数据协同下界及符号音乐的低熵强约束特征；最后，确立了融合 NLL、PPL、跨词表 BPC、无修复解析覆盖率、9 维 MusPy 特征与小节级 SSM 的双轨评估框架。

上述理论框架与后续两章一一对应：分词双边界、循环/注意力梯度机理与双轨指标直接指导第三章的零泄露语料隔离、`ABCTokenizer` 消融及四类架构受控基准；而联合扩展定律、数据协同边界、十二平均律群对称性与 SSM 结构分析，则为第四章跨三个数量级的六档非嵌入容量梯队（$0.20 "M"$ 至 $302.31 "M"$）整档留出外推检验与前缀可控续写奠定了严密的理论基础。
