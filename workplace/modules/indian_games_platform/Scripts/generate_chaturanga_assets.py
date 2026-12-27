from pathlib import Path

from PIL import Image, ImageDraw


SCALE = 3
SIZE = 512
ASSET_ROOT = Path(__file__).resolve().parents[1] / "App" / "Assets.xcassets"

PALETTES = {
    ("Gold", "Light"): ("#A56E0A", "#4F3306", "#FFF0C5", "#D79C2C"),
    ("Sapphire", "Light"): ("#285D9F", "#102D55", "#E4F0FF", "#4D83C4"),
    ("Gold", "Dark"): ("#F3C45A", "#FFF2C4", "#62450D", "#D69A27"),
    ("Sapphire", "Dark"): ("#8CBDF6", "#E4F0FF", "#18365C", "#5D91CC"),
}


def scaled_box(box):
    return tuple(round(value * SCALE) for value in box)


def draw_badge(draw, palette):
    primary, outline, engraving, middle = palette
    draw.ellipse(scaled_box((38, 38, 474, 474)), fill=outline)
    draw.ellipse(scaled_box((53, 53, 459, 459)), fill=primary)
    draw.ellipse(scaled_box((76, 76, 436, 436)), fill=middle, outline=engraving, width=8 * SCALE)
    draw.ellipse(scaled_box((94, 94, 418, 418)), outline=outline, width=7 * SCALE)
    draw.arc(scaled_box((62, 62, 450, 450)), 200, 320, fill=engraving, width=7 * SCALE)


def draw_motif(draw, kind, palette):
    _, outline, engraving, _ = palette
    fill = engraving
    stroke = outline

    def polygon(points):
        draw.polygon([(round(x * SCALE), round(y * SCALE)) for x, y in points], fill=fill)
        draw.line([(round(x * SCALE), round(y * SCALE)) for x, y in points + [points[0]]], fill=stroke, width=7 * SCALE, joint="curve")

    def ellipse(box, outline_width=7):
        draw.ellipse(scaled_box(box), fill=fill, outline=stroke, width=outline_width * SCALE)

    def line(points, width=12):
        draw.line([(round(x * SCALE), round(y * SCALE)) for x, y in points], fill=fill, width=width * SCALE, joint="curve")

    if kind == "Padati":
        ellipse((225, 146, 287, 208))
        polygon([(220, 218), (292, 218), (300, 272), (324, 302), (188, 302), (212, 272)])
        draw.rounded_rectangle(scaled_box((178, 300, 334, 330)), radius=12 * SCALE, fill=fill, outline=stroke, width=7 * SCALE)
        draw.rounded_rectangle(scaled_box((164, 330, 348, 360)), radius=14 * SCALE, fill=fill, outline=stroke, width=7 * SCALE)
    elif kind == "Raja":
        polygon([(183, 270), (183, 215), (218, 243), (232, 183), (256, 224), (280, 183), (294, 243), (329, 215), (329, 270)])
        draw.rounded_rectangle(scaled_box((190, 270, 322, 304)), radius=8 * SCALE, fill=fill, outline=stroke, width=7 * SCALE)
        draw.rounded_rectangle(scaled_box((202, 304, 310, 329)), radius=8 * SCALE, fill=fill, outline=stroke, width=7 * SCALE)
        draw.rounded_rectangle(scaled_box((178, 329, 334, 360)), radius=12 * SCALE, fill=fill, outline=stroke, width=7 * SCALE)
        draw.line(scaled_box((256, 118, 256, 180)), fill=fill, width=12 * SCALE)
        draw.line(scaled_box((228, 145, 284, 145)), fill=fill, width=12 * SCALE)
    elif kind == "Mantri":
        for points in (
            [(256, 145), (286, 224), (256, 250), (226, 224)],
            [(367, 256), (288, 286), (262, 256), (288, 226)],
            [(256, 367), (226, 288), (256, 262), (286, 288)],
            [(145, 256), (224, 226), (250, 256), (224, 286)],
        ):
            polygon(points)
        ellipse((225, 225, 287, 287))
        line([(256, 130), (256, 105)], 9)
        line([(382, 256), (407, 256)], 9)
        line([(256, 382), (256, 407)], 9)
        line([(130, 256), (105, 256)], 9)
    elif kind == "Gaja":
        ellipse((168, 206, 344, 332))
        polygon([(188, 236), (143, 200), (150, 282), (184, 310)])
        polygon([(324, 236), (369, 200), (362, 282), (328, 310)])
        line([(256, 285), (256, 324), (241, 343), (259, 355)], 19)
        ellipse((205, 244, 221, 260), 3)
        ellipse((291, 244, 307, 260), 3)
    elif kind == "Ashva":
        polygon([(185, 348), (196, 298), (214, 267), (202, 225), (218, 181), (249, 149), (266, 181), (302, 162), (327, 184), (305, 211), (326, 239), (308, 270), (291, 295), (298, 348)])
        polygon([(214, 185), (207, 142), (239, 177)])
        polygon([(266, 177), (291, 134), (292, 184)])
        line([(230, 219), (246, 219)], 9)
        line([(233, 272), (264, 285), (286, 278)], 8)
    elif kind == "Ratha":
        polygon([(190, 204), (222, 204), (222, 177), (250, 177), (250, 204), (278, 204), (278, 177), (306, 177), (306, 204), (338, 204), (338, 312), (174, 312)])
        draw.rounded_rectangle(scaled_box((164, 306, 348, 334)), radius=8 * SCALE, fill=fill, outline=stroke, width=7 * SCALE)
        ellipse((182, 321, 232, 371))
        ellipse((280, 321, 330, 371))
        draw.line(scaled_box((256, 222, 256, 286)), fill=stroke, width=8 * SCALE)
        draw.line(scaled_box((221, 254, 291, 254)), fill=stroke, width=8 * SCALE)


def render_piece(kind, side, appearance):
    palette = PALETTES[(side, appearance)]
    image = Image.new("RGBA", (SIZE * SCALE, SIZE * SCALE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw_badge(draw, palette)
    draw_motif(draw, kind, palette)
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def main():
    for kind in ("Ashva", "Gaja", "Mantri", "Padati", "Raja", "Ratha"):
        for side in ("Gold", "Sapphire"):
            image_set = ASSET_ROOT / f"InGame_Chaturanga_{kind}_{side}.imageset"
            render_piece(kind, side, "Light").save(image_set / f"InGame_Chaturanga_{kind}_{side}.png")
            render_piece(kind, side, "Dark").save(image_set / f"InGame_Chaturanga_{kind}_{side}_Dark.png")


if __name__ == "__main__":
    main()