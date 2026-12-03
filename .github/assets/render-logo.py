#!/usr/bin/env python3
"""Regenerate the two README logos. Requires fontTools."""

from pathlib import Path
from string import Template

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont


ASSETS = Path(__file__).resolve().parent


def outline_wordmark():
    """Outline Comfortaa at weight 500; the template supplies the custom stems."""
    paths = []
    with TTFont(ASSETS / "comfortaa/Comfortaa[wght].ttf") as font:
        instantiateVariableFont(font, {"wght": 500}, inplace=True)
        glyphs = font.getGlyphSet()
        cmap = font.getBestCmap()
        scale = 345 / font["head"].unitsPerEm
        for letter, x in (("t", 640.1), ("i", 772.675), ("d", 948.61), ("e", 1170.61)):
            pen = SVGPathPen(glyphs, ntos=lambda n: f"{n:.4f}".rstrip("0").rstrip("."))
            glyphs[cmap[ord(letter)]].draw(
                TransformPen(pen, (scale, 0, 0, -scale, x, 365))
            )
            paths.append(f'      <path id="letter-{letter}" d="{pen.getCommands()}" />')
    return "\n".join(paths)


def main():
    template = Template((ASSETS / "source/tilde.svg.template").read_text(encoding="utf-8"))
    wordmark = outline_wordmark()
    for filename, ink in (("tilde-dark.svg", "#E4E8F0"), ("tilde-light.svg", "#21252B")):
        svg = template.substitute(ink=ink, wordmark=wordmark)
        (ASSETS / filename).write_text(svg, encoding="utf-8")
        print(f"Rendered {filename}")


if __name__ == "__main__":
    main()
