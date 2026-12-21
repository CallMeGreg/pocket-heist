extends Control

const Book := preload("res://game/catalog.gd")
const Game := preload("res://game/heist.gd")
const Profile := preload("res://game/profile.gd")
const Board := preload("res://game/board.gd")
const Interface := preload("res://game/interface.gd")
const Sound := preload("res://game/sound.gd")
const MOUSE := -1

class Gesture:
	var button := ""
	var start: Vector2
	var last: Vector2
	var handled := false
	var swipe := false

var profile := Profile.new()
var board := Board.new()
var ui := Interface.new()
var sound := Sound.new()
var focused := true
var history: Array[String] = []
var pointers: Dictionary[int, Gesture] = {}
var last_mouse := Vector2.INF
var swept_at := Vector2.INF
var swept_time := -1000
var next_save := 0.0
var last_level := 0


func _ready() -> void:
	profile.load_save()
	add_child(sound)
	sound.setup(profile)
	for layer in [board, ui]:
		layer.profile = profile
		add_child(layer)
	resized.connect(_resize)
	_resize()
	get_tree().auto_accept_quit = false


func _resize() -> void:
	var inset := Vector2.ZERO
	var home := 0.0
	if OS.has_feature("mobile"):
		var screen := Vector2(DisplayServer.screen_get_size())
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.has_area() and screen.x > 0 and screen.y > 0:
			inset.x = maxf(safe.position.x, screen.x - safe.end.x) * size.x / screen.x
			inset.y = safe.position.y * size.y / screen.y
			home = (screen.y - safe.end.y) * size.y / screen.y
	ui.rotated = OS.has_feature("mobile") and size.y > size.x
	board.visible = not ui.rotated
	if ui.rotated and ui.page == "play":
		_open("pause")
	var pad := clampf((size.y - 900) / 2.0, 0, 390)
	for layer in [board, ui]:
		layer.position = (size / 2 - Vector2(0, 450)).round()
		layer.half = minf(1050, size.x * 0.5 - maxf(28, inset.x + 14))
		layer.frame_height = size.y
		layer.top = maxf(21, inset.y + 8) - pad * 0.77
		layer.bottom = minf(875, 900 - home - 15) + pad * 0.85
		layer.queue_redraw()
	if board.run != null:
		board.run.resize_floor(board.half - 66)
	_cancel_touches()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			focused = false
			sound.focused = false
			sound.update_music()
			_cancel_touches()
			if ui.page == "play":
				_open("pause")
			if profile.active != null:
				profile.save()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN:
			focused = true
			sound.focused = true
			sound.update_music()
			_resize()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_back()
		NOTIFICATION_WM_CLOSE_REQUEST:
			profile.save()
			get_tree().quit()


func _process(delta: float) -> void:
	ui.advance(delta)
	if ui.page in ["play", "title", "den", "getaway"] and focused:
		board.advance(delta)
		if ui.page == "getaway" and board.getaway >= 1.0:
			_page("result")


func _physics_process(delta: float) -> void:
	if ui.page != "play" or not focused:
		return
	var run := profile.active
	run.step(delta)
	_check_state()
	if ui.page != "play":
		return
	if run.elapsed >= next_save:
		next_save = run.elapsed + 20
		profile.save()
	if run.heat_level() != last_level:
		last_level = run.heat_level()
		if last_level in [2, 3]:
			ui.announce("%s!  %sx loot" % [Book.HEAT_STATES[last_level], str(Book.HEAT_BONUS[last_level])])
	if ui.notice_time > 0:
		return
	if run.hires == 0 and run.pickups >= 2:
		_hint("hire", "Hire a third Rookie for 50% more rookie loot")
	if "supply" not in profile.learned:
		var low := run.neediest()
		if low != null and low.supply < 33:
			_hint("supply", "Running low? Tap Supply or drop a bag on the floor")
	if run.vault < 3 and run.cash >= run.next_cost():
		_hint("vault", "Tap the vault to crack the first lock")


func _hint(key: String, text: String) -> void:
	if key not in profile.learned:
		ui.announce(text, 4.5)
		profile.learned.append(key)


func _page(key: String) -> void:
	_cancel_touches()
	board.in_hideout = key == "den" or "den" in history
	ui.show_page(key)
	board.queue_redraw()


func _open(key: String) -> void:
	history.append(ui.page)
	_page(key)


func _back() -> void:
	match ui.page:
		"gadget", "title":
			return
		"play":
			_open("pause")
		"result":
			_home()
		"getaway":
			board.getaway = 1.0
			_page("result")
		_:
			_page(history.pop_back())


func _home() -> void:
	profile.save()
	history.clear()
	board.run = null
	ui.run = null
	board.reset()
	_page("title")


func _start(location := Book.Venue.JEWELRY) -> void:
	if profile.active == null:
		profile.active = Game.new(profile.helpers, 0, location)
	var run := profile.active
	if not run.feedback.is_connected(_feedback):
		run.feedback.connect(_feedback)
	run.resize_floor(board.half - 66)
	next_save = run.elapsed + 20.0
	last_level = run.heat_level()
	board.run = run
	ui.run = run
	history.clear()
	board.reset()
	_page("play")
	_check_state()
	if run.venue == Book.Venue.CASINO:
		_hint("jackpot", "Stop patrols and scoop up their jackpot chips!")
	elif run.pickups == 0:
		_hint("collect", "Tap or swipe the loot to pocket it")
	profile.save()


func _check_state() -> void:
	var run := profile.active
	if run == null or ui.run != run:
		return
	if not run.outcome.is_empty():
		profile.settle()
		sound.cue("busted" if run.outcome == "busted" else "escape")
		history.clear()
		if run.outcome != "busted" and not profile.reduced_motion:
			board.getaway = 0.0
			_page("getaway")
		else:
			_page("result")
	elif not run.choices.is_empty() and ui.page != "gadget":
		sound.cue("promote")
		history.clear()
		_page("gadget")
		profile.save()


func _feedback(kind: String, at: Vector2, text: String) -> void:
	board.burst(kind, at, text)
	match kind:
		"coin", "gem":
			ui.cash_bump = 0.18
			if kind == "gem" and not profile.active.gems.is_empty():
				_hint("set", "Collect all four gem colors to double gem drops")
		"warning":
			_hint("guard", "Tap patrols to stop them, or use Smoke to stall them")
		"capture":
			ui.announce("Tap the bubble to rescue your thief!")
		"lockdown":
			ui.announce(text, 4.5)
			sound.cue("warning")
		"synergy":
			ui.announce("Crew combo: " + text)
			sound.cue("promote")
		"jackpot":
			ui.announce(text)
			sound.cue("combo")
		"crown", "notice", "smoke", "request", "vault":
			ui.announce(text)
	sound.cue(kind, profile.active.streak)


func _activate(id: String) -> void:
	sound.cue("tap")
	var run := profile.active
	if id.begins_with("role:"):
		_hire(int(id.get_slice(":", 1)))
	elif id.begins_with("job:"):
		_start(int(id.get_slice(":", 1)))
	elif id.begins_with("helper:"):
		var note := profile.equip(id.get_slice(":", 1))
		if not note.is_empty():
			ui.announce(note)
		ui.queue_redraw()
	elif id.begins_with("pref:"):
		var key := id.get_slice(":", 1)
		profile.set(key, not profile.get(key))
		sound.update_music()
		profile.save()
		ui.queue_redraw()
	elif id.begins_with("pick:"):
		var key := id.get_slice(":", 1)
		run.choose(key)
		sound.cue("hire")
		_page("play")
		ui.announce(Book.GADGETS[key].name + " equipped")
		profile.save()
	else:
		match id:
			"start":
				if profile.active == null and profile.diamonds > 0:
					_open("jobs")
				else:
					_start()
			"home": _home()
			"back", "stay", "skip": _back()
			"confirm": run.extract()
			"rookie": _hire(Book.Role.ROOKIE)
			"supply":
				var thief := run.neediest()
				if thief == null:
					ui.announce("Free a thief first")
				else:
					_supply(thief.pos)
			"smoke":
				if run.smoke():
					sound.cue("rescue")
				else:
					ui.announce("Smoke is recharging")
			"lock":
				history.clear()
				_page("play")
				run.buy_lock()
				profile.save()
			"hire", "pause", "settings", "help", "credits", "vault", "build", "archive", "hideout", "den", "extract":
				_open(id)
	_check_state()


func _hire(role: int) -> void:
	var run := profile.active
	if run.crew.size() >= Book.CREW_MAX:
		ui.announce("Crew full")
	elif run.cash < run.price(role):
		ui.announce("Need " + Book.money(run.price(role) - run.cash) + " more")
	else:
		if ui.page == "hire":
			_back()
		run.recruit(role)


func _supply(at: Vector2) -> void:
	if not profile.active.supply(at):
		ui.announce("Supplies cost " + Book.money(Book.BAG_COST))


func _cancel_touches() -> void:
	pointers.clear()
	ui.pressed = ""
	ui.hover = ""
	last_mouse = Vector2.INF
	swept_at = Vector2.INF


func _input(event: InputEvent) -> void:
	if ui.rotated:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		_key(event.keycode)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_press(MOUSE, event.position - ui.position, event.pressed, event.canceled)
	elif event is InputEventScreenTouch:
		_press(event.index, event.position - ui.position, event.pressed, event.canceled)
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position - ui.position)
	elif event is InputEventMouseMotion:
		var pos: Vector2 = event.position - ui.position
		var id := ui.hit(pos)
		if ui.hover != id:
			ui.hover = id
			ui.queue_redraw()
		if pointers.has(MOUSE):
			_drag(MOUSE, pos)
		elif ui.page == "play" and id.is_empty() and _on_floor(pos):
			var previous := last_mouse if last_mouse.is_finite() and _on_floor(last_mouse) else pos
			if profile.active.sweep(previous, pos):
				swept_at = pos
				swept_time = Time.get_ticks_msec()
			_check_state()
		last_mouse = pos


func _on_floor(at: Vector2) -> bool:
	return absf(at.x) <= ui.half and at.y >= maxf(121, ui.top + 100) and at.y < minf(763, ui.bottom - 112)


func _press(index: int, at: Vector2, down: bool, canceled: bool) -> void:
	if down:
		sound.update_music()
		var gesture := Gesture.new()
		gesture.button = ui.hit(at)
		gesture.start = at
		gesture.last = at
		pointers[index] = gesture
		if not gesture.button.is_empty():
			ui.pressed = gesture.button
			ui.queue_redraw()
		elif ui.page == "play" and _on_floor(at):
			gesture.handled = profile.active.interact(at, false)
			# A click on loot just collected by hover isn't a request to buy a bag.
			if index == MOUSE and at.distance_to(swept_at) < 58 and Time.get_ticks_msec() - swept_time < 350:
				gesture.handled = true
			_check_state()
		else:
			gesture.handled = true
		return
	if not pointers.has(index):
		return
	var touch := pointers[index]
	pointers.erase(index)
	ui.pressed = ""
	ui.queue_redraw()
	if canceled:
		return
	if not touch.button.is_empty():
		if ui.hit(at) == touch.button:
			_activate(touch.button)
	elif ui.page == "play" and _on_floor(at):
		if touch.swipe or touch.start.distance_to(at) > 18:
			profile.active.sweep(touch.last, at)
		elif touch.handled:
			return
		elif Rect2(-122, 190, 244, 299).has_point(at):
			_open("vault")
		elif not profile.active.interact(at):
			_supply(at)
		_check_state()


func _drag(index: int, at: Vector2) -> void:
	if not pointers.has(index) or ui.page != "play":
		return
	var touch := pointers[index]
	if not touch.button.is_empty():
		return
	if not touch.swipe and touch.start.distance_to(at) >= 14:
		touch.swipe = true
	if touch.swipe:
		board.trace(touch.last, at)
		profile.active.sweep(touch.last, at)
		touch.last = at
		_check_state()


func _key(code: Key) -> void:
	if code == KEY_ESCAPE:
		_back()
	elif code == KEY_F11 and not OS.has_feature("mobile"):
		var window := get_window()
		window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	elif ui.page == "play":
		if code >= KEY_1 and code <= KEY_5:
			_activate(["supply", "rookie", "hire", "smoke", "vault"][code - KEY_1])
		elif code == KEY_SPACE:
			_activate("smoke")
		elif code == KEY_E:
			_activate("extract")
	elif ui.page == "gadget" and code >= KEY_1 and code <= KEY_3:
		_activate("pick:" + profile.active.choices[code - KEY_1])
	elif ui.page == "hire" and code >= KEY_1 and code <= KEY_6:
		_hire(code - KEY_1)
	elif ui.page == "jobs" and code in [KEY_1, KEY_2]:
		_start(code - KEY_1)
	elif code == KEY_ENTER:
		match ui.page:
			"title", "den", "result": _activate("start")
			"extract": _activate("confirm")
			"getaway": _activate("skip")
			"pause": _back()
			"vault":
				if profile.active.vault == 3:
					_activate("extract")
				elif profile.active.cash >= profile.active.next_cost():
					_activate("lock")
				else:
					_back()
