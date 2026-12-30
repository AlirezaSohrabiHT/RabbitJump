extends Node2D
const Art = preload("res://pixel_art.gd")
var game: Node2D
var rabbits: Array[Texture2D] = [Art.rabbit(false), Art.rabbit(false, true), Art.rabbit(true)]
var tree: Texture2D = Art.tree()
var log_sprite: Texture2D = Art.log_texture()
var apple: Texture2D = Art.sprite([
	"...gg...", "...og...", ".rroorr.", "rrrrrrrr",
	"ryrrrrrr", "rrrrrrro", ".rrrrro.", "..oooo.."
], 8, 8)

func _draw() -> void:
	var top := -position.y
	var full_height := float(get_viewport_rect().size.y)
	draw_rect(Rect2(0, top, 180, full_height), Color("557d45"))
	draw_rect(Rect2(39, top, 102, full_height), Color("374f39"))
	draw_rect(Rect2(43, top, 94, full_height), Color("a79761"))
	draw_rect(Rect2(47, top, 86, full_height), Color("d0ba80"))
	var scroll := int(game.distance / 3.0)
	for i in range(ceili(full_height / 19.0) + 4):
		var y := posmod(i * 19 + scroll, int(full_height) + 76) - 38 + int(top)
		var x := 50 + (i * 37) % 76
		draw_rect(Rect2(x, y, 3, 1), Color("b69b65"))
		draw_rect(Rect2(x + 2, y + 6, 1, 1), Color("e4ce93"))
	for i in range(ceili(full_height / 33.0) + 4):
		var y := posmod(i * 33 + scroll, int(full_height) + 132) - 66 + int(top)
		for side in range(2):
			var x := (7 if side == 0 else 149) + (i * 5 + side * 3) % 7 - 3
			draw_texture(tree, Vector2(x, y))
			# Decorative fruit shares the tree's scroll coordinate, never the lane.
			draw_texture(apple, Vector2(x + 2, y + 24))
			if i % 2 == 0:
				draw_texture(apple, Vector2(x + 21, y + 21))
			draw_rect(Rect2(x + 15, y + 27, 1, 4), Color("315640"))
			draw_rect(Rect2(x + 13, y + 27, 5, 1), Color("edc77b"))
			draw_rect(Rect2(x + 15, y + 25, 1, 5), Color("edc77b"))
			draw_rect(Rect2(x + 15, y + 27, 1, 1), Color("d9793f"))
	# The guide marks when a log center is near a well-timed takeoff.
	if game.screen == game.Screen.PLAYING and game.cleared < 3:
		var guide_y := int((game.RABBIT.y - game.current_speed() * game.JUMP_SPEED / game.GRAVITY) / 3.0)
		for x in range(49, 132, 6):
			draw_rect(Rect2(x, guide_y, 3, 1), Color("fff3d6"))
	for obstacle in game.obstacles:
		if obstacle.rect.get_center().y <= game.RABBIT.y:
			draw_log(obstacle.rect)
	if game.height <= game.LOG_HEIGHT:
		draw_rabbit()
	for obstacle in game.obstacles:
		if obstacle.rect.get_center().y > game.RABBIT.y:
			draw_log(obstacle.rect)
	if game.height > game.LOG_HEIGHT:
		draw_rabbit()
	if game.dust > 0.0:
		var spread := int((1.0 - game.dust / 0.28) * 13)
		for side in [-1, 1]:
			for i in range(3):
				draw_rect(Rect2(90 + side * (8 + spread + i * 2), 239 - i * 3, 2, 2), Color("fff3d6"))
	if game.celebrate > 0.0:
		for i in range(8):
			var offset := Vector2((i % 4) * 9 - 14, -int((1.0 - game.celebrate / 0.45) * 18) - (i / 4) * 9)
			draw_rect(Rect2(Vector2(90, 205) + offset, Vector2(2, 2)), Color("edc77b"))

func draw_log(rect: Rect2) -> void:
	var position := (rect.position / 3.0).floor()
	draw_rect(Rect2(position + Vector2(0, 3), Vector2(80, 12)), Color("a79761"))
	draw_texture(log_sprite, position)

func draw_rabbit() -> void:
	var ground: Vector2 = (game.RABBIT / 3.0).floor()
	var shadow_width := 20 if game.height < 30 else 9
	draw_rect(Rect2(ground + Vector2(-shadow_width / 2, -2), Vector2(shadow_width, 8)), Color("a79761"))
	var frame := 2 if game.height > 0 else (1 if fmod(game.art_time, 3.5) > 3.25 else 0)
	var bob := 1 if frame == 0 and fmod(game.art_time, 1.2) > 0.6 else 0
	var position: Vector2 = ground + Vector2(-12, -int(game.height * 0.26) - 23 + bob + (2 if game.touchdown > 0 else 0))
	draw_texture(rabbits[frame], position.floor())
