"""Minimalist black-and-white technical architecture SVG toolkit.

Inspired by Linebender (xilem-architecture.svg) & academic thesis print style:
  - Pure white canvas, zero decorative clutter, no redundant in-figure title/subtitle
    (figure captions are rendered by Typst #figure)
  - Strictly monochrome black-and-white / grayscale hierarchy:
      * "white" / "neutral": white fill (#ffffff), crisp black stroke (#1a1a1a)
      * "tint"  / "soft"   : subtle gray fill (#f5f5f5), dark stroke (#262626)
      * "emph"  / "bold"   : light gray fill (#e8e8e8), bold black stroke (#000000, 1.6pt)
      * "dark"             : solid charcoal fill (#1f1f1f), white text (for key badges/focus)
      * "dashed"           : white fill, dashed dark gray stroke (#404040)
  - Pure orthogonal (right-angle) connectors with crisp arrowheads
"""
from html import escape

FONT_SANS = (
    "Noto Sans CJK SC, Source Han Sans SC, WenQuanYi Zen Hei, "
    "PingFang SC, Microsoft YaHei, DejaVu Sans, sans-serif"
)
FONT_MONO = "DejaVu Sans Mono, Liberation Mono, Consolas, monospace"

# Monochrome styles: (outer_fill, inner_fill, stroke, text_ink, sub_ink)
PAL = {
    "neutral": ("#f7f7f7", "#ffffff", "#1f1f1f", "#111111", "#4a4a4a"),
    "tint":    ("#f2f2f2", "#f7f7f7", "#262626", "#111111", "#4a4a4a"),
    "emph":    ("#ebebeb", "#ebebeb", "#000000", "#000000", "#333333"),
    "dark":    ("#1f1f1f", "#1f1f1f", "#000000", "#ffffff", "#e5e5e5"),
    "dashed":  ("#ffffff", "#ffffff", "#404040", "#111111", "#4a4a4a"),
}

INK = "#111111"
MUTED = "#525252"
STROKE = "#1a1a1a"
DIVIDER = "#737373"


def esc(s: str) -> str:
    return escape(str(s), quote=True)


def vis_width(s: str, cjk_px: float = 11.8, asc_px: float = 6.8) -> float:
    return sum(cjk_px if ord(ch) > 127 else asc_px for ch in s)


class Canvas:
    def __init__(self, w: int, h: int):
        self.w = w
        self.h = h
        self.parts = [
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
            f'viewBox="0 0 {w} {h}" font-family="{FONT_SANS}">',
            "<defs>",
            '<marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6.5" '
            'markerHeight="6.5" orient="auto-start-reverse">'
            f'<path d="M 0 1 L 9 5 L 0 9 z" fill="{STROKE}"/></marker>',
            '<marker id="ah-gray" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6.5" '
            'markerHeight="6.5" orient="auto-start-reverse">'
            '<path d="M 0 1 L 9 5 L 0 9 z" fill="#525252"/></marker>',
            "</defs>",
            f'<rect width="{w}" height="{h}" fill="#ffffff"/>',
        ]

    def raw(self, svg_str: str):
        self.parts.append(svg_str)

    def divider(self, y: float, x1: float = 20, x2: float = None, dashed: bool = True, right_label: str = ""):
        if x2 is None:
            x2 = self.w - 20
        da = ' stroke-dasharray="5 4"' if dashed else ""
        self.parts.append(
            f'<line x1="{x1}" y1="{y}" x2="{x2}" y2="{y}" stroke="{DIVIDER}" stroke-width="1.0"{da}/>'
        )
        if right_label:
            self.parts.append(
                f'<text x="{x2}" y="{y - 6}" font-size="11" font-weight="600" '
                f'text-anchor="end" fill="{MUTED}">{esc(right_label)}</text>'
            )

    def layer_label(self, x: float, y: float, title: str, sub: str = ""):
        self.parts.append(
            f'<text x="{x}" y="{y}" font-size="14" font-weight="700" fill="{INK}">{esc(title)}</text>'
        )
        if sub:
            for i, ln in enumerate(sub.split("\n")):
                self.parts.append(
                    f'<text x="{x}" y="{y + 17 + i*15}" font-size="11" fill="{MUTED}">{esc(ln)}</text>'
                )

    def group(self, x: float, y: float, w: float, h: float, title: str = "",
              style: str = "neutral", dashed: bool = False, badge: str = ""):
        outer, _, stroke, tink, _ = PAL[style]
        da = ' stroke-dasharray="5 3"' if (dashed or style == "dashed") else ""
        self.parts.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="4" '
            f'fill="{outer}" stroke="{stroke}" stroke-width="1.3"{da}/>'
        )
        if title:
            self.parts.append(
                f'<text x="{x + 12}" y="{y + 22}" font-size="13.5" font-weight="700" fill="{tink}">{esc(title)}</text>'
            )
        if badge:
            bw = max(52, vis_width(badge, 11.2, 6.5) + 18)
            self.parts.append(
                f'<rect x="{x + w - bw - 10:.1f}" y="{y + 7}" width="{bw:.1f}" height="20" rx="10" '
                f'fill="#ffffff" stroke="{stroke}" stroke-width="1"/>'
            )
            self.parts.append(
                f'<text x="{x + w - bw/2 - 10:.1f}" y="{y + 20.5}" font-size="10.5" font-weight="600" '
                f'text-anchor="middle" fill="{tink}">{esc(badge)}</text>'
            )

    def box(self, x: float, y: float, w: float, h: float, title: str, sub: str = "",
            style: str = "neutral", title_size: float = 13, sub_size: float = 11,
            mono_sub: bool = False, rx: float = 3, stroke_w: float = None, dashed: bool = False):
        _, inf, stroke, tink, sink = PAL[style]
        if stroke_w is None:
            stroke_w = 1.6 if style == "emph" else 1.2
        da = ' stroke-dasharray="4 3"' if (dashed or style == "dashed") else ""
        self.parts.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" '
            f'fill="{inf}" stroke="{stroke}" stroke-width="{stroke_w}"{da}/>'
        )
        title_lines = title.split("\n") if title else []
        sub_lines = sub.split("\n") if sub else []
        total_h = (
            len(title_lines) * (title_size + 3)
            + len(sub_lines) * (sub_size + 3.5)
            + (3 if (title_lines and sub_lines) else 0)
        )
        start_y = y + (h - total_h) / 2 + (title_size if title_lines else sub_size)
        for i, ln in enumerate(title_lines):
            self.parts.append(
                f'<text x="{x + w/2:.1f}" y="{start_y + i*(title_size + 3):.1f}" font-size="{title_size}" '
                f'font-weight="700" text-anchor="middle" fill="{tink}">{esc(ln)}</text>'
            )
        if sub_lines:
            sub_y0 = (start_y + len(title_lines) * (title_size + 3) + 2) if title_lines else start_y
            ff = f' font-family="{FONT_MONO}"' if mono_sub else ""
            for j, ln in enumerate(sub_lines):
                self.parts.append(
                    f'<text x="{x + w/2:.1f}" y="{sub_y0 + j*(sub_size + 3.5):.1f}" font-size="{sub_size}"{ff} '
                    f'text-anchor="middle" fill="{sink}">{esc(ln)}</text>'
                )

    def text(self, x: float, y: float, s: str, size: float = 12, color: str = INK,
             weight: str = "400", anchor: str = "start", mono: bool = False):
        ff = f' font-family="{FONT_MONO}"' if mono else ""
        self.parts.append(
            f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" '
            f'text-anchor="{anchor}" fill="{color}"{ff}>{esc(s)}</text>'
        )

    def arrow(self, pts, dashed: bool = False, gray: bool = False,
              label: str = "", label_pos=None, stroke_w: float = 1.3, both: bool = False):
        sc = "#525252" if gray else STROKE
        mk = "ah-gray" if gray else "ah"
        da = ' stroke-dasharray="5 3"' if dashed else ""
        ms = f' marker-start="url(#{mk})"' if both else ""
        d = "M " + " L ".join(f"{x:.1f} {y:.1f}" for x, y in pts)
        self.parts.append(
            f'<path d="{d}" fill="none" stroke="{sc}" stroke-width="{stroke_w}"'
            f'{da}{ms} marker-end="url(#{mk})"/>'
        )
        if label:
            if label_pos is None:
                mid = pts[len(pts) // 2 - 1]
                nxt = pts[len(pts) // 2]
                lx, ly = (mid[0] + nxt[0]) / 2, (mid[1] + nxt[1]) / 2
            else:
                lx, ly = label_pos
            pw = vis_width(label, 11.2, 6.5) + 10
            self.parts.append(
                f'<rect x="{lx - pw/2:.1f}" y="{ly - 9:.1f}" width="{pw:.1f}" height="17" '
                f'rx="2" fill="#ffffff"/>'
            )
            self.parts.append(
                f'<text x="{lx:.1f}" y="{ly + 3.5:.1f}" font-size="11" font-weight="600" '
                f'text-anchor="middle" fill="{sc}">{esc(label)}</text>'
            )

    def op_circle(self, cx: float, cy: float, r: float, sym: str, emph: bool = False):
        fill = "#ebebeb" if emph else "#ffffff"
        sw = 1.6 if emph else 1.3
        self.parts.append(
            f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}" stroke="{STROKE}" stroke-width="{sw}"/>'
        )
        self.parts.append(
            f'<text x="{cx}" y="{cy + 5}" font-size="14" font-weight="700" '
            f'text-anchor="middle" fill="{INK}">{esc(sym)}</text>'
        )

    def save(self, path):
        with open(path, "w", encoding="utf-8") as f:
            f.write("\n".join(self.parts) + "\n</svg>\n")
