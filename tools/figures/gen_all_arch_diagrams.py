#!/usr/bin/env python3
"""Generate all 12 minimalist black-and-white architecture & principle SVG diagrams
for NENU-Thesis-Typst (revision-v2 / 12-23) and render PNG previews for visual QA."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from linebender_kit import Canvas, FONT_SANS, INK, MUTED, STROKE

FIG_DIR = Path("/ai/ljc/hzc/tannal/NENU-Thesis-Typst/template/fig")
PREVIEW_DIR = Path("/tmp/arch_previews")
PREVIEW_DIR.mkdir(parents=True, exist_ok=True)


def draw_ch1_overview():
    """Ch1: 4-layer research roadmap (clean B&W, sparse text)."""
    c = Canvas(860, 445)
    lx, gx, gw = 20, 140, 700

    # L1
    c.layer_label(lx, 46, "L1 数据隔离", "第 3.2 节")
    c.group(gx, 16, gw, 78, "语料审计与旋律族隔离", badge="族交集 = 0")
    c.box(gx+16, 46, 196, 36, "事件去重", "45,850 → 44,304", sub_size=10.5)
    c.box(gx+252, 46, 196, 36, "旋律族聚类", "22,011 旋律族", sub_size=10.5)
    c.box(gx+488, 46, 196, 36, "按族 8:1:1 切分", "35,442 / 4,425 / 4,437", sub_size=10.5)
    c.arrow([(gx+212, 64), (gx+250, 64)])
    c.arrow([(gx+448, 64), (gx+486, 64)])

    c.divider(114, right_label="契约 1：词表与增广仅限训练族")

    # L2
    c.layer_label(lx, 156, "L2 表示分词", "第 3.3–3.4 节")
    c.group(gx, 126, gw, 78, "确定性可逆分词与信息论对齐", badge="OOV = 0%")
    c.box(gx+16, 156, 196, 36, "ABCTokenizer", "|V| = 118 · K = 4", style="emph", sub_size=10.5)
    c.box(gx+252, 156, 196, 36, "对照分词方案", "Char (43) / BPE (256)", sub_size=10.5)
    c.box(gx+488, 156, 196, 36, "统一 BPC 度量", "0.7037 bpc", sub_size=10.5)
    c.arrow([(gx+212, 174), (gx+250, 174)], both=True)
    c.arrow([(gx+448, 174), (gx+486, 174)])

    c.divider(224, right_label="契约 2：统一规范序列，T = 256")

    # L3
    c.layer_label(lx, 266, "L3 架构规模", "第 3.5 & 4 章")
    c.group(gx, 236, gw, 82, "受控架构基准与跨数量级扩展", badge="3 种子 × 双检查点")
    c.box(gx+16, 266, 196, 40, "四类异构架构", "GPT2ABC 0.8571 (9.57M)", style="emph", sub_size=10.5)
    c.box(gx+252, 266, 196, 40, "六档容量梯队", "0.20M → 302M · α=0.248", sub_size=10.5)
    c.box(gx+488, 266, 196, 40, "Z₁₂ 移调增强", "425k 呈现 · +5 / 域内权衡", sub_size=10.5)
    c.arrow([(gx+212, 286), (gx+250, 286)])
    c.arrow([(gx+448, 286), (gx+486, 286)], both=True)

    c.divider(338, right_label="契约 3：冻结 Best 与 Final 检查点")

    # L4
    c.layer_label(lx, 386, "L4 评估闭环", "第 3.6–4.8 节")
    cards = [
        ("原生 CUDA 引擎", "PyTorch Δ≤3.25e-7"),
        ("无修复语法覆盖", "8 小节 98.8%–99.1%"),
        ("9 维计算音乐学", "MusPy 分布对账"),
        ("前缀配对与 SSM", "50 族 · +0.49 音级"),
    ]
    bw = (gw - 3 * 12) / 4
    for i, (t, s) in enumerate(cards):
        c.box(gx + i * (bw + 12), 352, bw, 52, t, s, style="tint", title_size=12, sub_size=10)

    c.box(gx, 412, gw, 22, "原子断点落盘 · 全局 RNG 持久化 · 原始日志绑定",
          style="dashed", title_size=10.5)
    c.save(FIG_DIR / "arch-overview.svg")


def draw_ch2_abc_structure():
    """Ch2 §2.1: ABC structure & Effectiveness-Losslessness dual boundary."""
    c = Canvas(860, 325)

    # Left: ABC Score
    c.group(18, 16, 368, 292, "ABC 2.1 记谱结构", badge="纯 ASCII")
    c.box(34, 48, 336, 52, "谱头元数据", "X:1  M:4/4  L:1/8  Q:1/4=120  K:G", mono_sub=True, sub_size=10.8)
    c.box(34, 118, 336, 48, "正文事件流", "|: ^g2 a/2b/2 | c'2 B A :|", mono_sub=True, sub_size=11)
    dims = [
        ("音高与八度", "A-G / a-g / ' , / ^ _ ="),
        ("有理数时值", "2, /2, 3/2"),
        ("小节与反复", "|  ||  |:  :|  [1 [2"),
        ("装饰与连音", "(3 · 倚音 · 和弦"),
    ]
    for i, (t, s) in enumerate(dims):
        col, row = i % 2, i // 2
        c.box(34 + col * 174, 184 + row * 58, 162, 48, t, s, title_size=12, sub_size=10)
    c.arrow([(202, 100), (202, 116)])
    c.arrow([(202, 166), (202, 182)])

    # Right: Dual Boundary
    c.group(436, 16, 406, 292, "分词“有效性—无损性”双边界", badge="信息论准绳")
    c.box(454, 50, 370, 66, "边界一：事实—Token 边界（有效性）",
          "固化静态局部原语（^g2、|:、M:4/4）→ G_coord > 0", style="emph", title_size=12.5, sub_size=10.5)
    c.divider(134, x1=452, x2=826, right_label="词表接口（|V| = 118）")
    c.box(454, 148, 370, 66, "边界二：Token—状态边界（无损性）",
          "开放全局和声与动机关系，避免静态硬编码 E_rel > 0", style="neutral", title_size=12.5, sub_size=10.5)
    c.box(454, 232, 178, 58, "反例：纯字符切分", "^g2 拆 3 步 · 序列过长", style="dashed", title_size=11.8, sub_size=10)
    c.box(646, 232, 178, 58, "反例：通用 BPE", "跨小节线合并 |^", style="dashed", title_size=11.8, sub_size=10)

    c.arrow([(386, 83), (434, 83)], label="局部事实")
    c.arrow([(386, 181), (434, 181)], label="长程关系")
    c.save(FIG_DIR / "fig-abc-structure.svg")


def draw_ch2_rnn():
    """Ch2 §2.2: RNN unrolling & BPTT gradient vanishing."""
    c = Canvas(860, 305)

    xs = [95, 270, 485, 660]
    hs = ["h_k", "h_{k+1}", "h_{T-1}", "h_T"]
    xin = ["x_k", "x_{k+1}", "x_{T-1}", "x_T"]
    yout = ["y_k / L_k", "y_{k+1}", "y_{T-1}", "y_T / L_T"]

    c.group(24, 92, 766, 100, "循环隐状态：h_t = tanh(W_hh h_{t-1} + W_xh x_t + b_h)", badge="串行 O(T)")

    for i, x in enumerate(xs):
        c.box(x - 46, 18, 92, 38, yout[i], style="tint", title_size=12)
        c.box(x - 50, 128, 100, 48, hs[i], "tanh(·)", style="emph" if i in (0, 3) else "neutral", title_size=12.5, sub_size=10.5)
        c.box(x - 42, 214, 84, 34, xin[i], style="neutral", title_size=12)
        c.arrow([(x, 214), (x, 178)])
        c.arrow([(x, 128), (x, 58)])

    c.arrow([(145, 152), (218, 152)], label="W_hh")
    c.text(377, 156, "···  Δt = T - k  ···", size=12, color=MUTED, weight="700", anchor="middle")
    c.arrow([(320, 152), (332, 152)])
    c.arrow([(422, 152), (433, 152)])
    c.arrow([(535, 152), (608, 152)], label="W_hh")

    # Backward BPTT dashed path outside group box
    c.arrow([(706, 37), (826, 37), (826, 276), (95, 276), (95, 250)],
            dashed=True, stroke_w=1.6,
            label="BPTT 雅可比连乘：‖∏ ∂h_j / ∂h_{j-1}‖_2 ≤ (γ · ρ)^Δt → 0",
            label_pos=(460, 276))
    c.save(FIG_DIR / "fig-rnn-unrolled.svg")


def draw_ch2_lstm():
    """Ch2 §2.2.3: LSTM 3 gates & additive CEC."""
    c = Canvas(860, 330)

    c.group(130, 16, 600, 260, "LSTM 单元内部数据流", badge="加性通道 CEC")

    # Top CEC highway
    c.box(16, 56, 86, 40, "C_{t-1}", style="emph", title_size=13)
    c.box(758, 56, 86, 40, "C_t", style="emph", title_size=13)
    c.op_circle(254, 76, 15, "×", emph=True)
    c.op_circle(464, 76, 15, "+", emph=True)
    c.arrow([(102, 76), (237, 76)], stroke_w=2.0)
    c.arrow([(269, 76), (447, 76)], stroke_w=2.0, label="f_t ⊙ C_{t-1}")
    c.arrow([(479, 76), (756, 76)], stroke_w=2.0, label="C_t = f_t⊙C_{t-1} + i_t⊙C'_t")

    # 4 gate boxes
    c.box(204, 180, 100, 48, "遗忘门 f_t", "σ(·)", title_size=12, sub_size=10.5)
    c.box(330, 180, 100, 48, "输入门 i_t", "σ(·)", title_size=12, sub_size=10.5)
    c.box(456, 180, 100, 48, "候选态 C'_t", "tanh(·)", title_size=12, sub_size=10.5)
    c.box(582, 180, 100, 48, "输出门 o_t", "σ(·)", title_size=12, sub_size=10.5)

    c.arrow([(254, 180), (254, 93)])
    c.op_circle(464, 130, 14, "×")
    c.arrow([(380, 180), (380, 130), (448, 130)])
    c.arrow([(506, 180), (506, 130), (480, 130)])
    c.arrow([(464, 116), (464, 93)])

    # Output branch
    c.box(596, 110, 64, 28, "tanh", style="tint", title_size=11.5)
    c.op_circle(690, 158, 14, "×")
    c.arrow([(628, 76), (628, 108)])
    c.arrow([(628, 138), (628, 158), (674, 158)])
    c.arrow([(632, 180), (632, 170), (677, 170)])

    # External h_{t-1}, x_t, h_t, y_t
    c.box(16, 232, 86, 40, "h_{t-1}", style="neutral", title_size=13)
    c.box(156, 288, 96, 32, "输入 x_t", style="neutral", title_size=12)
    c.box(758, 138, 86, 40, "h_t", style="tint", title_size=13)
    c.box(758, 232, 86, 40, "输出 y_t", style="neutral", title_size=12)

    c.raw(f'<path d="M 102 252 L 632 252" fill="none" stroke="{STROKE}" stroke-width="1.3"/>')
    c.arrow([(204, 288), (204, 254)])
    for gx_c in [254, 380, 506, 632]:
        c.arrow([(gx_c, 252), (gx_c, 230)])
    c.arrow([(704, 158), (756, 158)], stroke_w=1.6)
    c.arrow([(730, 158), (730, 252), (756, 252)])

    c.box(290, 288, 440, 32, "∂C_t / ∂C_{t-1} = diag(f_t)  （f_t → 1 时近似恒等直传）",
          style="dashed", title_size=11.3)
    c.save(FIG_DIR / "fig-lstm-gate.svg")


def draw_ch2_attention():
    """Ch2 §2.3.1: Pre-LN Transformer block & Causal Mask."""
    c = Canvas(860, 405)

    # Left: Pre-LN Block (shifted +25px cleanly below header + badge)
    c.group(18, 16, 376, 372, "Pre-LN 因果解码块（× L）", badge="残差恒等通路")
    c.box(96, 338, 222, 34, "H^(l-1) = E + P", style="tint", title_size=12)
    c.box(122, 284, 170, 30, "LayerNorm", title_size=12)
    c.box(96, 230, 222, 36, "多头因果自注意力 MHA", style="emph", title_size=12)
    c.op_circle(207, 200, 12, "+", emph=True)
    c.box(122, 154, 170, 30, "LayerNorm", title_size=12)
    c.box(96, 100, 222, 36, "前馈网络 FFN（GELU）", style="neutral", title_size=12)
    c.op_circle(207, 72, 12, "+", emph=True)
    c.box(240, 59, 136, 26, "H^(l) → 下层", style="tint", title_size=11)

    c.arrow([(207, 338), (207, 316)])
    c.arrow([(207, 284), (207, 268)])
    c.arrow([(207, 230), (207, 214)])
    c.arrow([(207, 188), (207, 186)])
    c.arrow([(207, 154), (207, 138)])
    c.arrow([(207, 100), (207, 86)])
    c.arrow([(219, 72), (238, 72)])
    # Residual lines
    c.arrow([(207, 326), (56, 326), (56, 200), (193, 200)], stroke_w=1.5, label="残差", label_pos=(56, 263))
    c.arrow([(207, 187), (56, 187), (56, 72), (193, 72)], stroke_w=1.5, label="残差", label_pos=(56, 129))

    # Right: Causal Mask Matrix
    c.group(422, 16, 420, 372, "因果注意力与下三角掩码 M", badge="路径 O(1)")
    c.box(442, 56, 380, 38, "softmax(Q K^T / √d_k + M) V", style="neutral", title_size=12)

    toks = ["K:G", "|:", "^g2", "a", "|", "b"]
    mx, my, cs = 492, 146, 35
    c.text(mx + 3 * cs, my - 22, "键 j（可见前缀）", size=11, color=INK, weight="700", anchor="middle")
    c.text(mx - 42, my + 3 * cs, "查询 i", size=11, color=INK, weight="700", anchor="middle")
    for idx, tk in enumerate(toks):
        c.text(mx + idx * cs + cs/2, my - 7, tk, size=10.5, color=MUTED, anchor="middle", mono=True)
        c.text(mx - 8, my + idx * cs + cs/2 + 4, tk, size=10.5, color=MUTED, anchor="end", mono=True)
    for r in range(6):
        for col in range(6):
            rx = mx + col * cs
            ry = my + r * cs
            if col == r:
                fill, val, vc = "#d4d4d4", "0", "#000000"
            elif col < r:
                fill, val, vc = "#f2f2f2", "0", "#111111"
            else:
                fill, val, vc = "#ffffff", "-∞", "#737373"
            c.raw(f'<rect x="{rx}" y="{ry}" width="{cs}" height="{cs}" fill="{fill}" stroke="#404040" stroke-width="0.8"/>')
            c.text(rx + cs/2, ry + cs/2 + 4, val, size=10.5, color=vc, weight="700" if col <= r else "400", anchor="middle", mono=True)

    c.box(716, 148, 108, 58, "可见区 j ≤ i", "M_{ij} = 0", style="emph", title_size=11.3, sub_size=10)
    c.box(716, 222, 108, 58, "屏蔽区 j > i", "M_{ij} = -∞", style="dashed", title_size=11.3, sub_size=10)
    c.box(716, 296, 108, 58, "全序列并行", "GEMM 并发", style="tint", title_size=11.3, sub_size=10)
    c.save(FIG_DIR / "fig-attention-mask.svg")


def draw_ch2_llm_operators():
    """Ch2 §2.3.2: RMSNorm, RoPE, SwiGLU (minimal B&W)."""
    c = Canvas(860, 290)

    # Col 1: RMSNorm
    c.group(18, 16, 264, 258, "1. RMSNorm", badge="省均值计算")
    c.box(36, 52, 228, 38, "输入 x ∈ R^d", style="neutral", title_size=12)
    c.box(36, 112, 228, 52, "均方根归一化", "x / √(1/d Σ x_i² + ε)", style="emph", title_size=12, sub_size=10.2)
    c.box(36, 186, 228, 38, "缩放输出  x_norm ⊙ g", style="tint", title_size=12)
    c.text(150, 252, "降低归一化访存约 20%", size=11, color=MUTED, anchor="middle")
    c.arrow([(150, 90), (150, 110)])
    c.arrow([(150, 164), (150, 184)])

    # Col 2: RoPE
    c.group(298, 16, 264, 258, "2. RoPE", badge="相对位置")
    c.box(316, 52, 228, 38, "查询 q_m 与键 k_n", style="neutral", title_size=12)
    c.box(316, 112, 228, 52, "二维正交旋转", "R_{Θ,m} q_m ,  R_{Θ,n} k_n", style="emph", title_size=12, sub_size=10.2)
    c.box(316, 186, 228, 38, "内积仅依赖 (m - n)", style="tint", title_size=12)
    c.text(430, 252, "原生支持长序列外推", size=11, color=MUTED, anchor="middle")
    c.arrow([(430, 90), (430, 110)])
    c.arrow([(430, 164), (430, 184)])

    # Col 3: SwiGLU
    c.group(578, 16, 264, 258, "3. SwiGLU", badge="双路门控")
    c.box(596, 52, 228, 36, "输入 z ∈ R^d", style="neutral", title_size=12)
    c.box(596, 108, 106, 44, "门控分支", "Swish(z W_g)", style="emph", title_size=11.5, sub_size=9.5)
    c.box(718, 108, 106, 44, "值分支", "z W_up", style="neutral", title_size=11.5, sub_size=9.5)
    c.op_circle(710, 176, 13, "⊙", emph=True)
    c.box(596, 202, 228, 34, "下投影 (·) W_down", style="tint", title_size=12)
    c.text(710, 258, "逐元素门控替代 GELU", size=11, color=MUTED, anchor="middle")
    c.arrow([(710, 88), (649, 106)])
    c.arrow([(710, 88), (771, 106)])
    c.arrow([(649, 152), (649, 176), (695, 176)])
    c.arrow([(771, 152), (771, 176), (725, 176)])
    c.arrow([(710, 189), (710, 200)])

    c.save(FIG_DIR / "fig-llm-operators.svg")


def draw_ch2_lora():
    """Ch2 §2.3.3: LoRA bypass & lossless merge (minimal B&W)."""
    c = Canvas(860, 325)

    # Top output & sum
    c.box(196, 16, 268, 36, "输出 h = W_0 x + (α/r) B A x", style="emph", title_size=12.5)
    c.op_circle(330, 82, 14, "+", emph=True)
    c.arrow([(330, 68), (330, 54)])

    # Frozen W_0
    c.group(20, 122, 232, 134, "冻结主干", style="dashed", badge="Frozen")
    c.box(40, 162, 192, 74, "原始权重 W_0", "R^{d_out × d_in}", style="tint", title_size=12.5, sub_size=11)

    # Trainable A, B
    c.group(276, 122, 290, 134, "低秩旁路", style="neutral", badge="r ≪ d")
    c.box(300, 206, 242, 36, "A ∈ R^{r × d_in}  （高斯初始化）", title_size=11.5)
    c.box(322, 150, 198, 36, "B ∈ R^{d_out × r}  （零初始化）", style="emph", title_size=11.5)
    c.arrow([(421, 206), (421, 188)])

    # Input x
    c.box(212, 278, 236, 34, "输入 x ∈ R^{d_in}", style="tint", title_size=12.5)
    c.arrow([(330, 278), (330, 266), (136, 266), (136, 238)])
    c.arrow([(330, 278), (330, 266), (421, 266), (421, 244)])
    c.arrow([(136, 162), (136, 82), (314, 82)], label="W_0 x", label_pos=(212, 82))
    c.arrow([(421, 150), (421, 82), (346, 82)], label="(α/r) B A x", label_pos=(421, 102))

    # Right: Deployment merge
    c.group(596, 16, 246, 296, "推理融并与定位", badge="零额外延迟")
    c.box(614, 54, 210, 68, "权重无损融并", "W = W_0 + (α/r) B A", style="emph", title_size=12, sub_size=10.8)
    c.box(614, 140, 210, 68, "压缩比示例", "d=4096, r=16 → 128×", title_size=12, sub_size=10.8)
    c.box(614, 226, 210, 68, "本文角色界定", "第 3–4 章从零训练\nLoRA 作后续迁移路径", style="dashed", title_size=12, sub_size=10.2)
    c.arrow([(566, 188), (594, 188)], dashed=True)
    c.save(FIG_DIR / "fig-lora.svg")


def draw_ch2_scaling():
    """Ch2 §2.4: Scaling law & NLP vs Symbolic Music contrast."""
    c = Canvas(860, 340)

    c.layer_label(18, 52, "联合缩放", "C ≈ 6 N D")
    c.group(126, 16, 716, 98, "参数—目标联合幂律框架")
    c.box(142, 48, 174, 52, "非嵌入参数 N", "L(12d² + 13d) + 2d", title_size=12, sub_size=10.2)
    c.box(336, 48, 162, 52, "累计目标 D", "有效评分目标数", title_size=12, sub_size=10.2)
    c.box(518, 48, 308, 52, "联合幂律模型", "L(N,D) = E + A(N/10^6)^(-α) + B(D/10^6)^(-β)", style="emph", title_size=12, sub_size=10)
    c.arrow([(316, 74), (334, 74)])
    c.arrow([(498, 74), (516, 74)])

    c.divider(142, right_label="泛化约束：D_min ∝ N^0.74")

    c.layer_label(18, 224, "领域差异", "为何需实测")
    c.group(126, 160, 342, 164, "自然语言（NLP 参照）", style="dashed", badge="开放词表")
    c.box(144, 194, 306, 34, "词表规模：|V| ≈ 3×10^4 ~ 5×10^4", title_size=11.5)
    c.box(144, 236, 306, 34, "标度指数：α_N ≈ 0.076 · 熵界 1.5~1.8", title_size=11.5)
    c.box(144, 278, 306, 34, "语法容错高，语义自由度大", style="tint", title_size=11.3)

    c.group(500, 160, 342, 164, "ABC 符号音乐（本文实测）", style="neutral", badge="紧凑强约束")
    c.box(518, 194, 306, 34, "词表规模：|V| = 118（乐理原语）", style="emph", title_size=11.5)
    c.box(518, 236, 306, 34, "本文实测：α = 0.248 · 截距 E = 0.380", style="emph", title_size=11.5)
    c.box(518, 278, 306, 34, "小节时值守恒与调号全局强约束", style="tint", title_size=11.3)

    c.arrow([(468, 242), (498, 242)], both=True)
    c.save(FIG_DIR / "fig-scaling-law-principle.svg")


def draw_ch2_eval():
    """Ch2 §2.5: Dual-track statistical + musicological evaluation."""
    c = Canvas(860, 330)

    c.box(238, 16, 384, 42, "未知测试族 / 无修复采样序列", "τ = 0.85 · Top-p = 0.95 · 上限 2048", style="emph", title_size=12.5, sub_size=10.5)

    # Left Track
    c.group(18, 92, 398, 222, "第一轨：统计学习层", badge="分布拟合")
    c.box(36, 126, 174, 52, "掩码 NLL", "有效目标加权平均", title_size=12, sub_size=10)
    c.box(226, 126, 174, 52, "困惑度 PPL", "exp(NLL) 分支因子", title_size=12, sub_size=10)
    c.box(36, 192, 174, 52, "每字符 BPC", "S / (C · ln 2)", style="emph", title_size=12, sub_size=10)
    c.box(226, 192, 174, 52, "Top-1 / Top-5", "排序命中率", title_size=12, sub_size=10)
    c.box(36, 258, 364, 40, "盲区：低 NLL 无法独自反映语法与音乐结构", style="dashed", title_size=11)

    # Right Track
    c.group(444, 92, 398, 222, "第二轨：事件音乐层", badge="无修复解析")
    c.box(462, 126, 362, 46, "确定性 ABC 2.1 解析器", "语法接受率 · 8 小节覆盖率 · 小节时值", style="emph", title_size=12, sub_size=10)
    c.box(462, 188, 174, 56, "9 维 MusPy 指标", "音域 / 音级 / 音阶 / 熵 / 律动", title_size=11.8, sub_size=9.8)
    c.box(650, 188, 174, 56, "自相似矩阵 SSM", "S_{ij} = cos(c_i, c_j)", title_size=11.8, sub_size=10)
    c.box(462, 258, 362, 40, "原则：九维特征须与覆盖率及 GT 参照联合解读", style="tint", title_size=11)

    c.arrow([(430, 58), (430, 74), (217, 74), (217, 90)])
    c.arrow([(430, 58), (430, 74), (643, 74), (643, 90)])
    c.arrow([(643, 172), (549, 186)])
    c.arrow([(643, 172), (737, 186)])
    c.save(FIG_DIR / "fig-eval-dual-track.svg")


def draw_ch3_system():
    """Ch3: GPT2ABC end-to-end 4-stratum architecture (minimal B&W)."""
    c = Canvas(900, 480)
    lx, gx, gw = 18, 134, 748

    # Stratum 1
    c.layer_label(lx, 46, "1. 数据词法", "零跨族泄露")
    c.group(gx, 14, gw, 78, "语料隔离与确定性分词", badge="OOV = 0%")
    c.box(gx+14, 44, 166, 36, "事件规范去重", "44,304 条 · K:C", sub_size=10)
    c.box(gx+198, 44, 166, 36, "旋律族 8:1:1", "22,011 族零交集", sub_size=10)
    c.box(gx+382, 44, 174, 36, "ABCTokenizer", "|V|=118 · K=4", style="emph", sub_size=10)
    c.box(gx+574, 44, 160, 36, "对照词表", "Char(43) / BPE(256)", style="dashed", sub_size=10)
    c.arrow([(gx+180, 62), (gx+196, 62)])
    c.arrow([(gx+364, 62), (gx+380, 62)])
    c.arrow([(gx+556, 62), (gx+572, 62)], dashed=True, both=True)

    c.divider(112, right_label="接口：窗口 T = 256，跨曲重置掩码")

    # Stratum 2
    c.layer_label(lx, 188, "2. 解码核心", "GPT2ABC\n9.57M 参数")
    c.group(gx, 124, gw, 146, "12 层 Pre-LN 因果解码器（d=256, h=8, FFN=1024）", badge="对照 RNN / LSTM / Post-LN")
    c.box(gx+14, 158, 118, 72, "双嵌入相加", "H^(0) = E + P", title_size=12, sub_size=10)
    c.group(gx+150, 148, 376, 98, "Pre-LN 解码块 × 12", style="dashed")
    c.box(gx+162, 178, 86, 46, "LN → MHA", "8 头因果", style="emph", title_size=11.5, sub_size=9.8)
    c.op_circle(gx+266, 201, 11, "+")
    c.box(gx+292, 178, 88, 46, "LN → FFN", "GELU 4d", title_size=11.5, sub_size=9.8)
    c.op_circle(gx+398, 201, 11, "+")
    c.box(gx+424, 178, 90, 46, "末端 LN", "稳定尺度", style="tint", title_size=11.5, sub_size=9.8)
    c.box(gx+546, 158, 188, 72, "权重共享输出头", "z_t = LN(H) · W_E^T", style="emph", title_size=12, sub_size=10)

    c.arrow([(gx+132, 201), (gx+160, 201)])
    c.arrow([(gx+248, 201), (gx+253, 201)])
    c.arrow([(gx+277, 201), (gx+290, 201)])
    c.arrow([(gx+380, 201), (gx+385, 201)])
    c.arrow([(gx+409, 201), (gx+422, 201)])
    c.arrow([(gx+514, 201), (gx+544, 201)])
    c.arrow([(gx+640, 230), (gx+640, 258), (gx+73, 258), (gx+73, 232)], dashed=True,
            label="输入 / 输出词嵌入权重绑定（Weight Tying）", label_pos=(gx+356, 258))

    c.divider(290, right_label="优化：AdamW · 50 轮 × 3 种子")

    # Stratum 3
    c.layer_label(lx, 336, "3. 原生引擎", "A40 48GB")
    c.group(gx, 302, gw, 72, "C++/CUDA + cuBLAS 训练引擎与 PyTorch 数值复核", badge="ΔNLL ≤ 3.25e-7")
    c.box(gx+14, 330, 170, 34, "零转置列优先 GEMM", title_size=11.5)
    c.box(gx+198, 330, 170, 34, "融合掩码 Softmax", title_size=11.5)
    c.box(gx+382, 330, 170, 34, "原子计数与断点", title_size=11.5)
    c.box(gx+566, 330, 168, 34, "独立 PyTorch 复核", style="emph", title_size=11.5)
    c.arrow([(gx+184, 347), (gx+196, 347)])
    c.arrow([(gx+368, 347), (gx+380, 347)])
    c.arrow([(gx+552, 347), (gx+564, 347)], dashed=True)

    c.divider(394, right_label="双检查点：Best（验证最优）vs Final（第 50 轮）")

    # Stratum 4
    c.layer_label(lx, 438, "4. 五层评价", "无修复闭环")
    evals = [
        ("统计拟合", "NLL 0.8571 · BPC 0.704"),
        ("过拟合诊断", "Best 0.857 vs Final 3.13"),
        ("语法覆盖", "8 小节 98.77%"),
        ("9 维音乐学", "音阶 0.999 · 音域 14.1"),
        ("延迟显存", "3.31 ms · 5684 MiB"),
    ]
    ew = (gw - 4 * 10) / 5
    for i, (t, s) in enumerate(evals):
        c.box(gx + i * (ew + 10), 406, ew, 56, t, s, style="emph" if i == 0 else "tint",
              title_size=11.5, sub_size=9.5)
    c.save(FIG_DIR / "ch3_01_system.svg")


def draw_ch4_architecture():
    """Ch4: Scaling, Z_12 transposition, holdout & prefix control (minimal B&W)."""
    c = Canvas(900, 485)
    lx, gx, gw = 18, 134, 748

    # Stratum 1
    c.layer_label(lx, 48, "1. 群移调", "定理 1 & 2")
    c.group(gx, 14, gw, 80, "循环群 Z₁₂ 整曲无折叠平移流水线", badge="仅训练族内")
    c.box(gx+14, 46, 166, 36, "原始训练族", "35,442 条", sub_size=10)
    c.box(gx+198, 46, 174, 36, "T_k(p) = p + k", "k ∈ {-5…+6} · 音程守恒", style="emph", sub_size=9.8)
    c.box(gx+390, 46, 168, 36, "增强池审计", "425k 呈现 · 45.4% 重叠", sub_size=9.8)
    c.box(gx+576, 46, 158, 36, "Mini 对照权衡", "+5 -0.104 / 域内 +0.112", style="dashed", sub_size=9.5)
    c.arrow([(gx+180, 64), (gx+196, 64)])
    c.arrow([(gx+372, 64), (gx+388, 64)])
    c.arrow([(gx+558, 64), (gx+574, 64)], dashed=True)

    c.divider(114, right_label="统一配置：Pre-LN · 权重绑定 · T = 256 · 3 种子")

    # Stratum 2
    c.layer_label(lx, 170, "2. 六档梯队", "跨三数量级")
    c.group(gx, 126, gw, 102, "非嵌入参数梯队  N = L(12d² + 13d) + 2d", badge="XL 整档留出")
    tiers = [
        ("Nano", "0.20M · 1.717", "neutral"),
        ("Mini", "1.19M · 1.273", "neutral"),
        ("Base", "14.2M · 0.939", "tint"),
        ("Medium", "25.2M · 0.887", "tint"),
        ("Large", "85.1M · 0.922", "emph"),
        ("XL (留出)", "302M · 0.857", "dashed"),
    ]
    tw = (gw - 28 - 5 * 12) / 6
    for i, (t, s, st) in enumerate(tiers):
        tx = gx + 14 + i * (tw + 12)
        c.box(tx, 158, tw, 54, t, s, style=st, title_size=11.8, sub_size=9.6)
        if i < 5:
            c.arrow([(tx + tw, 185), (tx + tw + 10, 185)], dashed=(i == 4))

    c.divider(248, right_label="15M / 20M / 25M 共同累计目标事后对齐")

    # Stratum 3
    c.layer_label(lx, 310, "3. 外推双轨", "可证伪检验")
    c.group(gx, 260, 366, 94, "XL 整档留出预测", badge="α = 0.248")
    c.box(gx+14, 292, 162, 48, "前五档联合拟合", "E=0.380 · β=0.730", style="emph", title_size=11.3, sub_size=9.8)
    c.box(gx+190, 292, 162, 48, "XL 误差降幅", "拟合内 RMSE -39.4%", title_size=11.3, sub_size=9.8)
    c.arrow([(gx+176, 316), (gx+188, 316)])

    c.group(gx+382, 260, 366, 94, "双轨音乐学评估", badge="3000 请求/档")
    c.box(gx+396, 292, 162, 48, "无修复覆盖率", "Nano 90.4% → XL 99.1%", title_size=11.3, sub_size=9.6)
    c.box(gx+572, 292, 162, 48, "保守偏移诊断", "音域 14.3 < GT 15.5", style="tint", title_size=11.3, sub_size=9.8)
    c.arrow([(gx+558, 316), (gx+570, 316)])

    c.divider(374, right_label="100 提示（50 族），排除输入前 4 小节，仅评分续写第 5–8 小节")

    # Stratum 4
    c.layer_label(lx, 428, "4. 前缀干预", "配对与 SSM")
    c.group(gx, 386, gw, 82, "同提示配对干预（GPT2ABC / Large / XL，600 输出）", badge="10,000× Bootstrap")
    c.box(gx+14, 416, 168, 38, "自由 vs 前缀", "元数据 vs 真前 4 小节", title_size=11.5, sub_size=9.8)
    c.box(gx+198, 416, 174, 38, "音级相似度跃升", "0.440 → 0.935", style="emph", title_size=11.5, sub_size=9.8)
    c.box(gx+388, 416, 168, 38, "95% 族配对区间", "[0.436, 0.553]", title_size=11.5, sub_size=9.8)
    c.box(gx+572, 416, 162, 38, "续写 8 小节 SSM", "平行对角重复带", style="tint", title_size=11.5, sub_size=9.8)
    c.arrow([(gx+182, 435), (gx+196, 435)])
    c.arrow([(gx+372, 435), (gx+386, 435)])
    c.arrow([(gx+556, 435), (gx+570, 435)])
    c.save(FIG_DIR / "arch-ch4-ladder.svg")


def draw_ch5_outlook():
    """Ch5: 4 orthogonal future directions over verified foundation (minimal B&W)."""
    c = Canvas(860, 310)

    paths = [
        ("一、固定预算前沿", "等算力 IsoFLOP 搜索\n2×2 架构正交消融"),
        ("二、时间对齐表示", "按小节/节拍对齐\n对照 MuseTok / BEAT"),
        ("三、结构因果干预", "前缀扰动与动机篡改\n分层量化 SSM 结构"),
        ("四、听评与轻部署", "双盲听评 · POP909 迁移\n剪枝量化与交互创作"),
    ]
    pw = (860 - 36 - 3 * 14) / 4
    for i, (t, body) in enumerate(paths):
        px = 18 + i * (pw + 14)
        c.group(px, 16, pw, 126)
        c.box(px + 10, 26, pw - 20, 32, t, style="emph", title_size=12)
        c.box(px + 10, 66, pw - 20, 66, "", body, style="neutral", sub_size=10.5)
        c.arrow([(px + pw/2, 172), (px + pw/2, 144)], stroke_w=1.4)

    c.box(18, 172, 824, 24, "复用契约：保守旋律族隔离 · 原生检查点数值复核 · 无修复多维评测",
          style="dashed", title_size=11)

    c.group(18, 212, 824, 82, "本文已验证的可复查研究基座（第 3–4 章）", badge="端到端可复现")
    base = [
        ("表示基座", "ABCTokenizer · |V|=118"),
        ("架构与引擎", "GPT2ABC 9.57M · CUDA"),
        ("规模与增强", "0.20M–302M · Z₁₂ 定理"),
        ("双轨与干预", "9 维 MusPy · 50 族配对"),
    ]
    bw = (824 - 28 - 3 * 12) / 4
    for i, (t, s) in enumerate(base):
        c.box(32 + i * (bw + 12), 242, bw, 42, t, s, style="tint", title_size=11.5, sub_size=9.8)
    c.save(FIG_DIR / "fig-outlook.svg")


def main():
    draw_ch1_overview()
    draw_ch2_abc_structure()
    draw_ch2_rnn()
    draw_ch2_lstm()
    draw_ch2_attention()
    draw_ch2_llm_operators()
    draw_ch2_lora()
    draw_ch2_scaling()
    draw_ch2_eval()
    draw_ch3_system()
    draw_ch4_architecture()
    draw_ch5_outlook()

    import cairosvg
    targets = [
        "arch-overview.svg",
        "fig-abc-structure.svg",
        "fig-rnn-unrolled.svg",
        "fig-lstm-gate.svg",
        "fig-attention-mask.svg",
        "fig-llm-operators.svg",
        "fig-lora.svg",
        "fig-scaling-law-principle.svg",
        "fig-eval-dual-track.svg",
        "ch3_01_system.svg",
        "arch-ch4-ladder.svg",
        "fig-outlook.svg",
    ]
    for fn in targets:
        src = FIG_DIR / fn
        dst = PREVIEW_DIR / (src.stem + ".png")
        svg_text = src.read_text(encoding="utf-8")
        preview_svg = svg_text.replace(FONT_SANS, "WenQuanYi Zen Hei")
        cairosvg.svg2png(bytestring=preview_svg.encode("utf-8"), write_to=str(dst), output_width=1100)
        print(f"OK: {fn:32s} -> {src.stat().st_size:6d} B | preview {dst.stat().st_size:6d} B")


if __name__ == "__main__":
    main()
