extends RefCounted
# Original code-authored sprites. No external assets. Native art grid: 180 x 320.
# Palette: deep outlines, cool foliage, warm soil, ivory rabbit, coral ears.
const COLORS := {
	"o": Color("273d35"), "w": Color("fff3d6"), "s": Color("cbbb9d"),
	"p": Color("df9290"), "g": Color("42734a"), "l": Color("75a34d"),
	"d": Color("315640"), "h": Color("a5bd62"), "b": Color("8a533c"),
	"t": Color("bf8651"), "y": Color("edc77b"), "r": Color("d9793f")
}

static func sprite(rows: Array[String], width: int, height: int) -> Texture2D:
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	for y in range(rows.size()):
		assert(rows[y].length() <= width and y < height)
		for x in range(rows[y].length()):
			var key := rows[y][x]
			if COLORS.has(key):
				image.set_pixel(x, y, COLORS[key])
	return ImageTexture.create_from_image(image)

static func rabbit(airborne: bool, blink: bool = false) -> Texture2D:
	var rows: Array[String] = [
		"........................", ".....ooo......ooo.......",
		"....owwwo....owwwo......", "....owpwo....owpwo......",
		"....owpwo....owpwo......", "....owpwo....owpwo......",
		"....owpwo....owpwo......", "....owwwo....owwwo......",
		".....owwooooowwo........", ".....owwwwwwwwwo........",
		"....owwwwwwwwwwwo.......", "...owwwwwwwwwwwwwo......",
		"...owwowwwwwwowwwo......", "...owwowwwwwwowwwo......",
		"...owwpwwppwwpwwwo......", "....owwwwwwwwwwwo.......",
		"....oswwwwwwwwwso.......", "...oswwwwwwwwwwwso......",
		"..oswwwwwwwwwwwwwso.....", "..oswwwwwwwwwwwwwso.....",
		"..oswwwwwwwwwwwwwso.....", "..oswwwwwwwwwwwwwso.....",
		"..oswwwwwwwwwwwwwso.....", "...oswwwwwwwwwwwso......",
		"....osswwwwwwwsso.......", ".....ooswwwwwsoo........",
		".......oowwwoo..........", "........owwwo...........",
		".........ooo............", "........................",
		"........................", "........................"
	]
	if blink:
		rows[12] = "...owwwwwwwwwwwwwo......"
		rows[13] = "...owooowwwwooowwo......"
	if airborne:
		rows[19] = ".ooswwwwwwwwwwwwwsoo...."
		rows[20] = "oswswwwwwwwwwwwwwswso..."
		rows[21] = "oosswwwwwwwwwwwwwssoo..."
	return sprite(rows, 24, 32)

static func tree() -> Texture2D:
	return sprite([
		".........oooooo.........", "......oooddddddooo......",
		"....ooddggggggggddoo....", "...odggggllllggggggdo...",
		"..odgggllllhllllggggdo..", "..odggllhhhllllllgggdo..",
		".odgglllhlhllllllllgdo..", ".odgglllllllgglllllgdo..",
		"odggllllllgggggllllggdo.", "odgggllllggggggggllggdo.",
		"odggggllgggggggggggggdo.", "odgggggggggggggggggggdo.",
		".odgggggggggggggggggdo..", ".oddgggggggggggggggddo..",
		"..oddgggggggggggggddo...", "...ooddddgggggddddoo....",
		".....ooodddddddooo......", "........oobboo..........",
		".........obbo...........", ".........obto...........",
		".........obbo...........", "........oobb oo........."
	], 24, 24)

static func log_texture() -> Texture2D:
	var image := Image.create(80, 12, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	for y in range(12):
		for x in range(80):
			if (x < 2 or x > 77) and (y < 2 or y > 9):
				continue
			var color: Color = COLORS.o
			if y > 0 and y < 11 and x > 0 and x < 79:
				color = COLORS.b
				if y in [2, 3]: color = COLORS.t
				if y == 7 and x % 23 < 16: color = COLORS.o
				if x < 7 or x > 72:
					color = COLORS.y if y > 2 and y < 9 else COLORS.t
					if x in [3, 76] and y in [4, 5, 6, 7]: color = COLORS.b
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)
