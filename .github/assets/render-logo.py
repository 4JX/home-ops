#!/usr/bin/env python3
"""Build the tilde logo from its SVG template and Comfortaa outlines.

Use --weight and --output-dir for experiments.
"""

import argparse
from pathlib import Path
from string import Template

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont


ASSETS = Path(__file__).resolve().parent
FONT = ASSETS / "comfortaa/Comfortaa[wght].ttf"
TEMPLATE = ASSETS / "source/tilde.svg.template"
DEFAULT_WEIGHT = 600

# Plastic palette: https://plastic.wstone.uk/
PALETTE = {
    "planet": "#56B6C2",
    "shadow": "#3C8993",
    "ribbon": "#E5C07B",
}
THEMES = {
    "tilde.svg": "#E4E8F0",
    "tilde-light.svg": "#21252B",
}

FONT_SIZE = 345
BASELINE = 365
LETTERS = (("t", 640.1), ("i", 772.675), ("d", 948.61), ("e", 1170.61))


def outline_wordmark(weight):
    """Outline the four font glyphs; the template supplies the custom l and d stem."""
    paths = []
    with TTFont(FONT) as font:
        instantiateVariableFont(font, {"wght": weight}, inplace=True)
        glyphs = font.getGlyphSet()
        cmap = font.getBestCmap()
        scale = FONT_SIZE / font["head"].unitsPerEm
        for letter, x in LETTERS:
            pen = SVGPathPen(glyphs, ntos=lambda n: f"{n:.4f}".rstrip("0").rstrip("."))
            glyphs[cmap[ord(letter)]].draw(
                TransformPen(pen, (scale, 0, 0, -scale, x, BASELINE))
            )
            paths.append(f'      <path id="letter-{letter}" d="{pen.getCommands()}" />')
    return "\n".join(paths)


def render(weight, output_dir):
    template = Template(TEMPLATE.read_text(encoding="utf-8"))
    wordmark = outline_wordmark(weight)
    output_dir.mkdir(parents=True, exist_ok=True)
    for filename, ink in THEMES.items():
        svg = template.substitute(PALETTE, ink=ink, wordmark=wordmark)
        (output_dir / filename).write_text(svg, encoding="utf-8")
        print(f"Rendered {filename} at weight {weight}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--weight", type=int, default=DEFAULT_WEIGHT,
                        help="Comfortaa weight, 300–700 (default: %(default)s)")
    parser.add_argument("--output-dir", type=Path, default=ASSETS,
                        help="Where to write the SVGs (default: assets directory)")
    args = parser.parse_args()
    if not 300 <= args.weight <= 700:
        parser.error("--weight must be between 300 and 700")
    render(args.weight, args.output_dir)


if __name__ == "__main__":
    main()
