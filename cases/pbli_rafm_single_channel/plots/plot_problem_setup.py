"""Draw the single-channel cross-section in the two-channel figure's style."""
from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib import font_manager
from matplotlib.patches import FancyArrowPatch, Rectangle

# Geometry coordinates in cm; the cross-section is drawn to scale.
half_width, half_height, wall = 4, 6, 4
W, H = half_width + wall, half_height + wall

# Calibri-like typography, with fallbacks for other systems.
installed = {font.name for font in font_manager.fontManager.ttflist}
for font in ("Calibri", "Carlito", "Arial", "Liberation Sans", "DejaVu Sans"):
    if font in installed:
        plt.rcParams["font.family"] = font
        break

fig = plt.figure(figsize=(11.43, 4.89), facecolor="white")
ax = fig.add_axes([0, 0, 1, 1])
ax.set_aspect("equal")
ax.set_xlim(-38, 42)
ax.set_ylim(-17.11, 17.11)
ax.axis("off")

red = "#C6000B"
teal = "#275953"
black = "#202020"

# RAFM structure and PbLi channel.
ax.add_patch(Rectangle((-W, -H), 2 * W, 2 * H,
                       facecolor=red, edgecolor=black, linewidth=0.8))
ax.add_patch(Rectangle((-half_width, -half_height),
                       2 * half_width, 2 * half_height,
                       facecolor="white", edgecolor=black, linewidth=0.6))
ax.text(-1.9, 8.85, "RAFM (F82H)", color="white", fontsize=14,
        ha="center", va="center")
ax.text(-0.4, 3.5, "PbLi", color=teal, fontsize=15,
        ha="center", va="center")


def dimension(start, end, label, label_pos, color=red, text_color=black):
    """Add a thin, double-headed dimension arrow and its value."""
    ax.add_patch(FancyArrowPatch(start, end, arrowstyle="<->",
                                 mutation_scale=6, linewidth=0.55,
                                 color=color, shrinkA=0, shrinkB=0))
    ax.text(*label_pos, label, color=text_color, fontsize=14,
            ha="center", va="center")


# Channel dimensions and wall thicknesses.
dimension((-4, -4.65), (4, -4.65), "8", (0, -3.85))
dimension((3, -6), (3, 6), "12", (2.0, 0.0))
dimension((-8, -4.65), (-4, -4.65), "4", (-6, -3.85),
          color="white", text_color="white")
dimension((4, -4.65), (8, -4.65), "4", (6, -3.85),
          color="white", text_color="white")
dimension((3, 6), (3, 10), "4", (4.15, 8.0),
          color="white", text_color="white")
dimension((3, -10), (3, -6), "4", (4.15, -8.0),
          color="white", text_color="white")

# Prescribed temperature, source and outer boundary condition.
ax.text(-35, 8.6, "Temperature: 600 K (both materials)",
        fontsize=14, color=black, ha="left", va="center")
ax.text(-35, 4.9, "Uniform tritium source in PbLi:\n10⁻⁷ mol/(m³ s)",
        fontsize=14, color=black, ha="left", va="top", linespacing=1.35)

ax.annotate("Perfect sink: C = 0\nAll outer boundaries",
            xy=(W, 7.8), xytext=(13.5, 8.6),
            fontsize=14, color=black, ha="left", va="center",
            arrowprops=dict(arrowstyle="->", color=black, lw=0.7,
                            shrinkA=4, shrinkB=1))

# Same convention as the original figure; the current mesh lies in x-y.
origin = (-30.4, -8.4)
ax.annotate("", xy=(-22, -8.4), xytext=origin,
            arrowprops=dict(arrowstyle="->", color=red, lw=0.9,
                            shrinkA=0, shrinkB=0))
ax.annotate("", xy=(-30.4, 0), xytext=origin,
            arrowprops=dict(arrowstyle="->", color=red, lw=0.9,
                            shrinkA=0, shrinkB=0))
ax.text(-22, -10.1, "+x axis", fontsize=13, color=red, ha="right")
ax.text(-32.2, -0.65, "+y axis", fontsize=13, color=red, ha="right")

ax.text(21.0, -7.4, "All measurements in [cm]\nFigure drawn to scale",
        fontsize=14, color=black, ha="left", va="center", linespacing=1.25)

out = Path(__file__).with_name("problem_setup.png")
fig.savefig(out, dpi=200, facecolor="white")
plt.close(fig)
