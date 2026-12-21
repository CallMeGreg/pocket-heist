extends "res://game/paint.gd"

const CITY := preload("res://assets/title/skyline.png")
const OUTFIT := preload("res://assets/title/outfit.png")
const HEAD := preload("res://assets/title/face.png")
const PAWS := preload("res://assets/title/paws.png")
const LOGO := preload("res://assets/title/logo.png")
const HIDEOUT := preload("res://assets/store/hideout.png")
const WALK := [1, 2, 3, 2]

class Burst:
	var kind: String
	var pos: Vector2
	var label: String
	var color: Color
	var age := 0.0
	var duration := 0.86

var effects: Array[Burst] = []
var in_hideout := false
var getaway := -1.0
var _actors: Array = []
var _top_items: Dictionary[Vector2, Game.Loot] = {}
var _quantities: Dictionary[Vector2, int] = {}
var _jolt := 0.0
var _trail := PackedVector2Array()
var _trail_age := 0.0


func reset() -> void:
	getaway = -1.0
	effects.clear()
	_actors.clear()
	_top_items.clear()
	_quantities.clear()
	_trail.clear()
	_jolt = 0.0
	queue_redraw()


func advance(dt: float) -> void:
	if not profile.reduced_motion:
		clock += dt
	if getaway >= 0:
		getaway = minf(1.0, getaway + dt / 1.55)
	for i in range(effects.size() - 1, -1, -1):
		effects[i].age += dt
		if effects[i].age >= effects[i].duration:
			effects.remove_at(i)
	_jolt = maxf(0, _jolt - dt * 38.0)
	_trail_age += dt
	if _trail_age > 0.075:
		_trail.clear()
	queue_redraw()


func trace(a: Vector2, b: Vector2) -> void:
	if profile.reduced_motion or a.distance_squared_to(b) < 16:
		return
	if _trail.is_empty() or _trail[-1].distance_to(a) > 36:
		_trail = PackedVector2Array([a])
	_trail.append(b)
	if _trail.size() > 7:
		_trail.remove_at(0)
	_trail_age = 0.0


func burst(kind: String, at: Vector2, text: String) -> void:
	var fx := Burst.new()
	fx.kind = kind
	fx.pos = at
	fx.label = text
	fx.color = MINT
	match kind:
		"coin", "gem":
			fx.color = ICE if kind == "gem" else GOLD
			fx.duration = 0.69
		"vault":
			fx.color = ICE
			fx.label = ""
			fx.duration = 1.3
			_jolt = 6
		"combo":
			fx.pos.y -= 45
			fx.color = CREAM
		"promote", "hire", "bonus":
			fx.color = GOLD
			fx.pos.y -= 116
		"bonk", "lost", "capture", "grumble":
			fx.color = RED
			fx.pos.y -= 97
			_jolt = 3
		"rescue", "refill", "jam", "con", "supply":
			fx.pos.y -= 92
		_:
			return
	if effects.size() >= 32:
		effects.pop_front()
	effects.append(fx)
	queue_redraw()


func _draw() -> void:
	if in_hideout:
		_hideout()
		return
	if run == null:
		_title()
		return
	var shake := 0.0 if profile.reduced_motion else _jolt * sin(clock * 96.0)
	var room: Texture2D = ROOMS[run.venue]
	picture(room, Vector2(shake, 450), Vector2(2160, 900))
	if frame_height > 900:
		# Extend the ceiling and floor, never stretch the playable area.
		var pad := (frame_height - 900.0) / 2
		draw_texture_rect_region(room, Rect2(-1080, -pad, 2160, pad + 100), Rect2(0, 0, 3240, 150))
		draw_texture_rect_region(room, Rect2(-1080, 748, 2160, pad + 152), Rect2(0, 1122, 3240, 228))
	if run.heat_level() >= 3:
		var pulse := 0.3 if profile.reduced_motion else 0.32 + 0.14 * cos(clock * 5)
		glow(Vector2(-half, 215), 720, Color(1, 0.04, 0.16, pulse))
		glow(Vector2(half, 215), 720, Color(0.13, 0.4, 1.0, 0.64 - pulse))
	_vault()
	_dust()
	for bag in run.bags:
		_bag(bag)
	_actors.clear()
	_actors.append_array(run.crew)
	_actors.append_array(run.patrols)
	_actors.sort_custom(_behind)
	for actor in _actors:
		if getaway >= 0 and actor is Game.Thief and actor.pos.x < _van_x():
			continue
		elif actor is Game.Thief:
			_thief(actor)
		else:
			_guard(actor)
	_loot_piles()
	if run.pickups == 0 and not run.loot.is_empty() and run.elapsed < 13 and profile.jobs == 0:
		icon("hand", run.loot[0].position() + Vector2(35, 48 + sin(clock * 6) * 8), 68, -0.34)
	if getaway < 0:
		for thief in run.crew:
			_status(thief)
	for guard in run.patrols:
		_mark_guard(guard)
	if _trail.size() > 1:
		draw_polyline(_trail, Color(0.4, 0.96, 1, 0.45 - _trail_age * 6), 9, true)
	for fx in effects:
		_feedback(fx)
	if getaway >= 0 and getaway < 1:
		_getaway()


func _van_x() -> float:
	return lerpf(-half - 373, half + 373, getaway)


func _getaway() -> void:
	var pos := Vector2(_van_x(), 582 + sin(getaway * 46) * 6)
	for i in 15:
		var life := fposmod(getaway * 4.6 + i / 15.0, 1)
		var at := pos + Vector2(-254 - 520 * life, 86 + 27 * sin(i * 3.6) - life * 79)
		glow(at, 90 + life * 141, Color(0.66, 0.79, 0.93, 0.71 * (1 - life)))
	shadow(Vector2(pos.x, 736), Vector2(580, 59))
	for i in 7:
		var at := pos + Vector2(-249, -54 + 19 * i)
		draw_line(at, at - Vector2(200 + 38 * sin(clock * 10 + 3 * i), 0), Color(1, 0.85, 0.44, 0.66), 5)
	if run.vault == 3:
		picture(PRIZES[run.venue], pos + Vector2(-67, -186), Vector2(176, 148))
	else:
		icon("cash", pos + Vector2(-93, -162), 165)
		icon("bag", pos + Vector2(1, -156), 127)
	picture(VAN, pos, Vector2(565, 337))
	glow(pos + Vector2(244, 29), 203, Color(1, 0.92, 0.48, 0.79))


func _behind(a, b) -> bool:
	return a.pos.y < b.pos.y


func _hideout() -> void:
	picture(HIDEOUT, Vector2(0, 450), Vector2(2160, 900))
	if frame_height > 900:
		var pad := (frame_height - 900) / 2
		draw_texture_rect_region(HIDEOUT, Rect2(-1080, -pad, 2160, pad + 50), Rect2(0, 0, 2160, 50))
		draw_texture_rect_region(HIDEOUT, Rect2(-1080, 760, 2160, pad + 140), Rect2(0, 760, 2160, 140))
	for i in Book.JOBS.size():
		var wins := profile.diamonds if i == 0 else profile.slots
		var p := Vector2(-151 + 302 * i, 313 + 6 * sin(clock * 2 + i))
		if wins > 0:
			glow(p, 229, Color(ICE if i == 0 else GOLD, 0.42))
			picture(PRIZES[i], p, Vector2(164, 137))
			sparkle(p + Vector2(58, -34), 10 + 7 * sin(clock * 4 + i))
			var badge := Vector2(p.x + 80, 251)
			box(badge, 70, 41, 20, INK, Color("80504b"), 3)
			line("x%d" % wins, badge, 25, GOLD, 61)
		else:
			picture(PRIZES[i], p, Vector2(149, 125), Color(0.56, 0.49, 0.71, 0.35))
			icon("lock", p, 67)
		line(Book.JOBS[i].prize, Vector2(p.x, 440), 24, CREAM, 208, DISPLAY, 4)
	for i in mini(11, ceili(sqrt(profile.bank / 1400.0))):
		var stack := Vector2(443 + (i % 3) * 52, 527 - 19 * floori(i / 3.0))
		icon("gold" if i % 2 else "cash", stack, 72, sin(i) * 0.18)
	for i in Book.ROLES.size():
		var wobble := (i * 5 % 7) * 0.7
		var step := clock * (6 + 0.33 * i) + i
		var mid := minf(half - 110, 690)
		var p := Vector2(mid * (i / 2.5 - 1) + 63 * sin(clock * 1.2 + wobble), 666 + (i % 3) * 22)
		var direction := signf(cos(clock * 1.2 + wobble))
		shadow(p, Vector2(124, 25))
		var frame: int = 0 if profile.reduced_motion else WALK[floori(step) % 4]
		character(Book.ROLES[i].id, p, 125, frame, direction, 4 * sin(step))
	_dust()


func _title() -> void:
	var city_x := -frame_height * 0.26 if poster() else 0.0
	picture(CITY, Vector2(city_x, 450), Vector2(2.4, 1.0) * frame_height)
	var k := title_scale()
	var lift := sin(clock * 2.4)
	var s := minf(k * 0.91, 0.95)
	var origin := Vector2(366 * k - 451 * s, 826 - 834 * s - (1 - k) * 179)
	var logo_y := 301.0
	for i in 13:
		var p := Vector2(sin(i * 1.64) * 978, 62.0 + (i * 183 % 407))
		sparkle(p, 4.5 + 3.7 * sin(clock * 2.8 + i), Color("b7edff"))
	if poster():
		var h := minf(frame_height, 1720)
		k = minf(1.13, h / 1380)
		s = h / 1690
		origin = Vector2(-436 * s, 450 - h * 0.216)
		logo_y = 450 - h * 0.324
		icon("cash", Vector2(-458, 445 + lift * 12), 110, -0.28 - lift * 0.1)
		icon("coin", Vector2(415, 278 - lift * 13), 76, 0.4)
	else:
		icon("cash", Vector2(-92 * k, 742 + lift * 9), 73 * k, 0.82 + 0.15 * lift)
	icon("coin", Vector2(-728 * k, 531 - lift * 13), 65 * k, -0.48 + lift * 0.16)
	icon("coin", Vector2(716 * k, 234 + lift * 11), 67 * k, 0.58 + lift * 0.16)
	shadow(origin + Vector2(469, 821) * s, Vector2(846, 62) * s, 0.65)
	var breath := Vector2(0, sin(clock * 2.4 - 0.45) * 4)
	draw_set_transform(origin, 0, Vector2.ONE * s)
	draw_texture_rect(OUTFIT, Rect2(Vector2(50, 250) + breath * 0.35, Vector2(860, 600)), false)
	var pivot := Vector2(368, 448)
	draw_set_transform(origin + (pivot + breath) * s, lift * 0.017, Vector2.ONE * s)
	draw_texture_rect(HEAD, Rect2(Vector2(50, 0) - pivot, Vector2(660, 570)), false)
	draw_set_transform(origin + Vector2(0, lift * 6.0), 0, Vector2.ONE * s)
	draw_texture_rect(PAWS, Rect2(0, 430, 710, 430), false)
	draw_set_transform(Vector2.ZERO)
	var gem := origin + Vector2(240, 624) * s + Vector2(0, lift * 6)
	glow(gem, 488 * s, Color(0.1, 0.98, 1, 0.18))
	sparkle(gem + Vector2(-115, -55) * s, 21 + lift * 9)
	sparkle(gem + Vector2(64, -120) * s, 16 - lift * 11)
	sparkle(gem + Vector2(-13, 146) * s, 15 + lift * 9)
	picture(LOGO, Vector2(title_x(), logo_y + lift * 5), Vector2(746, 479) * k)


func _dust() -> void:
	for i in 29:
		var x := (i * 379 % 1746) - 873.0
		var y := fposmod(i * 129.0 - clock * 10.0, 375.0)
		draw_circle(Vector2(x + 11 * sin(i + clock), 153 + y), 2.4, Color(1, 0.9, 0.65, 0.55 * sin(PI * y / 375)))
	for x in [-495, -298, 321, 493]:
		var t := sin(clock * 1.25 + x)
		if t > 0.75:
			sparkle(Vector2(x, 340 + x % 52), (t - 0.75) * 42, CREAM)


func _vault() -> void:
	if run.vault == 3:
		glow(Game.PRIZE, 274, Color(0.25, 1, 0.73, 0.44))
		icon("open", Game.PRIZE, 116)
		line("SECURED", Vector2(0, 222), 29, MINT, 179, DISPLAY, 5)
	else:
		var pos := Game.PRIZE + Vector2(0, sin(clock * 2.8) * 7.0)
		var casino := run.venue == Book.Venue.CASINO
		var light := GOLD if casino else ICE
		glow(pos, 312, Color(light, 0.5 + 0.12 * sin(clock * 3)))
		line(run.job().prize.to_upper(), Vector2(0, 215), 26, CREAM, 217, DISPLAY, 5)
		picture(PRIZES[run.venue], pos, Vector2(156, 131))
		for i in 4:
			var t := clock * 2.0 + 4.7 * i
			sparkle(pos + Vector2(cos(i * 2.3) * 76, sin(i * 2.3) * 52), 9 + sin(t) * 7)
	for i in 3:
		var p := Vector2(49 * (i - 1), 458)
		draw_circle(p, 23, INK)
		icon("open" if i < run.vault else "lock", p, 40)


func _bag(bag: Game.Bag) -> void:
	var p := bag.pos - Vector2(0, 30)
	shadow(bag.pos, Vector2(78, 18))
	glow(p, 126, Color(1, 0.85, 0.2, 0.24))
	icon("bag", p, 76, sin(clock * 3.5) * 0.08)
	draw_circle(p + Vector2(27, 17), 16, INK)
	line(str(bag.doses), p + Vector2(27, 16), 22)


func _thief(thief: Game.Thief) -> void:
	var p := thief.pos
	var size := 111.0 + (p.y - 610) * 0.055
	var frame := 0
	var bob := 2.0 * sin(clock * 4 + thief.stride)
	var tint := Color.WHITE
	if thief.caught > 0:
		p.y -= 10 + 6 * sin(clock * 4.5)
		tint = Color("b6cdf8")
		size *= 0.84
	elif thief.walking:
		frame = WALK[floori(thief.stride) % 4]
		bob = absf(sin(thief.stride * PI / 2)) * 5.5
	elif thief.supply <= 0:
		tint = Color("aba4be")
		bob += 12.0
	elif thief.work < 0.38:
		bob += 13.0 * sin(thief.work * 8)
	shadow(thief.pos, Vector2(size * 0.88, 22))
	if thief.safe > 1.0 or thief.happy > 0:
		glow(p - Vector2(0, 47), 154, Color(0.25, 1, 0.86, 0.53) if thief.safe > 1 else Color(1, 0.7, 0.2, 0.48))
	character(Book.ROLES[thief.role].id, p, size, frame, thief.face, bob, 0, tint)
	if thief.rank > 0 and thief.caught <= 0:
		for i in thief.rank:
			icon("star", p + Vector2(21 * (i - (thief.rank - 1) * 0.5), -4), 25)


func _status(thief: Game.Thief) -> void:
	var p := thief.pos - Vector2(0, 136)
	if thief.caught > 0:
		var center := thief.pos - Vector2(0, 63)
		draw_circle(center, 64, Color(0.64, 0.72, 1, 0.24))
		draw_arc(center, 63, 0, TAU, 48, Color("befdff"), 4, true)
		draw_arc(center, 53, -2.7, -1.9, 16, Color.WHITE, 7, true)
		draw_arc(center, 69, -PI * 0.5, TAU * thief.caught / Game.RESCUE_TIME - PI * 0.5, 48, RED, 7, true)
		box(p - Vector2(0, 18), 119, 40, 18, RED, INK, 4)
		line("TAP  %ds" % ceili(thief.caught), p - Vector2(0, 18), 26, INK)
	elif thief.supply < 26:
		var urgent := thief.supply <= 0
		var w := 113 if urgent else 80
		box(p, w, 45, 21, RED if urgent else GOLD, INK, 4)
		icon("bolt", p - Vector2(w / 2.0 - 23, 0), 39)
		line("%ds" % ceili(Game.QUIT_TIME - thief.hungry) if urgent else "!", p + Vector2(15, 0), 29, INK)
	elif thief.request > 0:
		box(p, 118, 48, 21, MINT, INK, 4)
		line(Book.money(thief.tip()) + "?", p, 28, INK)


func _guard(guard: Game.Patrol) -> void:
	var p := guard.pos
	var disabled := guard.stun > 0 or run.smoke_left > 0
	shadow(p, Vector2(134, 31))
	glow(p - Vector2(0, 46), 180, Color(0.99, 0.02, 0.24, 0.48))
	if guard.kind == "drone":
		p.y -= 43 + sin(clock * 5) * 10
	character(guard.kind, p, 132.0, 0 if disabled else WALK[floori(guard.stride) % 4],
		guard.face, 3.0 * sin(guard.stride * PI), 0.0, Color("86c8ff") if disabled else Color.WHITE)


func _mark_guard(guard: Game.Patrol) -> void:
	var p := guard.pos - Vector2(0, 90 if guard.kind == "drone" else 62)
	var disabled := guard.stun > 0 or run.smoke_left > 0
	var color := ICE if disabled else RED
	draw_arc(p, 76 + sin(clock * 8) * 3, 0, TAU, 48, color, 4, true)
	if guard.warning > 0:
		icon("bell", p - Vector2(0, 99), 61, sin(clock * 17) * 0.14)
	elif disabled:
		line("Zzz", p - Vector2(0, 87), 36, ICE, 100, DISPLAY, 7)
	if guard.kind == "riot":
		for i in 3:
			box(p + Vector2(29 * (i - 1), 61), 26, 15, 6, RED if i < guard.hp else INK, INK, 3)


func _loot_piles() -> void:
	_top_items.clear()
	_quantities.clear()
	for item in run.loot:
		if item.age <= 0.48:
			_pickup(item)
			continue
		var p := item.target
		if not _top_items.has(p) or item.kind == "chip" or (_top_items[p].kind != "chip" and item.value > _top_items[p].value):
			_top_items[p] = item
		_quantities[p] = _quantities.get(p, 0) + 1
	for p in _top_items:
		_pickup(_top_items[p], _quantities[p])


func _pickup(item: Game.Loot, count := 1) -> void:
	var at := item.position()
	var rare := item.kind in Book.GEMS or item.kind in ["goose", "chip"]
	var fade := 1.0 if count > 1 else clampf((item.life - item.age) * 2, 0.1, 1.0)
	if count == 1 and item.life - item.age < 2 and not profile.reduced_motion:
		fade *= 0.77 + 0.23 * cos(clock * 13)
	var side := (82.0 if rare else 66.0) * (1.0 + 0.19 * sin(minf(item.age * 8, PI)))
	var shine := ICE if rare and item.kind != "chip" else GOLD
	glow(at, side * 2.2, Color(shine, 0.48 * fade))
	icon(item.kind, at, side, sin(clock * 2.4 + item.age) * 0.14, Color(Color.WHITE, fade))
	if item.kind == "chip":
		draw_arc(at, side * 0.57, -PI / 2, TAU * (1.0 - item.age / item.life) - PI / 2, 36, GOLD, 5, true)
	if rare or sin(clock * 6 + item.target.x) > 0.25:
		sparkle(at + Vector2(0.32, -0.27) * side, side * 0.14, Color(Color.WHITE, fade))
	if count > 1:
		var badge := at + Vector2(23, 20)
		box(badge, 44, 31, 14, INK)
		line("x%d" % count, badge, 22, CREAM, 39)


func _feedback(fx: Burst) -> void:
	var t := fx.age / fx.duration
	var u := 1.0 - (1.0 - t) * (1.0 - t)
	var p := fx.pos
	if not profile.reduced_motion:
		var count := 13 if fx.kind in ["gem", "promote", "vault"] else 6
		for i in count:
			var v := Vector2.from_angle(i * TAU / count + fx.pos.x)
			var d := (135 if i % 2 else 83) * (1.7 if fx.kind == "vault" else 1.0)
			sparkle(p + v * d * u + Vector2(0, t * t * 40), (1 - t) * 12, fx.color)
		if fx.kind in ["gem", "coin"] and t < 0.73:
			var target := Vector2(-half + 50, top + 40)
			var fly := p.lerp(target, pow(t / 0.73, 1.7)) - Vector2(0, 110 * sin(t * PI / 0.73))
			icon("diamond" if fx.kind == "gem" else "coin", fly, 44 - t * 19, t * 6)
	if not fx.label.is_empty():
		var pos := p - Vector2(0, 24 + (19 if profile.reduced_motion else 88) * u)
		pos.x = clampf(pos.x, -half + 92, half - 92)
		var px := roundi((42.0 if fx.kind == "gem" else 36.0) * minf(1, (1.0 - t) * 5.0))
		if px > 10:
			line(fx.label, pos, px, fx.color, 222, DISPLAY, 7)
