"""Draw the README banner: one commit stopped at the checks, one shipped.

    GEIST_TTF=path/to/Geist-Variable.ttf python .github/assets/src/banner.py

Needs fonttools. Writes a wide and a narrow file, each in light and dark.
Without animation (reduced motion) the picture shows the end of the story.
"""
from pathlib import Path

from glyphs import text

OUT = Path(__file__).resolve().parent.parent
TITLE = "vibecode-ready2prod"
TAGLINE = {"wide": ["Rules, checks and deploys for the web app your AI agent wrote."],
           "narrow": ["Rules, checks and deploys for the", "web app your AI agent wrote."]}
STOPS = [("Agent", "plans, tests, looks", "in a real browser"),
         ("Checks", "a leaked secret", "stops right here"),
         ("Image", "built once,", "never rebuilt"),
         ("Staging", "deployed", "on every merge"),
         ("Tag", "you name", "the version"),
         ("Production", "you press", "the button")]
ALT = ("vibecode-ready2prod: rules, checks and deploys for the web app your AI agent wrote. "
       "A commit travels from the agent through checks, image, staging and tag to production. "
       "A commit with a leaked secret is stopped at the checks.")
THEMES = {
    "dark": dict(bg="#0a0b0e", edge="#262a31", ink="#f6f1ea", soft="#a39d94", rail="#33363d", go="#4cc38a", stop="#ff6a3a"),
    "light": dict(bg="#fffdfa", edge="#ddd8cf", ink="#1b1613", soft="#6d655c", rail="#d8d2c7", go="#1a7f5a", stop="#cf2f16"),
}
T = 13                                       # seconds per loop
# When the good commit reaches each stop, in percent of the loop.
REACH = [34, 42, 51, 62, 72, 83]
EASE = "animation-timing-function:cubic-bezier(.45,0,.15,1)"


def t(s, x, y, size, weight, cls, **kw):
    return f'<path class="{cls}" d="{text(s, x, y, size, weight, **kw)[0]}"/>'


def css(c, gap, axis):
    move = lambda v: f"transform:translate{axis}({v:g}px)"
    a = [f"0%,{REACH[0] - 3}%{{{move(0)};opacity:0}}", f"{REACH[0] - 1}%,{REACH[0]}%{{{move(0)};opacity:1;{EASE}}}"]
    rail = [f"0%,{REACH[0]}%{{stroke-dashoffset:{5 * gap}px;opacity:1;{EASE}}}"]
    for i, p in enumerate(REACH[1:], 1):
        a.append(f"{p}%,{p + (0 if i == 1 else 4)}%{{{move(i * gap)};opacity:1;{EASE}}}")
        rail.append(f"{p}%,{p + (0 if i == 1 else 4)}%{{stroke-dashoffset:{(5 - i) * gap}px;opacity:1;{EASE}}}")
    a += [f"96%{{{move(5 * gap)};opacity:1}}", f"99%,to{{{move(5 * gap)};opacity:0}}"]
    rail += ["96%{stroke-dashoffset:0;opacity:1}", "99%,to{stroke-dashoffset:0;opacity:0}"]
    hit = gap - 34
    lit = "".join(f"@keyframes l{i}{{0%,{p - 1}%{{opacity:0}}{p + 1}%,96%{{opacity:1}}99%,to{{opacity:0}}}}.l{i}{{animation:l{i} {T}s linear infinite}}"
                  for i, p in enumerate(REACH) if i != 1)
    return f"""
.ink{{fill:{c['ink']}}}.soft{{fill:{c['soft']}}}.go{{fill:{c['go']}}}.stop{{fill:{c['stop']}}}
.rail{{stroke:{c['rail']};stroke-width:5}}.done{{stroke:{c['go']};stroke-width:5;stroke-dasharray:{5 * gap}px}}
.node{{fill:{c['bg']};stroke:{c['rail']};stroke-width:5}}.lit{{fill:{c['bg']};stroke:{c['go']};stroke-width:5}}
.gate{{fill:{c['stop']}}}.good{{{move(5 * gap)}}}.round{{opacity:0}}.bad{{{move(hit)}}}.pulse{{fill:none;stroke:{c['go']};stroke-width:4;opacity:0}}
@media(prefers-reduced-motion:no-preference){{
.good{{animation:good {T}s infinite}}.done{{animation:done {T}s infinite}}.bad{{animation:bad {T}s infinite}}
.round{{animation:round {T}s linear infinite}}.square{{animation:square {T}s linear infinite}}
.ga{{animation:ga {T}s infinite}}.gb{{animation:gb {T}s infinite}}.say{{animation:say {T}s infinite}}
.pulse{{transform-box:fill-box;transform-origin:center;animation:pulse {T}s ease-out infinite}}
}}
@keyframes good{{{''.join(a)}}}
@keyframes done{{{''.join(rail)}}}
@keyframes bad{{0%{{{move(0)};opacity:0}}2%,3%{{{move(0)};opacity:1;animation-timing-function:cubic-bezier(.5,0,.9,.6)}}12%{{{move(hit)};opacity:1;animation-timing-function:ease-out}}14%{{{move(hit - 26)};opacity:1;animation-timing-function:ease-in}}16%,28%{{{move(hit)};opacity:1}}31%,to{{{move(hit)};opacity:0}}}}
@keyframes round{{0%,49%{{opacity:1}}51%,to{{opacity:0}}}}
@keyframes square{{0%,49%{{opacity:0}}51%,to{{opacity:1}}}}
@keyframes say{{0%,12%{{opacity:0}}14%,28%{{opacity:1}}31%,to{{opacity:0}}}}
{gates(c, axis)}
@keyframes pulse{{0%,{REACH[5]}%{{opacity:0;transform:scale(.6)}}{REACH[5] + 1}%{{opacity:1;transform:scale(.8)}}{REACH[5] + 9}%,to{{opacity:0;transform:scale(2.3)}}}}
@media(prefers-reduced-motion:no-preference){{{lit}}}
""".replace("\n", "")


def gates(c, axis):
    """The two halves of the barrier: shut on the secret, open for the good commit."""
    other = "Y" if axis == "X" else "X"
    out = ""
    for name, d in (("ga", -34), ("gb", 34)):
        shut, wide = f"transform:translate{other}(0)", f"transform:translate{other}({d}px)"
        out += (f"@keyframes {name}{{0%,11%{{{shut};fill:{c['soft']}}}12%,29%{{{shut};fill:{c['stop']}}}33%,37%{{{shut};fill:{c['soft']}}}"
                f"40%,45%{{{wide};fill:{c['go']}}}49%,to{{{shut};fill:{c['soft']}}}}}")
    return out


def key(cx, cy, c):
    """A small key: the leaked secret."""
    return (f'<circle cx="{cx}" cy="{cy}" r="23" class="stop"/><g fill="none" stroke="{c["bg"]}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">'
            f'<circle cx="{cx - 6}" cy="{cy}" r="6"/><path d="M{cx} {cy}h14v6M{cx + 8} {cy}v5"/></g>')


def build(shape, theme):
    c = THEMES[theme]
    wide = shape == "wide"
    if wide:
        W, H, gap, x0, y0 = 1640, 610, 264, 160, 372
        pos = [(x0 + i * gap, y0) for i in range(6)]
        head = t(TITLE, 70, 140, 96, 600, "ink", track=-.04) + t(TAGLINE[shape][0], 74, 208, 38, 400, "soft")
        gate = [(-6, -58, 12, 56), (-6, 2, 12, 56)]
    else:
        W, H, gap, x0, y0 = 720, 1130, 142, 84, 334
        pos = [(x0, y0 + i * gap) for i in range(6)]
        head = t(TITLE, 46, 104, 64, 600, "ink", track=-.04) + "".join(t(s, 48, 164 + i * 44, 34, 400, "soft") for i, s in enumerate(TAGLINE[shape]))
        gate = [(-58, -6, 56, 12), (2, -6, 56, 12)]
    axis = "X" if wide else "Y"
    (ax, ay), (bx, by) = pos[0], pos[-1]
    line = f'M{ax} {ay}L{bx} {by}'
    out = [head, f'<path class="rail" d="{line}"/><path class="done" d="{line}"/>']
    for i, ((x, y), (name, n1, n2)) in enumerate(zip(pos, STOPS)):
        if i != 1:
            out.append(f'<circle class="node" cx="{x}" cy="{y}" r="15"/>')
            out.append(f'<circle class="lit l{i}" cx="{x}" cy="{y}" r="15"/>')
        if wide:
            out.append(t(name, x, y + 104, 36, 600, "ink", anchor="middle", track=-.01) + t(n1, x, y + 146, 27, 400, "soft", anchor="middle")
                       + t(n2, x, y + 180, 27, 400, "soft", anchor="middle"))
        else:
            out.append(t(name, x + 84, y + 2, 40, 600, "ink", track=-.01) + t(f"{n1} {n2}", x + 84, y + 44, 31, 400, "soft"))
    gx, gy = pos[1]
    for n, (dx, dy, w, h) in zip(("ga", "gb"), gate):
        out.append(f'<rect class="gate {n}" x="{gx + dx}" y="{gy + dy}" width="{w}" height="{h}" rx="6"/>')
    say = "secret found"
    out.append(f'<g class="say">{t(say, gx, gy - 78, 28, 500, "stop", anchor="middle") if wide else t(say, W - 46, gy + 2, 31, 500, "stop", anchor="end")}</g>')
    out.append(f'<circle class="pulse" cx="{bx}" cy="{by}" r="30"/>')
    out.append(f'<g class="bad">{key(ax, ay, c)}</g>')
    out.append(f'<g class="good"><circle class="go round" cx="{ax}" cy="{ay}" r="21"/><rect class="go square" x="{ax - 21}" y="{ay - 21}" width="42" height="42" rx="9"/></g>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W // 2}" height="{H // 2}" role="img" aria-label="{ALT}"><title>{ALT}</title>'
            f'<style>{css(c, gap, axis)}</style><rect x="1.5" y="1.5" width="{W - 3}" height="{H - 3}" rx="24" fill="{c["bg"]}" stroke="{c["edge"]}" stroke-width="3"/>{"".join(out)}</svg>\n')


if __name__ == "__main__":
    for shape in ("wide", "narrow"):
        for theme in THEMES:
            f = OUT / f"banner-{shape}-{theme}.svg"
            f.write_text(build(shape, theme), encoding="utf8", newline="\n")
            print(f.name, f"{f.stat().st_size / 1024:.0f} KB")
