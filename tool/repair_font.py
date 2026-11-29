# /// script
# requires-python = ">=3.11"
# dependencies = ["fonttools==4.69.1", "skia-pathops==0.9.2"]
# ///
"""Rebuild the repaired outlines from the SVGs and published 1.0.10 font.

Get the immutable input from https://pub.dev/api/archives/enefty_icons-1.0.10.tar.gz
and run `uv run tool/repair_font.py /path/to/enefty_icons-1.0.10.tar.gz` at the
package root. Add --check to compare against the committed font. To regenerate
the Flutter test's independent reference with librsvg, use --reference instead.
"""

import argparse
import hashlib
import io
import subprocess
import tarfile
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile

import pathops
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables.DefaultTable import DefaultTable

FONT = Path("lib/assets/fonts/icons/EneftyIcons.ttf")
FIXTURES = Path("test/fixtures")
ARCHIVE_SHA256 = "83f578dcfce794ca808b14a02692459f62e42b3e62b77756d4921ea602b9e11c"
SVG = "{http://www.w3.org/2000/svg}"


def source_shapes():
    names = (FIXTURES / "repaired_glyphs.txt").read_text().splitlines()
    with ZipFile("EneftyIcons.zip") as flattened, ZipFile("all-iconset.zip") as original:
        files = {Path(path).stem.lower(): path for path in flattened.namelist()}
        for name in names:
            if name in files:
                svg = flattened.read(files[name])
            else:
                stem, style = name.rsplit("_", 1)
                stem = stem.replace("_", "-")
                svg = original.read(f"all-iconset/{stem}/{stem}_{style}.svg")
            yield name, ET.fromstring(svg)


def source_ink(svg):
    # These source glyphs are flat paths. SVG composites separate elements in
    # order, with white used as a cutout in the monochrome font.
    ink = pathops.Path()
    for element in svg:
        if element.tag != SVG + "path" or "stroke" in element.attrib or "transform" in element.attrib:
            raise ValueError("Expected a flattened SVG path")
        path = pathops.Path()
        if element.get("fill-rule") == "evenodd":
            path.fillType = pathops.FillType.EVEN_ODD
        parse_path(element.attrib["d"], path.getPen())
        fill = element.attrib["fill"]
        if fill == "#101010":
            operation = pathops.PathOp.UNION
        elif fill in {"#fff", "white"}:
            operation = pathops.PathOp.DIFFERENCE
        else:
            raise ValueError(f"Unexpected monochrome fill {fill}")
        ink = pathops.op(ink, path, operation)
    return ink


def repair(original):
    font = TTFont(io.BytesIO(original), recalcBBoxes=False, recalcTimestamp=False)
    outlines = font["glyf"]
    for name, svg in source_shapes():
        ink = source_ink(svg)
        left, top, _, height = map(float, svg.attrib["viewBox"].split())
        scale = font["head"].unitsPerEm / height
        # The published font uses the full SVG viewBox as its em square and
        # places the SVG top edge at its ascent. SVG y increases downward.
        ink = ink.transform(
            scale, 0, 0, -scale, -left * scale, font["hhea"].ascent + top * scale,
        )
        ink.simplify(clockwise=True)
        pen = TTGlyphPen(None)
        ink.draw(Cu2QuPen(pen, max_err=0.5))
        glyph = pen.glyph()
        # Fontello includes the origin in glyph bounds and sets the side
        # bearing to zero. A non-drawing point keeps that origin when a font
        # subsetter recomputes the bounds.
        glyph.coordinates.append((0, 0))
        glyph.flags.append(1)
        glyph.endPtsOfContours.append(len(glyph.coordinates) - 1)
        glyph.numberOfContours += 1
        glyph.recalcBounds(outlines)
        outlines[name] = glyph

    # Pass through all unrelated tables as their original bytes, including
    # PostScript glyph names. Saving the SFNT updates directory checksums.
    result = TTFont(io.BytesIO(original), recalcBBoxes=False, recalcTimestamp=False)
    for tag in ("glyf", "loca"):
        table = DefaultTable(tag)
        table.data = font.getTableData(tag)
        result[tag] = table
    output = io.BytesIO()
    result.save(output, reorderTables=False)
    return output.getvalue()


def write_reference():
    # Render the source through an independent SVG engine on a white backdrop.
    # The Flutter test paints with the same em size in each cell.
    shapes = list(source_shapes())
    size, columns = 192, 8
    rows = (len(shapes) + columns - 1) // columns
    ET.register_namespace("", SVG[1:-1])
    atlas = ET.Element(SVG + "svg", width=str(columns * size), height=str(rows * size))
    for index, (_, svg) in enumerate(shapes):
        _, _, width, height = map(float, svg.attrib["viewBox"].split())
        svg.set("width", str(160 * width / height))
        svg.set("height", "160")
        svg.set("x", str((index % columns) * size))
        svg.set("y", str((index // columns) * size))
        atlas.append(svg)
    png = subprocess.run(
        ["rsvg-convert", "--background-color=white"],
        input=ET.tostring(atlas), capture_output=True, check=True,
    ).stdout
    (FIXTURES / "source_shapes.png").write_bytes(png)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", nargs="?", type=Path)
    options = parser.add_mutually_exclusive_group()
    options.add_argument("--check", action="store_true")
    options.add_argument("--reference", action="store_true")
    args = parser.parse_args()
    if args.reference:
        write_reference()
        return
    if not args.archive or hashlib.sha256(args.archive.read_bytes()).hexdigest() != ARCHIVE_SHA256:
        parser.error("Supply the published enefty_icons-1.0.10.tar.gz archive")
    with tarfile.open(args.archive, "r:gz") as archive:
        rebuilt = repair(archive.extractfile(FONT.as_posix()).read())
    if args.check:
        if rebuilt != FONT.read_bytes():
            raise SystemExit("The committed font differs from the source rebuild.")
    else:
        FONT.write_bytes(rebuilt)


if __name__ == "__main__":
    main()
