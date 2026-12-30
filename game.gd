extends Node2D

# Screen coordinates: +X is right, +Y is down. Height is NOT screen Y.
const RABBIT := Vector2(270, 710)
const GRAVITY := 1400.0
const JUMP_SPEED := 560.0
const LOG_HEIGHT := 24.0
var height := 0.0
var jump_velocity := 0.0
var obstacles: Array[Dictionary] = []
var spawn_in := 1.0
var score := 0
var best := 0
var dead := false
var started := false
var distance := 0.0
# A state decides which screen is visible and whether physics may advance.
enum Screen { MENU, HELP, PLAYING, PAUSED, OVER }
const INK := Color("234537")
const CREAM := Color("fff7e5")
const GREEN := Color("24563f")
const ORANGE := Color("ae481c")
var screen := Screen.MENU
var ui: Control
var score_label: Label
var best_label: Label
var hint_label: Label
var card: Panel
var heading: Label
var description: Label
var primary: Button
var secondary: Button
var pause_button: Button
var font := SystemFont.new()
var world: Node2D
var art_time := 0.0
var dust := 0.0
var celebrate := 0.0
var music: AudioStreamPlayer
var jump_sound: AudioStreamPlayer
var music_enabled := true
var sound_enabled := true
var app_focused := true
var music_button: Button
var sound_button: Button
const Save = preload("res://save_data.gd")
var save_path := "user://progress.json"
var save_locked := false
var cleared := 0
var perfect_timer := 0.0
var touchdown := 0.0
var speed := 240.0

func persist() -> void:
	if save_locked:
		return
	if Save.save_data(save_path, {"version": 1, "best": best, "music": music_enabled, "sound": sound_enabled}) != OK:
		hint_label.text = "ذخیره نشد؛ فضای دستگاه را بررسی کن"

func current_speed() -> float:
	return speed

func jump_or_retry() -> void:
	if screen == Screen.OVER:
		reset()
	jump()


func build_audio() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	music = AudioStreamPlayer.new()
	# ResourceLoader resolves imported audio inside APK/PCK exports.
	var loop := load("res://audio/woodland.wav") as AudioStreamWAV
	assert(loop != null, "Missing background audio")
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_begin = 0
	loop.loop_end = loop.data.size() / 2
	music.stream = loop
	music.bus = "Music"
	music.volume_db = -12.0
	add_child(music)
	jump_sound = AudioStreamPlayer.new()
	jump_sound.stream = load("res://audio/jump.wav")
	assert(jump_sound.stream != null, "Missing jump audio")
	jump_sound.bus = "SFX"
	jump_sound.volume_db = -5.0
	add_child(jump_sound)
	music.play()

func update_audio() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), not music_enabled)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), not sound_enabled)
	music.stream_paused = not app_focused or screen == Screen.PAUSED
	jump_sound.stream_paused = not app_focused or screen == Screen.PAUSED
	music_button.text = "موسیقی: " + ("روشن" if music_enabled else "خاموش")
	sound_button.text = "صدا: " + ("روشن" if sound_enabled else "خاموش")


var art_viewport: SubViewport
var art_view: TextureRect
var hud_panel: Panel
var footer_rect := Rect2(35, 864, 470, 68)

func fit_screen() -> void:
	var visible := get_viewport_rect().size
	var extra := maxf(0.0, visible.y - 960.0)
	position = Vector2((visible.x - 540.0) / 2.0, floorf(extra / 2.0))
	art_viewport.size = Vector2i(180, ceili(visible.y / 3.0))
	world.position.y = floorf(extra / 6.0)
	art_view.position.y = -position.y
	art_view.size = Vector2(540, art_viewport.size.y * 3)
	# UI uses screen edges, independent of the centered gameplay origin.
	var top := 24.0 - position.y
	var bottom := visible.y - position.y - 28.0
	if OS.has_feature("android"):
		var safe := DisplayServer.get_display_safe_area()
		var pixels := DisplayServer.window_get_size()
		if safe.size.y > 0 and pixels.y > 0:
			var ratio := visible.y / float(pixels.y)
			top += maxf(0.0, float(safe.position.y)) * ratio
			bottom -= maxf(0.0, float(pixels.y - safe.end.y)) * ratio
	hud_panel.position.y = top
	var group_height := card.size.y + 16.0 + music_button.size.y
	card.position.y = maxf(top + hud_panel.size.y + 24.0, (top + bottom - group_height) / 2.0)
	music_button.position.y = card.position.y + card.size.y + 16.0
	sound_button.position.y = music_button.position.y
	footer_rect.position.y = bottom - footer_rect.size.y
	hint_label.position.y = footer_rect.position.y
	world.queue_redraw()
	queue_redraw()

func build_pixel_world() -> void:
	# Render art at 180x320, enlarge exactly 3x; UI stays 540x960 for Persian.
	var viewport := SubViewport.new()
	art_viewport = viewport
	viewport.size = Vector2i(180, 320)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(viewport)
	world = preload("res://pixel_world.gd").new()
	world.game = self
	viewport.add_child(world)
	var view := TextureRect.new()
	art_view = view
	view.texture = viewport.get_texture()
	view.size = Vector2(540, 960)
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.z_index = -1
	add_child(view)

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("91b786"))
	# Use installed fonts, with platform fallback; no downloaded font dependency.
	font.font_names = PackedStringArray(["Tahoma", "Noto Sans Arabic", "sans-serif"])
	# Tests must never overwrite the player's actual progress.
	save_locked = not OS.get_cmdline_user_args().is_empty()
	var saved := Save.load_data(save_path)
	if not saved.is_empty():
		best = int(saved.best)
		music_enabled = saved.music
		sound_enabled = saved.sound
	build_pixel_world()
	build_audio()
	build_ui()
	get_viewport().size_changed.connect(fit_screen)
	fit_screen()
	show_screen(Screen.MENU)
	if "--self-test" in OS.get_cmdline_user_args():
		self_test()
	elif "--ui-test" in OS.get_cmdline_user_args():
		ui_test()
	elif "--audio-test" in OS.get_cmdline_user_args():
		audio_test()

func panel_style(color: Color, _radius: int = 24) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	# Square, outlined controls match the art without pixelating Persian lettering.
	style.set_corner_radius_all(0)
	if color.a > 0.0:
		style.set_border_width_all(3)
		style.border_color = INK
		style.shadow_color = Color("182f2a")
		style.shadow_size = 0
		style.shadow_offset = Vector2(0, 5)
	return style

func ui_label(parent: Control, rect: Rect2, size: int) -> Label:
	var node := Label.new()
	node.position = rect.position
	node.size = rect.size
	node.text_direction = Control.TEXT_DIRECTION_RTL
	node.language = "fa"
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_override("font", font)
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", INK)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node

func ui_button(parent: Control, rect: Rect2, accent: bool, action: Callable) -> Button:
	var node := Button.new()
	node.position = rect.position
	node.size = rect.size
	node.text_direction = Control.TEXT_DIRECTION_RTL
	node.language = "fa"
	node.add_theme_font_override("font", font)
	node.add_theme_font_size_override("font_size", 25)
	var fill := ORANGE if accent else GREEN
	for state in ["normal", "hover", "pressed"]:
		var color := fill
		if state == "hover":
			color = fill.lightened(0.08)
		elif state == "pressed":
			color = fill.darkened(0.15)
		node.add_theme_stylebox_override(state, panel_style(color, 18))
		var text_state := "font_color" if state == "normal" else "font_%s_color" % state
		node.add_theme_color_override(text_state, CREAM)
	node.add_theme_color_override("font_focus_color", CREAM)
	var focus := panel_style(Color.TRANSPARENT, 18)
	focus.set_border_width_all(3)
	focus.border_color = Color("ffd66d")
	node.add_theme_stylebox_override("focus", focus)
	node.pressed.connect(action)
	parent.add_child(node)
	return node

func build_ui() -> void:
	ui = Control.new()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	var hud := Panel.new()
	hud_panel = hud
	hud.position = Vector2(20, 24)
	hud.size = Vector2(500, 94)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_theme_stylebox_override("panel", panel_style(CREAM))
	ui.add_child(hud)
	score_label = ui_label(hud, Rect2(300, 10, 180, 39), 25)
	best_label = ui_label(hud, Rect2(270, 49, 210, 30), 18)
	pause_button = ui_button(hud, Rect2(14, 17, 110, 60), false, func() -> void: show_screen(Screen.PAUSED))
	pause_button.text = "مکث"
	hint_label = ui_label(ui, Rect2(35, 864, 470, 68), 22)
	card = Panel.new()
	card.position = Vector2(40, 200)
	card.size = Vector2(460, 420)
	card.add_theme_stylebox_override("panel", panel_style(CREAM, 30))
	ui.add_child(card)
	heading = ui_label(card, Rect2(15, 25, 430, 62), 37)
	description = ui_label(card, Rect2(30, 101, 400, 115), 22)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primary = ui_button(card, Rect2(40, 238, 380, 66), true, primary_action)
	secondary = ui_button(card, Rect2(40, 322, 380, 64), false, secondary_action)
	music_button = ui_button(ui, Rect2(280, 770, 225, 62), false, func() -> void:
		music_enabled = not music_enabled
		update_audio()
		persist())
	sound_button = ui_button(ui, Rect2(35, 770, 225, 62), false, func() -> void:
		sound_enabled = not sound_enabled
		update_audio()
		persist())
	music_button.add_theme_font_size_override("font_size", 22)
	sound_button.add_theme_font_size_override("font_size", 22)

func fa_number(value: int) -> String:
	var result := str(value)
	for digit in range(10):
		result = result.replace(str(digit), "۰۱۲۳۴۵۶۷۸۹"[digit])
	return result

func refresh_score() -> void:
	score_label.text = "امتیاز: " + fa_number(score)
	best_label.text = "بهترین: " + fa_number(best)

func show_screen(next: Screen) -> void:
	screen = next
	music_button.visible = screen != Screen.PLAYING
	sound_button.visible = screen != Screen.PLAYING
	update_audio()
	refresh_score()
	card.visible = screen != Screen.PLAYING
	pause_button.visible = screen == Screen.PLAYING
	hint_label.text = "برای پریدن، صفحه را لمس کن" if screen == Screen.PLAYING else "یک پرش کوچک، یک ماجراجویی بزرگ"
	match screen:
		Screen.MENU:
			heading.text = "گوش‌دراز"
			description.text = "پرش جنگلی · ساختهٔ بازیجو\nبهترین امتیاز: " + fa_number(best)
			primary.text = "شروع بازی"
			secondary.text = "راهنما"
		Screen.HELP:
			heading.text = "چطور بازی کنم؟"
			description.text = "نزدیک خط راهنما بپر.\nپرش دقیق: دو امتیاز!\nلمس، کلیک یا کلید فاصله"
			primary.text = "شروع بازی"
			secondary.text = "منوی اصلی"
		Screen.PAUSED:
			heading.text = "کمی استراحت!"
			description.text = "بازی متوقف شده است.\nبرای ادامه آماده‌ای؟"
			primary.text = "ادامه بازی"
			secondary.text = "منوی اصلی"
		Screen.OVER:
			heading.text = "دوباره بپر!"
			description.text = "امتیاز تو: " + fa_number(score) + "\nبهترین امتیاز: " + fa_number(best)
			primary.text = "دوباره بازی کن"
			secondary.text = "منوی اصلی"
	if card.visible:
		primary.grab_focus()
	else:
		# Space must jump, not activate a previously focused UI button.
		var focused := get_viewport().gui_get_focus_owner()
		if focused:
			focused.release_focus()
	queue_redraw()

func primary_action() -> void:
	if screen == Screen.PAUSED:
		show_screen(Screen.PLAYING)
	else:
		reset()

func secondary_action() -> void:
	if screen == Screen.MENU:
		show_screen(Screen.HELP)
	else:
		reset()
		show_screen(Screen.MENU)

func _notification(what: int) -> void:
	if not is_instance_valid(music_button):
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		app_focused = false
		if screen == Screen.PLAYING:
			show_screen(Screen.PAUSED)
		update_audio()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		app_focused = true
		update_audio()

func reset() -> void:
	height = 0.0
	jump_velocity = 0.0
	obstacles.clear()
	spawn_in = 1.0
	score = 0
	dead = false
	started = false
	distance = 0.0
	dust = 0.0
	celebrate = 0.0
	perfect_timer = 0.0
	touchdown = 0.0
	cleared = 0
	speed = 240.0
	show_screen(Screen.PLAYING)

func jump() -> void:
	if screen == Screen.PLAYING and not dead and height <= 0.0:
		started = true
		jump_velocity = JUMP_SPEED
		for obstacle in obstacles:
			var time_to_center: float = (RABBIT.y - obstacle.rect.get_center().y) / current_speed()
			if absf(time_to_center - JUMP_SPEED / GRAVITY) <= 0.075:
				obstacle["perfect"] = true
		if sound_enabled:
			jump_sound.play()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if screen == Screen.PLAYING:
				show_screen(Screen.PAUSED)
			elif screen == Screen.PAUSED:
				show_screen(Screen.PLAYING)
			else:
				show_screen(Screen.MENU)
		elif event.keycode in [KEY_SPACE, KEY_UP, KEY_ENTER]:
			jump_or_retry()
	elif event is InputEventScreenTouch and event.pressed:
		jump_or_retry()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		jump_or_retry()

func rabbit_rect() -> Rect2:
	# Ground footprint stays fixed even when the rabbit is airborne.
	return Rect2(RABBIT - Vector2(18, 19), Vector2(36, 38))

func _physics_process(delta: float) -> void:
	if screen != Screen.PAUSED and screen != Screen.OVER:
		art_time += delta
	if screen == Screen.PLAYING:
		dust = maxf(0.0, dust - delta)
		celebrate = maxf(0.0, celebrate - delta)
		perfect_timer = maxf(0.0, perfect_timer - delta)
		touchdown = maxf(0.0, touchdown - delta)
		if not dead and started:
			tick(delta)
	world.queue_redraw()
	queue_redraw()

func tick(delta: float) -> void:
	# Ease acceleration: a score never abruptly changes an approaching log.
	speed = move_toward(speed, minf(240.0 + cleared * 5.0, 390.0), 12.0 * delta)
	distance += speed * delta
	# Height rises then falls; screen position is only changed when drawing.
	if height > 0.0 or jump_velocity > 0.0:
		jump_velocity -= GRAVITY * delta
		height = maxf(0.0, height + jump_velocity * delta)
		if height == 0.0:
			jump_velocity = 0.0
			dust = 0.28
			touchdown = 0.10
	spawn_in -= delta
	if spawn_in <= 0.0:
		obstacles.append({"rect": Rect2(151, -45, 238, 36), "passed": false})
		# ponytail: one lane, single logs; revisit spacing before adding groups.
		spawn_in = 2.3 if cleared < 3 else randf_range(1.65, 2.15)
	for obstacle in obstacles:
		var rect: Rect2 = obstacle.rect
		# Move the world toward the rabbit instead of moving a Camera2D.
		rect.position.y += speed * delta
		obstacle.rect = rect
		if rabbit_rect().intersects(rect) and height < LOG_HEIGHT:
			dead = true
			best = maxi(best, score)
			show_screen(Screen.OVER)
			persist()
			return
		# Count only after the whole log has passed the footprint.
		if not obstacle.passed and rect.position.y > rabbit_rect().end.y:
			obstacle.passed = true
			cleared += 1
			var perfect: bool = obstacle.get("perfect", false)
			score += 2 if perfect else 1
			if perfect:
				perfect_timer = 0.8
			celebrate = 0.45
			best = maxi(best, score)
			refresh_score()
			persist()
	obstacles = obstacles.filter(func(o: Dictionary) -> bool: return o.rect.position.y < 1030)

func box(rect: Rect2, color: Color, radius: int = 12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)

func _draw() -> void:
	if screen != Screen.PLAYING:
		draw_rect(Rect2(Vector2(-position.x, -position.y), get_viewport_rect().size), Color(0.06, 0.16, 0.1, 0.22))
	box(footer_rect, CREAM, 0)
	if screen == Screen.PLAYING:
		if perfect_timer > 0.0:
			hint_label.text = "عالی! دو امتیاز"
		elif cleared < 3:
			hint_label.text = "وقتی کنده به خط رسید، بپر!"
		else:
			hint_label.text = "برای پریدن، صفحه را لمس کن"

func _exit_tree() -> void:
	if is_instance_valid(music):
		music.stop()
	if is_instance_valid(jump_sound):
		jump_sound.stop()

func audio_test() -> void:
	var record := AudioEffectRecord.new()
	AudioServer.add_bus_effect(0, record)
	record.set_recording_active(true)
	await get_tree().create_timer(0.5).timeout
	assert(music.playing and music.get_playback_position() > 0.0, "Music advances")
	reset()
	jump()
	await get_tree().create_timer(0.05).timeout
	assert(jump_sound.playing, "Jump sound starts")
	await get_tree().create_timer(0.4).timeout
	assert(not jump_sound.playing, "Jump sound ends")
	record.set_recording_active(false)
	var recording := record.get_recording()
	assert(recording.data.size() > 0, "Audio mixer captured samples")
	assert(recording.save_to_wav("user://audio-check.wav") == OK)
	print("PASS: music advances, jump starts/ends, mixer recorded: ", ProjectSettings.globalize_path("user://audio-check.wav"))
	music.stop()
	jump_sound.stop()
	await get_tree().create_timer(0.1).timeout
	music.stop()
	jump_sound.stop()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()

# Run with -- --ui-test to capture actual rendered Persian screens.
func ui_test() -> void:
	for target in [Screen.MENU, Screen.HELP, Screen.PLAYING, Screen.PAUSED, Screen.OVER]:
		show_screen(target)
		world.queue_redraw()
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var path := "user://ui-%d.png" % target
		var error := get_viewport().get_texture().get_image().save_png(path)
		assert(error == OK, "UI capture must save")
		print("UI capture: ", ProjectSettings.globalize_path(path))
	reset()
	set_physics_process(false)
	obstacles.append({"rect": Rect2(151, 590, 238, 36), "passed": false})
	jump()
	for frame in range(60):
		tick(1.0 / 60.0)
		dust = maxf(0.0, dust - 1.0 / 60.0)
		celebrate = maxf(0.0, celebrate - 1.0 / 60.0)
		art_time += 1.0 / 60.0
		world.queue_redraw()
		await RenderingServer.frame_post_draw
		if frame in [15, 47, 59]:
			var path := "user://pixel-hop-%d.png" % frame
			assert(get_viewport().get_texture().get_image().save_png(path) == OK)
	assert(not dead and score == 2, "Rendered perfect hop must clear log")
	print("PASS: rendered 60-frame hop and log clearance")
	music.stop()
	jump_sound.stop()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()

func self_test() -> void:
	var test_path := "user://save-roundtrip-test.json"
	var first := {"version": 1, "best": 12, "music": false, "sound": true}
	assert(Save.save_data(test_path, first) == OK)
	first.best = 23
	assert(Save.save_data(test_path, first) == OK)
	assert(Save.load_data(test_path).best == 23, "Save roundtrip")
	var broken := FileAccess.open(test_path, FileAccess.WRITE)
	broken.store_string("broken")
	broken.close()
	assert(Save.load_data(test_path).best == 12, "Backup recovers corruption")
	assert(not Save.valid({"version": 2}), "Unknown save version rejected")
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(test_path + suffix):
			DirAccess.remove_absolute(test_path + suffix)
	assert(screen == Screen.MENU and card.visible, "Boot to menu")
	assert(world.rabbits.size() == 3 and world.rabbits[0].get_size() == Vector2(24, 32), "Pixel frames present")
	assert(fa_number(1029) == "۱۰۲۹", "Persian digits")
	assert(world.apple.get_size() == Vector2(8, 8), "Fruit sprite")
	assert(music.bus == "Music" and jump_sound.bus == "SFX", "Audio bus routing")
	assert(music.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Music loops")
	music_enabled = false
	sound_enabled = false
	update_audio()
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "Music mute")
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "Sound mute")
	music_enabled = true
	sound_enabled = true
	update_audio()
	secondary_action()
	assert(screen == Screen.HELP, "Menu opens help")
	primary_action()
	assert(screen == Screen.PLAYING and not card.visible, "Start opens game")
	jump()
	show_screen(Screen.PAUSED)
	var frozen := distance
	_physics_process(0.1)
	assert(distance == frozen and music.stream_paused, "Pause freezes physics and music")
	primary_action()
	assert(screen == Screen.PLAYING, "Resume works")
	show_screen(Screen.PAUSED)
	secondary_action()
	assert(screen == Screen.MENU and not started, "Return to menu clears round")
	jump()
	assert(not started, "Menu clicks cannot jump")
	reset()
	jump()
	assert(jump_velocity == JUMP_SPEED and started, "Jump starts game")
	tick(0.05)
	assert(height > 0.0, "Jump gains height")
	var before := jump_velocity
	jump()
	assert(jump_velocity == before, "No double jump")
	for i in range(90):
		tick(0.01)
	assert(height == 0.0 and dust > 0.0, "Rabbit lands with dust")
	reset()
	obstacles.append({"rect": Rect2(151, 680, 238, 36), "passed": false})
	height = 80.0
	tick(0.01)
	assert(not dead, "Airborne rabbit clears overlapping log")
	assert(obstacles[0].rect.position.y > 680, "Logs move down")
	reset()
	obstacles.append({"rect": Rect2(151, 680, 238, 36), "passed": false})
	tick(0.01)
	assert(dead, "Ground collision ends game")
	jump_or_retry()
	assert(not dead and started and height == 0 and jump_velocity > 0, "One input retries immediately")
	reset()
	obstacles.append({"rect": Rect2(151, 740, 238, 36), "passed": false})
	tick(0.01)
	tick(0.01)
	assert(score == 1 and celebrate > 0.0, "Passed log scores once with celebration")
	reset()
	obstacles.append({"rect": Rect2(151, 590, 238, 36), "passed": false})
	jump()
	for i in range(90):
		tick(0.01)
	assert(not dead and score == 2, "Timed perfect jump earns two points")
	# Prove the same centered jump remains fair across the speed range.
	for test_speed in [240.0, 315.0, 390.0]:
		reset()
		speed = test_speed
		cleared = int((test_speed - 240.0) / 5.0)
		var center: float = RABBIT.y - test_speed * JUMP_SPEED / GRAVITY
		obstacles.append({"rect": Rect2(151, center - 18, 238, 36), "passed": false})
		var tap := InputEventScreenTouch.new()
		tap.pressed = true
		_unhandled_input(tap)
		for step in range(120):
			tick(1.0 / 120.0)
		assert(not dead and score == 2, "Touch perfect jump must clear at every speed")
	reset()
	assert(not dead and not started and obstacles.is_empty(), "Restart clears round")
	print("PASS: menu, help, start, pause freeze, resume, return, Persian digits; jump, landing, no double jump, motion, clearance, collision, scoring, restart")
	music.stop()
	jump_sound.stop()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()
