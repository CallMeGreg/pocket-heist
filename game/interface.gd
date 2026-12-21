extends "res://game/paint.gd"

const Sound := preload("res://game/sound.gd")
const HEAT_COLORS := [MINT, Color("ccee6e"), GOLD, Color("ff955a"), RED]
const SWATCHES := [Color("3d5a99"), Color("654485"), Color("265777")]

var page := "title"
var areas := {}
var pressed := ""
var hover := ""
var notice := ""
var notice_time := 0.0
var cash_bump := 0.0
var page_time := 0.0
var rotated := false
var _fade: Tween


func show_page(key: String) -> void:
	page = key
	pressed = ""
	hover = ""
	areas.clear()
	notice_time = 0
	page_time = 0
	if _fade:
		_fade.kill()
	modulate = Color.WHITE
	if key != "play" and not profile.reduced_motion:
		modulate.a = 0.0
		_fade = create_tween()
		_fade.tween_property(self, "modulate:a", 1.0, 0.14)
	queue_redraw()


func advance(dt: float) -> void:
	if not profile.reduced_motion:
		clock += dt
		page_time += dt
		if page == "result" and page_time < 3.2:
			queue_redraw()
	if notice_time > 0:
		notice_time -= dt
		queue_redraw()
	if page == "play":
		cash_bump = maxf(cash_bump - dt, 0)
		queue_redraw()


func announce(s: String, duration := 2.8) -> void:
	notice = s
	notice_time = duration
	queue_redraw()


func hit(at: Vector2) -> String:
	for id in areas:
		if areas[id].has_point(at):
			return id
	return ""


func _draw() -> void:
	areas.clear()
	var view := Rect2(-1080, 450 - frame_height / 2, 2160, frame_height)
	if rotated:
		draw_rect(view, Color("091132ee"))
		icon("van", Vector2(0, 374), 180)
		line("Turn to landscape", Vector2(0, 539), 65)
		return
	if page == "title":
		_home()
	elif page == "den":
		_hideout()
	elif page == "play":
		_hud()
	elif page == "getaway":
		areas["skip"] = view
	else:
		draw_rect(view, Color("070921b8"))
		match page:
			"hire", "hideout": _crew_grid()
			"jobs": _jobs()
			"archive", "build": _handbook()
			"gadget": _gadgets()
			"vault": _vault()
			"pause": _pause()
			"settings": _settings()
			"help": _guide()
			"credits": _credits()
			"extract", "result": _score()
	if not profile.error.is_empty():
		_banner(profile.error, RED)
	elif notice_time > 0:
		_banner(notice, CREAM)


func _banner(message: String, color: Color) -> void:
	var y := top + 140 if page == "play" else bottom - 48
	var width := minf(half * 2 - 64, BODY.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 64)
	box(Vector2(0, y), width, 59, 29, Color("10112cef"), LIGHT, 3)
	line(message, Vector2(0, y), 28, color, width - 45, BODY)


func _plate(id: String, point: Vector2, w: float, h: float, color: Color, radius := 27) -> Vector2:
	var size := Vector2(maxf(106, w), maxf(106, h))
	areas[id] = Rect2(point - size / 2, size)
	var down := pressed == id
	var lift := 1.0 if down else 7.0
	var p := point + Vector2(0, 4 - lift)
	var face := color.lightened(0.12) if hover == id and not down else color
	box(point + Vector2(0, 7), w + 7, h + 6, radius + 4, Color("070b21ac"))
	box(point + Vector2(0, 4), w + 6, h + 4, radius + 4, face.darkened(0.42), INK, 5)
	box(p, w, h, radius, face, INK, 5)
	box(p - Vector2(0, 1), w - 11, h - 13, maxi(radius - 6, 4), Color.TRANSPARENT,
		Color(1, 1, 1, 0.43 if color in [MINT, GOLD, ICE] else 0.16), 3)
	return p


func _button(id: String, point: Vector2, w: float, h: float, text: String,
		symbol := "", fill := LIGHT, px := 34) -> void:
	var p := _plate(id, point, w, h, fill, mini(35, roundi(h / 3)))
	var ink := INK if fill in [MINT, GOLD, ICE, RED] else CREAM
	var space := 0.0 if symbol.is_empty() else h * 0.64
	var available := w - space - 42
	if not symbol.is_empty():
		var offset := minf(available, DISPLAY.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
		icon(symbol, p - Vector2((offset + 12) * 0.5, 0), space * 0.92)
	line(text, p + Vector2(space * 0.5, 0), px, ink, available)


func _round(id: String, p: Vector2, symbol: String, side := 88.0) -> void:
	var at := _plate(id, p, side, side, PANEL, int(side * 0.46))
	icon(symbol, at, side * 0.69)


func _panel(w: float, h: float, title: String, detail := "", can_close := true) -> void:
	var p := Vector2(0, 450)
	var y := p.y - h / 2
	box(p + Vector2(0, 13), w + 12, h + 16, 51, Color("080b25ce"))
	box(p, w, h, 47, Color("1c2049"), INK, 8)
	box(p, w - 20, h - 20, 39, Color.TRANSPARENT, Color("4c568c"), 3)
	line(title, Vector2(0, y + 66), 56, CREAM, w - 282, DISPLAY, 6)
	if not detail.is_empty():
		line(detail, Vector2(0, y + 122), 27, ICE, w - 155, BODY)
	if can_close:
		_round("back", Vector2(w / 2 - 67, y + 68), "cross", 81)


func _home() -> void:
	var x := title_x()
	var k := title_scale()
	var y := 608 + (k - 1.0) * 204
	var resume := profile.active != null
	var w := minf(508, half * 0.73)
	if poster():
		y = 450 + minf(frame_height, 1720) * 0.33
		w = 601
	glow(Vector2(x, y), w + 70, Color(0.22, 0.96, 0.82, 0.15))
	_button("start", Vector2(x, y), w, 121, "RESUME" if resume else "START HEIST", "play", MINT, 56)
	_button("den", Vector2(x, y + 144), 350, 98, "HIDEOUT", "hideout", PANEL, 40)
	_round("help", Vector2(-half + 44 if poster() else half - 151, top + 45), "help")
	_round("settings", Vector2(half - 44, top + 45), "gear")
	if profile.jobs > 0:
		_badge(Vector2(-half + 120, y if poster() else top + 38), "star", "%d Infamy" % profile.infamy, 232)
	if OS.has_feature("playtest"):
		line("PLAYTEST", Vector2(-half + 92, bottom - 27), 26, GOLD, 158, DISPLAY, 6)


func _badge(center: Vector2, symbol: String, label: String, width: float) -> void:
	box(center, width, 70, 34, Color("111431ed"), INK, 4)
	icon(symbol, center + Vector2(39 - width / 2, 0), 58)
	line(label, center + Vector2(28, 0), 30, CREAM, width - 88)


func _hideout() -> void:
	var y := top + 46
	_round("back", Vector2(-half + 46, y), "back")
	line("THE HIDEOUT", Vector2(0, y), 58, CREAM, half * 2 - 850, DISPLAY, 9)
	_badge(Vector2(-half + 251, y), "cash", Book.money(profile.bank), 274)
	_badge(Vector2(half - 135, y), "star", "%d Infamy" % profile.infamy, 265)
	if profile.diamonds == 0:
		var goal := Vector2(0, 500)
		box(goal, 545, 51, 23, INK)
		line("Escape with the diamond to unlock the Casino", goal, 23, GOLD, 514, BODY)
	var width := minf((half * 2 - 65) / 3, 407)
	var row := Vector2(0, bottom - 59)
	_button("hideout", row - Vector2(width + 24, 0), width, 103, "Helpers %d/3" % profile.helpers.size(), "van")
	_button("start", row, width, 103, "Resume" if profile.active else "Start heist", "play", MINT, 38)
	_button("archive", row + Vector2(width + 24, 0), width, 103, "Handbook", "book")


func _jobs() -> void:
	var w := minf(half * 2 - 28, 1270)
	_panel(w, 698, "Choose a heist", "Get the prize and make it to the van.")
	var width := (w - 110) * 0.5
	for i in Book.JOBS.size():
		var data: Dictionary = Book.JOBS[i]
		var p := _plate("job:" + str(i), Vector2((i - 0.5) * (width + 26), 501), width, 477, SWATCHES[i])
		var preview := p - Vector2(0, 116)
		var size := Vector2(width - 54, 188)
		var src := Vector2(size.x * 2.95, size.y * 2.95)
		box(preview, size.x + 14, size.y + 14, 10, INK)
		draw_texture_rect_region(ROOMS[i], Rect2(preview - size / 2, size), Rect2(Vector2(1620, 477) - src / 2, src))
		picture(PRIZES[i], preview, Vector2(81, 68))
		var wins := profile.diamonds if i == 0 else profile.slots
		var badge := preview + Vector2(size.x * 0.5 - 63, 58)
		box(badge, 111, 51, 25, INK)
		if wins > 0:
			icon("trophy", badge - Vector2(24, 0), 42)
			line(str(wins), badge + Vector2(21, 0), 25, GOLD, 51)
		else:
			line("NEW", badge, 25, GOLD)
		line(data.name, p + Vector2(0, 17), 43, CREAM, width - 60, DISPLAY, 4)
		copy(data.info, p + Vector2(0, 91), width - 53, 25, Color.WHITE)
		box(p + Vector2(0, 180), width - 56, 68, 22, MINT)
		line("Start heist", p + Vector2(0, 180), 37, INK)


func _hud() -> void:
	var y := top + 45
	var w := minf(304, half * 0.47)
	var p := Vector2(-half + w * 0.5, y)
	box(p, w, 96, 33, Color("131736f5"), INK, 5)
	icon("coin", Vector2(-half + 44, y - 1), 85 + 14 * cash_bump / 0.18 if not profile.reduced_motion else 85)
	line(Book.money(run.cash), p + Vector2(36, -9), 47, GOLD, w - 103)
	var progress := 1.0
	var rank := run.gadgets.size()
	if rank < Book.GADGET_AT.size():
		var start: int = Book.GADGET_AT[rank - 1] if rank > 0 else 0
		progress = clampf(float(run.gross - start) / (Book.GADGET_AT[rank] - start), 0, 1)
	_meter(p + Vector2(36, 25), w - 121, 11, progress, ICE)
	icon("bolt", Vector2(-half + w - 19, y + 24), 30)
	if run.streak >= 3:
		var pos := Vector2(-half + 117, y + 85)
		box(pos, 218, 51, 23, INK)
		line("%d combo   %sx" % [run.streak, str(run.combo_bonus())], pos, 27, GOLD, 195)
		_meter(pos + Vector2(0, 21), 161, 5, minf(1, run.streak_time / 2.0), GOLD)
	elif run.crown_time > 0:
		_badge(Vector2(-half + 107, y + 94), "crown", "%ds" % ceili(run.crown_time), 204)
	if run.venue == Book.Venue.JEWELRY and (not run.gems.is_empty() or run.crown_time > 0):
		var pos := Vector2(half - 121, y + 89)
		box(pos, 229, 54, 26, INK)
		for i in Book.GEMS.size():
			var key: String = Book.GEMS[i]
			var tint := Color.WHITE if key in run.gems else Color(0.62, 0.64, 0.8, 0.46)
			icon(key, pos + Vector2(52 * (i - 1.5), 0), 45, 0, tint)
	elif run.jackpot > 0:
		_badge(Vector2(half - 146, y + 94), "chip", "Jackpot  %ds" % ceili(run.jackpot), 278)
	var level := run.heat_level()
	var color: Color = HEAT_COLORS[level]
	var meter := clampf(half * 2.0 - 708, 410, 546)
	box(Vector2(0, y), meter, 96, 33, Color("131736f5"), INK, 5)
	var locked := level == 4
	icon("bell" if locked else "eye", Vector2(-meter / 2 + 45, y), 64)
	var label := "SUSPICION   %d%%" % floori(run.heat) if not locked else "LOCKDOWN  " + Book.clock(ceilf(run.lockdown))
	line(label, Vector2(-12, y - 14), 30, RED if locked else CREAM, meter - 211)
	line("%sx" % str(Book.HEAT_BONUS[level]), Vector2(meter * 0.5 - 64, y - 14), 33, color, 86)
	var bar := (meter - 128.0) / 5
	for i in 5:
		_meter(Vector2(86 - meter / 2 + (i + 0.5) * (bar + 4), y + 19), bar, 17,
			clampf(run.heat / 20 - i, 0, 1), HEAT_COLORS[i])
	_button("extract", Vector2(half - 223, y), 222, 88, "EXTRACT", "exit", GOLD if locked else MINT, 34)
	_round("pause", Vector2(half - 44, y), "pause")
	var gap := 17.0
	var span := minf(half * 2, 1560)
	var cell := (span - gap * 4) / 5
	var origin := Vector2(-span * 0.5 + cell * 0.5, bottom - (101 if poster() else 53))
	var step := Vector2(cell + gap, 0)
	var price := run.price(Book.Role.ROOKIE)
	var smoke := "Ready" if run.smoke_cooldown <= 0 else "%ds" % ceili(run.smoke_cooldown)
	_shop("supply", origin, cell, "bag", "Supply", Book.money(Book.BAG_COST), run.cash >= Book.BAG_COST)
	_shop("rookie", origin + step, cell, "rookie", "Rookie", "Free!" if price == 0 else Book.money(price),
		run.cash >= price and run.crew.size() < Book.CREW_MAX)
	_shop("hire", origin + step * 2, cell, "pickpocket", "Recruit", "%d/%d" % [run.crew.size(), Book.CREW_MAX], true)
	_shop("smoke", origin + step * 3, cell, "smoke", "Smoke", smoke, run.smoke_cooldown <= 0)
	var done := run.vault == 3
	_shop("vault", origin + step * 4, cell, run.job().icon, "Vault %d/3" % run.vault,
		"Secured" if done else Book.money(run.next_cost()), run.cash >= run.next_cost())


func _meter(at: Vector2, w: float, h: float, fraction: float, color: Color) -> void:
	var r := int(h * 0.4)
	box(at, w, h, r, Color("41476b"))
	if fraction > 0:
		var fill := maxf(2.0, w * fraction)
		box(at + Vector2((fill - w) / 2.0, 0), fill, h, r, color)


func _shop(id: String, at: Vector2, width: float, symbol: String, name_text: String,
		amount: String, available: bool) -> void:
	var fill := PANEL if not available else Color("363e79")
	if id == "vault" and available:
		fill = Color("196379")
	if id == "smoke" and available and not run.patrols.is_empty():
		fill = Color("734b9e")
	var p := _plate(id, at, width, 197 if poster() else 101, fill)
	var side := minf(95.0, width * 0.388)
	var art := p + (Vector2(0, -39) if poster() else Vector2((side - width) / 2.0 + 11, 0))
	if symbol in CAST:
		character(symbol, art + Vector2(0, side * 0.44), side)
	else:
		icon(symbol, art, side)
	var tx := p.x + side * 0.5
	var limit := width - side - 27
	if poster():
		tx = p.x
		p.y += 42
		limit = width - 20
	line(name_text, Vector2(tx, p.y - 17), 32, CREAM, limit)
	var color := MINT if id in ["smoke", "hire"] or amount in ["Free!", "Secured"] else GOLD
	line(amount, Vector2(tx, p.y + 19), 32, color if available else MUTED, limit)


func _crew_grid() -> void:
	var hiring := page == "hire"
	var w := minf(half * 2 - 18, 1330)
	if hiring:
		_panel(w, 730, "Recruit crew", "%s available    /    %d of %d on the job" % [Book.money(run.cash), run.crew.size(), Book.CREW_MAX])
	else:
		_panel(w, 730, "Accomplices", "Next job: %d/3 helpers    /    %d Infamy" % [profile.helpers.size(), profile.infamy])
	_round("build" if hiring else "archive", Vector2(74 - w / 2, 155), "book", 80)
	var width := (w - 114) / 3
	for i in 6:
		var key: String = Book.ROLES[i].id if hiring else Book.ACCOMPLICES.keys()[i]
		var card: Dictionary = Book.ROLES[i] if hiring else Book.ACCOMPLICES[key]
		var checked := not hiring and key in profile.helpers
		var center := Vector2((i % 3 - 1) * (width + 18), 362 + floori(i / 3.0) * 276)
		var p := _plate("role:" + str(i) if hiring else "helper:" + key, center, width, 254,
			Color("235561") if checked else Color("333963"))
		var art := p + Vector2(71 - width * 0.5, -64)
		var label := "Equip"
		var tag := GOLD
		var caption := ""
		if hiring:
			character(key, art + Vector2(0, 42), 94)
			var price := run.price(i)
			label = "Hire   " + (Book.money(price) if price > 0 else "FREE")
			caption = "%d in crew" % run.counts[i]
			if run.crew.size() == Book.CREW_MAX:
				label = "Crew full"
				tag = MUTED
			elif run.cash < price:
				tag = MUTED
		else:
			icon(card.icon, art, 95)
			caption = "Available"
			if key not in profile.unlocked:
				caption = "Recruit for life"
				label = "Unlock   %d Infamy" % card.cost
				if profile.infamy < card.cost:
					tag = MUTED
			elif checked:
				caption = "On your team"
				label = "Equipped"
				tag = MINT
		line(card.name, p + Vector2(54, -79), 39, CREAM, width - 145)
		line(caption, p + Vector2(54, -42), 23, ICE, width - 135, BODY)
		copy(card.info, p + Vector2(0, 16), width - 43, 25 if width >= 378 else 23, Color("edf0ff"))
		box(p + Vector2(0, 85), width - 48, 52, 17, tag)
		line(label, p + Vector2(0, 85), 28, INK, width - 72)


func _gadgets() -> void:
	var w := minf(half * 2 - 30, 1290)
	_panel(w, 660, "Pick a gadget", "Keep it for this heist. The clock is paused.", false)
	var width := (w - 119) / 3
	for i in 3:
		var key := run.choices[i]
		var item: Dictionary = Book.GADGETS[key]
		var p := _plate("pick:" + key, Vector2((i - 1) * (width + 19), 508), width, 432, SWATCHES[i], 35)
		glow(p - Vector2(0, 113), 220, Color("f7d4ff64"))
		icon(item.icon, p - Vector2(0, 114), 146, -0.10 if i != 1 else 0.1)
		line(item.name, p - Vector2(0, 10), 40, CREAM, width - 40, DISPLAY, 4)
		copy(item.info, p + Vector2(0, 72), width - 50, 26 if width >= 376 else 24, Color.WHITE)
		box(p + Vector2(0, 161), width - 66, 61, 21, GOLD)
		line("Choose", p + Vector2(0, 161), 32, INK)


func _vault() -> void:
	var job := run.job()
	var brief := "Crack all three locks, then extract to keep the prize."
	if run.venue == Book.Venue.JEWELRY and profile.diamonds == 0:
		brief = "Extract with the diamond to unlock the Casino."
	_panel(980, 690, job.prize, brief)
	glow(Vector2(-263, 443), 441, Color("30f0ff66") if run.venue == Book.Venue.JEWELRY else Color("ffd36577"))
	picture(PRIZES[run.venue], Vector2(-252, 425), Vector2(281, 236))
	line(Book.money(run.cash) + " available", Vector2(-252, 601), 31, GOLD, 370)
	for i in 3:
		var p := Vector2(178, 319 + 113 * i)
		var done := i < run.vault
		var current := i == run.vault
		box(p, 494, 96, 23, Color("373d69") if current else INK)
		icon("open" if done else "lock", p - Vector2(189, 0), 63)
		line(job.steps[i], p - Vector2(22, 0), 30, CREAM if current else MUTED, 245)
		line("Done" if done else Book.money(job.costs[i]), p + Vector2(163, 0), 29,
			MINT if done else GOLD, 131)
	if run.vault == 3:
		_button("extract", Vector2(0, 692), 594, 96, "Extract with prize", "exit", MINT, 38)
	else:
		var cost := run.next_cost()
		var afford := cost <= run.cash
		if afford:
			_button("lock", Vector2(0, 692), 604, 94, job.steps[run.vault] + "   " + Book.money(cost), "key", GOLD, 37)
		else:
			line("Need " + Book.money(cost - run.cash) + " more", Vector2(178, 615), 26, GOLD)
			_button("stay", Vector2(0, 697), 544, 90, "Back to heist", "back", LIGHT, 36)


func _handbook() -> void:
	var live := page == "build"
	var w := minf(1180, half * 2 - 24)
	var detail := "Only active crew combinations apply."
	if not live:
		detail = "Heists: %d   /   Bank: %s   /   Grand prizes: %d" % [profile.jobs, Book.money(profile.bank), profile.diamonds + profile.slots]
	_panel(w, 734, "Your build" if live else "Handbook", detail)
	var keys := Book.SYNERGIES.keys()
	for i in keys.size():
		var key: String = keys[i]
		var entry: Dictionary = Book.SYNERGIES[key]
		var p := Vector2(0, 279 + 85 * i)
		var found := key in run.synergies if live else key in profile.handbook
		var known := found or key in profile.handbook or (live and key in run.discovered)
		box(p, w - 90, 75, 22, Color("265064") if found else Color("2d325b"))
		icon(entry.icon if found else "lock", p + Vector2(96 - w / 2, 0), 55)
		line(entry.name if known else "Undiscovered", p + Vector2(266 - w / 2, 0), 29, MINT if found else CREAM, 253)
		var tip: String = entry.info if known else "Try " + entry.info.get_slice(":", 0)
		copy(tip, p + Vector2(171, 0), w - 491, 23, Color("e5e7ff"))
	if live:
		var names: PackedStringArray = []
		for key in run.gadgets:
			names.append(Book.GADGETS[key].name)
		var next := "All gadgets found"
		if run.gadgets.size() < Book.GADGET_AT.size():
			next = Book.money(Book.GADGET_AT[run.gadgets.size()] - run.gross) + " to next gadget"
		line(next, Vector2(0, 690), 28, GOLD)
		copy("Collect loot to unlock gadgets." if names.is_empty() else "  /  ".join(names), Vector2(0, 747), w - 142, 23)
	else:
		icon("trophy", Vector2(-235, 722), 78)
		line("Best getaway    " + Book.money(profile.best), Vector2(58, 723), 38, GOLD, w - 320)


func _pause() -> void:
	_panel(670, 735, "Heist paused", "%s   /   %s   /   %s" % [Book.clock(run.elapsed), Book.HEAT_STATES[run.heat_level()], Book.money(run.cash)], false)
	_button("back", Vector2(0, 292), 492, 92, "Resume", "play", MINT, 40)
	_button("build", Vector2(0, 408), 492, 88, "Your build", "star")
	_button("help", Vector2(0, 520), 492, 88, "How to play", "help")
	_button("settings", Vector2(0, 632), 492, 88, "Settings", "gear")
	_button("home", Vector2(0, 742), 492, 82, "Save & exit", "hideout", PANEL, 30)


func _settings() -> void:
	_panel(716, 706, "Settings")
	var items := {"music": "Music", "sound": "Sound effects", "reduced_motion": "Reduce motion"}
	if Sound.silent_session():
		items.erase("music")
		items.erase("sound")
		line("Audio muted for this session", Vector2(0, 281), 30, ICE, 565, BODY)
	if OS.has_feature("mobile"):
		items.haptics = "Vibration"
	var i := 0
	for key in items:
		var enabled: bool = profile.get(key)
		var y := 266.0 + (i + (4 - items.size()) * 0.5) * 112.0
		var p := _plate("pref:" + key, Vector2(0, y), 565, 88, Color("333a6a"))
		line(items[key], p - Vector2(66, 0), 34)
		box(p + Vector2(182, 0), 128, 52, 26, MINT if enabled else INK)
		line("On" if enabled else "Off", p + Vector2(182, 0), 29, INK if enabled else MUTED)
		i += 1
	_button("credits", Vector2(0, 713), 383, 87, "Credits", "book", PANEL)


func _guide() -> void:
	var w := minf(1210, half * 2 - 24)
	_panel(w, 738, "How to play", "Tiny thieves. Big loot. Bigger trouble.")
	var rows := [
		["cash", "Collect", "Tap or sweep across loot before it fades. Grab 5, 10 or 20 in two seconds for a bigger cut."],
		["bag", "Supply", "Tap the floor or Supply to drop a $10 bag. Three refills per bag. Empty thieves stop, then quit."],
		["star", "Recruit", "Hire specialists. Experience doubles earnings each rank. Tap a bonus request for a boost or they lose supplies."],
		["bell", "Defend", "Tap guards, pop capture bubbles, or use Smoke to stall patrols. Riot guards take three taps."],
		["eye", "Risk", "Thefts raise suspicion and payouts. At 80% lockdown begins. Lose the crew or miss the getaway and you're busted."],
		["diamond", "Escape", "Crack three locks for the grand prize. Extract at any time to bank 35% of unspent earnings."],
	]
	for i in rows.size():
		var p := Vector2(0, 265 + 87 * i)
		var row: Array = rows[i]
		icon(row[0], p + Vector2(93 - w * 0.5, 0), 68)
		line(row[1], p + Vector2(210 - w * 0.5, 0), 33, GOLD)
		copy(row[2], p + Vector2(125, 0), w - 363, 26, Color("e5eaff"))
	if not OS.has_feature("mobile"):
		line("1-5  Shop     /     Space  Smoke     /     E  Extract     /     Esc  Pause", Vector2(0, 773), 24, ICE, w - 112, BODY)


func _credits() -> void:
	_panel(1050, 738, "Pocket Heist", "Made with Godot Engine   /   Lilita One + Nunito (SIL OFL)")
	copy(Engine.get_license_text().strip_edges(), Vector2(0, 505), 927, 19)


func _score() -> void:
	var result := page == "result"
	var failed := run.outcome == "busted"
	var grand := run.vault == 3 and not failed
	var title := "Extract now?"
	if result:
		title = "Busted!" if failed else ("Grand heist!" if grand else "Clean getaway!")
	var detail := "Bank 35% of your unspent earnings"
	if failed:
		detail = run.reason
	elif grand:
		detail = run.job().prize + " secured"
	elif result:
		detail = "35% of your unspent earnings went to the Hideout"
	if result and not failed and not profile.reduced_motion and page_time < 3.0:
		_confetti()
	_panel(896, 734, title, detail, not result)
	var p := Vector2(-202, 415)
	glow(p, 359, Color(ICE if grand else GOLD, 0.33))
	if grand:
		picture(PRIZES[run.venue], p, Vector2(299, 250))
	elif failed:
		character("guard", p + Vector2(0, 131), 274)
	else:
		picture(VAN, p, Vector2(350, 209))
	var stats := [
		["Time", Book.clock(run.elapsed)], ["Loot", Book.money(run.gross)],
		["Best combo", str(run.best_streak)], ["Banked", Book.money(run.banked())],
		["Infamy", "+" + str(run.infamy())],
	]
	for i in stats.size():
		var y := 283 + 65 * i
		line(stats[i][0], Vector2(78, y), 27, MUTED, 175, BODY)
		line(stats[i][1], Vector2(288, y), 37, MINT if i == 3 else GOLD, 198)
	var hint: String = "Stay for the " + run.job().prize + ", or take the money."
	if result:
		hint = "Hideout   /   " + Book.money(profile.bank) + " banked   /   %d Infamy" % profile.infamy
		if grand and run.venue == Book.Venue.JEWELRY and profile.diamonds == 1:
			hint = "Casino unlocked! Pick it on your next heist."
	elif grand:
		hint = "The prize is yours only if you get away."
	line(hint, Vector2(0, 622), 27, CREAM, 790, BODY)
	_button("home" if result else "stay", Vector2(-195, 719), 347, 97, "Home" if result else "Stay", "hideout" if result else "back")
	_button("start" if result else "confirm", Vector2(183, 719), 386, 97, "Play again" if result else "Extract", "play" if result else "exit", MINT, 38)


func _confetti() -> void:
	var colors := [MINT, GOLD, RED, ICE, CREAM]
	for i in 78:
		var t := page_time - (i % 14) * 0.025
		if t <= 0:
			continue
		var side := 1 if i % 2 else -1
		var x := 411 + (95 + 43 * (i % 11)) * t + 23 * sin(i + 7 * t)
		var y := 720 - (820 + 30 * (i % 19)) * t + 528 * t * t
		if y > 930:
			continue
		var pos := Vector2(side * x, y)
		var v := Vector2.from_angle(i + t * 8) * (6 + (i % 5))
		draw_line(pos - v, pos + v, colors[i % colors.size()], 6, true)
