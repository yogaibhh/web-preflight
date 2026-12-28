"""Turn text into SVG paths with Geist, so every visitor sees the same type.

GitHub shows README images without web fonts, so real <text> would fall back
to whatever the visitor's system has.
"""
import os
from functools import lru_cache

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

FONT = os.environ.get("GEIST_TTF", "Geist-Variable.ttf")


@lru_cache
def _font(weight):
    font = instantiateVariableFont(TTFont(FONT), {"wght": weight})
    return font, font.getGlyphSet(), font.getBestCmap(), _kerning(font)


def _kerning(font):
    """Pair kerning from GPOS, both glyph-pair and class-pair tables."""
    pairs, classes = {}, []
    if "GPOS" not in font:
        return pairs, classes
    gpos = font["GPOS"].table
    wanted = {i for f in gpos.FeatureList.FeatureRecord if f.FeatureTag == "kern"
              for i in f.Feature.LookupListIndex}
    for i in sorted(wanted):
        for st in gpos.LookupList.Lookup[i].SubTable:
            st = getattr(st, "ExtSubTable", st)
            if getattr(st, "LookupType", 2) != 2:
                continue
            if st.Format == 1:
                for left, ps in zip(st.Coverage.glyphs, st.PairSet):
                    for r in ps.PairValueRecord:
                        adv = getattr(r.Value1, "XAdvance", 0) if r.Value1 else 0
                        pairs.setdefault((left, r.SecondGlyph), adv)
            else:
                classes.append(st)
    return pairs, classes


def _kern(kerning, a, b):
    pairs, classes = kerning
    if (a, b) in pairs:
        return pairs[a, b]
    for st in classes:
        if a in st.Coverage.glyphs:
            rec = st.Class1Record[st.ClassDef1.classDefs.get(a, 0)]
            v = rec.Class2Record[st.ClassDef2.classDefs.get(b, 0)].Value1
            return getattr(v, "XAdvance", 0) if v else 0
    return 0


def text(s, x, y, size, weight=400, track=0.0, anchor="start"):
    """Return (path data, width). `track` is letter spacing in em."""
    font, glyphs, cmap, kerning = _font(weight)
    k = size / font["head"].unitsPerEm
    missing = [c for c in s if ord(c) not in cmap]
    if missing:
        raise ValueError(f"Geist has no glyph for {missing}")
    names = [cmap[ord(c)] for c in s]
    xs, cur = [], 0.0
    for i, n in enumerate(names):
        if i:
            cur += _kern(kerning, names[i - 1], n) * k + track * size
        xs.append(cur)
        cur += glyphs[n].width * k
    x -= {"start": 0, "middle": cur / 2, "end": cur}[anchor]
    pen = SVGPathPen(glyphs, ntos=lambda v: f"{v:.1f}".rstrip("0").rstrip("."))
    for n, gx in zip(names, xs):
        glyphs[n].draw(TransformPen(pen, (k, 0, 0, -k, x + gx, y)))
    return pen.getCommands(), cur
