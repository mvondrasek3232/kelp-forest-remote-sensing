"""
Figure 5 – Methods flowchart for "Kelp! I Need Somebody!"
Marisa Von Drasek, GISC 24800 Introduction to Remote Sensing Analysis, Autumn 2026

Draws the Data -> Processing & analysis -> Results flowchart and saves it as
Fig5_Flowchart.png (8.8 x 6 in at 300 dpi), Fig5_Flowchart.pdf and
Fig5_Flowchart.svg.

Requires: Python 3 and matplotlib  (pip install matplotlib)
Run:      python flowchart.py
Font:     Georgia. If Georgia is not installed, matplotlib falls back to
          Gelasio (a free Georgia look-alike), then DejaVu Serif.
"""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch

plt.rcParams["font.family"] = ["Georgia", "Gelasio", "DejaVu Serif"]
plt.rcParams["svg.fonttype"] = "none"   # keep SVG text editable, font-family "Georgia"

W, H = 8.8, 6.0
fig = plt.figure(figsize=(W, H))
ax = fig.add_axes([0, 0, 1, 1])
ax.set_xlim(0, W); ax.set_ylim(0, H); ax.axis("off")

NAVY, GREEN, GRAY = "#16425B", "#2E7D4F", "#5F6B70"
STY = {
    "data":   dict(fc="#DCE9F2", ec=NAVY),
    "proc":   dict(fc="#DDEFE3", ec=GREEN),
    "result": dict(fc="#F3F5F6", ec=GRAY),
}


def box(cx, cy, w, h, kind, title, lines):
    """Rounded box with a bold title and centered lines of text."""
    s = STY[kind]
    ax.add_patch(FancyBboxPatch((cx - w / 2, cy - h / 2), w, h,
                 boxstyle="round,pad=0,rounding_size=0.09",
                 fc=s["fc"], ec=s["ec"], lw=1.6))
    n = len(lines)
    ty = cy + (n * 0.205) / 2 + 0.02
    ax.text(cx, ty, title, ha="center", va="center", fontsize=13.5,
            fontweight="bold", color="#1F2A30")
    for i, ln in enumerate(lines):
        ax.text(cx, ty - 0.235 * (i + 1), ln, ha="center", va="center",
                fontsize=11.5, color="#1F2A30")
    return dict(l=cx - w / 2, r=cx + w / 2, t=cy + h / 2, b=cy - h / 2, cx=cx, cy=cy)


def arrow(p1, p2, label=None, lpos=0.5, loff=(0, 0.13)):
    """Straight arrow from p1 to p2 with an optional italic label."""
    ax.add_patch(FancyArrowPatch(p1, p2, arrowstyle="-|>", mutation_scale=16,
                 lw=1.6, color="#3D4A50", shrinkA=2, shrinkB=2))
    if label:
        x = p1[0] + (p2[0] - p1[0]) * lpos + loff[0]
        y = p1[1] + (p2[1] - p1[1]) * lpos + loff[1]
        ax.text(x, y, label, ha="center", va="center", fontsize=10.5,
                style="italic", color=GRAY)


# Column headers
for x, t, c in [(1.35, "Data", NAVY), (4.55, "Processing & analysis", GREEN),
                (7.55, "Results", GRAY)]:
    ax.text(x, 5.7, t, ha="center", va="center", fontsize=16, fontweight="bold", color=c)

# Data sources
sbc = box(1.35, 4.55, 2.4, 1.05, "data", "SBC LTER Landsat",
          ["Kelp canopy, 30 m pixels", "Quarterly, 1984–2025"])
sst = box(1.35, 2.85, 2.4, 1.05, "data", "NOAA OISST v2.1",
          ["Daily SST anomaly, 0.25°", "vs. 1971–2000 average"])
kw  = box(1.35, 1.15, 2.4, 1.05, "data", "Kelpwatch.org",
          ["Regional kelp canopy", "totals, 1984–2025 (CSV)"])

# Processing and analysis
py = box(4.55, 4.55, 2.8, 1.05, "proc", "Python",
         ["Clip pixels to N & S regions", "Annual-max canopy layers"])
qg = box(4.55, 2.85, 2.8, 1.3, "proc", "QGIS (EPSG:3310)",
         ["% change in 5 km grid", "Site maps: 2009–13, 2015, 2023–25",
          "SST maps: 15 Sep 2012 & 2015"])
r  = box(4.55, 1.15, 2.8, 1.3, "proc", "R (ggplot2)",
         ["Kelp as % of 2004–2013 mean", "Annual mean SST per region",
          "Spearman correlation"])

# Results (poster figures)
f1 = box(7.55, 4.75, 2.2, 0.62, "result", "Fig. 1", ["Study area + % change"])
f2 = box(7.55, 3.85, 2.2, 0.62, "result", "Fig. 2", ["SST anomaly maps"])
f3 = box(7.55, 2.95, 2.2, 0.62, "result", "Fig. 3", ["Before / peak loss / recent"])
f4 = box(7.55, 1.15, 2.2, 0.62, "result", "Fig. 4", ["Kelp vs. SST correlation"])

# Arrows
arrow((sbc["r"], sbc["cy"]), (py["l"], py["cy"]))
arrow((py["cx"], py["b"]), (qg["cx"], qg["t"]))
arrow((sst["r"], sst["cy"]), (qg["l"], qg["cy"]), "2 dates", loff=(0, 0.14))
arrow((sst["r"] - 0.3, sst["b"]), (r["l"] + 0.15, r["t"]), "1984–2025",
      lpos=0.45, loff=(-0.42, 0))
arrow((kw["r"], kw["cy"]), (r["l"], r["cy"] - 0.05))
for f in (f1, f2, f3):
    arrow((qg["r"], qg["cy"] + (f["cy"] - qg["cy"]) * 0.25), (f["l"], f["cy"]))
arrow((r["r"], r["cy"]), (f4["l"], f4["cy"]))

# Footnote
ax.text(W / 2, 0.18,
        "Kelp canopy = annual maximum of quarterly canopy area. Regions digitized "
        "in QGIS. All maps in NAD83 / California Albers.",
        ha="center", va="center", fontsize=10.5, style="italic", color=GRAY)

fig.savefig("Fig5_Flowchart.png", dpi=300, facecolor="white")
fig.savefig("Fig5_Flowchart.pdf", facecolor="white")
fig.savefig("Fig5_Flowchart.svg", facecolor="white")
print("Saved Fig5_Flowchart.png, .pdf and .svg")
