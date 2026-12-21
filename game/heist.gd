extends RefCounted

const Book := preload("res://game/catalog.gd")
const Role := Book.Role
const RANK_AT := [0, 16, 36, 66]
const BACK := 552.0
const FRONT := 726.0
const RESCUE_TIME := 11.0
const QUIT_TIME := 22.0
const PRIZE := Vector2(0, 313)
const MIN_HEAT_RATE := 0.095

signal feedback(kind: String, at: Vector2, text: String)


class Thief:
	var role := 0
	var pos := Vector2.ZERO
	var goal := Vector2.ZERO
	var face := 1.0
	var stride := 0.0
	var walking := false
	var work := 0.0
	var ability := 0.0
	var supply := 100.0
	var hungry := 0.0
	var xp := 0
	var rank := 0
	var caught := 0.0
	var safe := 0.0
	var request := 0.0
	var happy := 0.0

	func tip() -> int:
		return (rank + 1) * 25


class Loot:
	var kind := "coin"
	var value := 0
	var origin := Vector2.ZERO
	var target := Vector2.ZERO
	var age := 0.0
	var life := 0.0

	func position() -> Vector2:
		var t := minf(age * 2.1, 1.0)
		var p := origin.lerp(target, t * (2.0 - t))
		p.y -= 72.0 * sin(t * PI) + 5.0 * sin(age * 4.0)
		return p


class Bag:
	var pos := Vector2.ZERO
	var doses := 3
	var life := 48.0


class Patrol:
	var kind := "guard"
	var pos := Vector2.ZERO
	var face := 1.0
	var hp := 1
	var stun := 0.0
	var warning := 1.8
	var stride := 0.0
	var life := 26.0


var rng := RandomNumberGenerator.new()
var crew: Array[Thief] = []
var loot: Array[Loot] = []
var bags: Array[Bag] = []
var patrols: Array[Patrol] = []
var counts: Array[int] = [0, 0, 0, 0, 0, 0]
var accomplices: Array[String] = []
var synergies: Array[String] = []
var discovered: Array[String] = []
var gadgets: Array[String] = []
var choices: Array[String] = []
var gems: Array[String] = []
var venue := Book.Venue.JEWELRY
var jackpot := 0.0
var half_width := 700.0
var elapsed := 0.0
var cash := 200
var gross := 0
var hires := 0
var pickups := 0
var recent: Array[float] = []
var combo_until := 0.0
var streak := 0
var best_streak := 0
var streak_time := 0.0
var vault := 0
var heat := 0.0
var lockdown := -1.0
var next_patrol := 0.0
var next_bonus := 115.0
var next_delivery := 45.0
var next_rookie := 75.0
var next_lawyer := 0.0
var smoke_cooldown := 0.0
var smoke_left := 0.0
var free_rescues := 0
var crown_time := 0.0
var stopped := 0
var rescues := 0
var outcome := ""
var reason := ""


func _init(helpers: Array[String] = [], run_seed := 0, location := Book.Venue.JEWELRY) -> void:
	accomplices = helpers.duplicate()
	venue = location
	if venue == Book.Venue.CASINO:
		heat = 8.0
	if run_seed == 0:
		rng.randomize()
	else:
		rng.seed = run_seed
	_join(Role.ROOKIE, Vector2(-330, 608), 0.85)
	_join(Role.ROOKIE, Vector2(310, 693), 1.65)
	crew[0].supply = 62.0
	crew[1].supply = 78.0


func job() -> Dictionary:
	return Book.JOBS[venue]


func next_cost() -> int:
	return job().costs[vault] if vault < 3 else 0


# Positions are in a 900-high room relative to the centre of the vault.
func resize_floor(extent: float) -> void:
	var scale_x := extent / half_width
	half_width = extent
	for thief in crew:
		thief.pos.x *= scale_x
		thief.goal.x *= scale_x
	for item in loot:
		item.origin.x *= scale_x
		item.target.x *= scale_x
	for bag in bags:
		bag.pos.x *= scale_x
	for guard in patrols:
		guard.pos.x *= scale_x


func _destination() -> Vector2:
	return Vector2(rng.randf_range(-half_width, half_width), rng.randf_range(BACK, FRONT))


func _join(role: int, pos: Vector2, delay: float) -> void:
	var thief := Thief.new()
	thief.role = role
	thief.pos = pos
	thief.face = 1.0 if pos.x < 0 else -1.0
	thief.goal = _destination()
	thief.goal.x = absf(thief.goal.x) * thief.face
	thief.work = delay
	thief.ability = rng.randf_range(10.0, 19.0)
	thief.safe = 30.0 if "ghost" in gadgets else 1.0
	crew.append(thief)
	counts[role] += 1
	_refresh_synergies()


func price(role: int) -> int:
	if "signing" in gadgets and hires % 5 == 4:
		return 0
	var extra := maxi(0, counts[role] - (2 if role == Role.ROOKIE else 0))
	var base: int = Book.ROLES[role].cost
	return base + roundi(base * extra * (0.30 + 0.08 * extra) / 5.0) * 5


func recruit(role: int) -> bool:
	var amount := price(role)
	if crew.size() >= Book.CREW_MAX or cash < amount or blocked():
		return false
	cash -= amount
	hires += 1
	var pos := _destination()
	pos.x = signf(pos.x) * half_width
	_join(role, pos, rng.randf_range(1.25, 2.9))
	feedback.emit("hire", pos, Book.ROLES[role].name)
	return true


func _refresh_synergies() -> void:
	synergies.clear()
	if counts[Role.ROOKIE] >= 3:
		synergies.append("small")
	if counts[Role.CON] and counts[Role.HACKER]:
		synergies.append("ghost")
	if counts.count(0) <= 1:
		synergies.append("five")
	if counts[Role.ROOKIE] >= 10:
		synergies.append("chaos")
	if counts[Role.PICKPOCKET] >= 2 and counts[Role.BURGLAR]:
		synergies.append("relay")
	for key in synergies:
		if key not in discovered:
			discovered.append(key)
			feedback.emit("synergy", PRIZE, Book.SYNERGIES[key].name)


func neediest() -> Thief:
	var target: Thief
	for thief in crew:
		if thief.caught <= 0 and (target == null or thief.supply < target.supply):
			target = thief
	return target


func supply(where: Vector2, free := false) -> bool:
	if blocked() or (not free and cash < Book.BAG_COST):
		return false
	var bag := Bag.new()
	bag.pos = where.clamp(Vector2(-half_width, BACK), Vector2(half_width, FRONT))
	if "bag" in gadgets:
		bag.doses *= 2
	bags.append(bag)
	if not free:
		cash -= Book.BAG_COST
	feedback.emit("supply", bag.pos, "Free refill!" if free else "-$10")
	return true


func _fetch_bag(thief: Thief) -> Bag:
	if thief.supply > 62.0:
		return null
	var closest: Bag
	var distance := INF
	for bag in bags:
		var d := thief.pos.distance_squared_to(bag.pos)
		if d < distance:
			closest = bag
			distance = d
	if closest != null and distance < 48.0 * 48.0:
		thief.supply = 100.0
		thief.hungry = 0.0
		closest.doses -= 1
		if closest.doses == 0:
			bags.erase(closest)
		feedback.emit("refill", thief.pos, "Full!")
		return null
	return closest


func _move(thief: Thief, dt: float, speed: float) -> void:
	var bag := _fetch_bag(thief)
	if bag == null and thief.pos.distance_squared_to(thief.goal) < 18.0 * 18.0:
		thief.goal = _destination()
	var to := bag.pos if bag != null else thief.goal
	if absf(to.x - thief.pos.x) > 4.0:
		thief.face = signf(to.x - thief.pos.x)
	if bag != null:
		speed = 206.0
	elif thief.supply <= 0.0:
		speed = 0.0
	elif thief.work < 0.38:
		speed = 0.0
	thief.walking = speed > 0.0
	thief.pos = thief.pos.move_toward(to, dt * speed)
	thief.stride += dt * speed / 13.0


func _make_room(dt: float) -> void:
	# Let thieves passing one another step around each other, without blocking a bag.
	for i in crew.size():
		var a := crew[i]
		for j in range(i):
			var b := crew[j]
			var gap := a.pos - b.pos
			if gap.length_squared() >= 84.0 * 84.0:
				continue
			var side := 1.0 if gap.y >= 0 else -1.0
			var nudge := side * dt * (84.0 - gap.length()) * 2.8
			if a.caught <= 0 and a.walking:
				a.pos.y = clampf(a.pos.y + nudge, BACK, FRONT)
			if b.caught <= 0 and b.walking:
				b.pos.y = clampf(b.pos.y - nudge, BACK, FRONT)


func _work(thief: Thief, dt: float) -> void:
	thief.safe = maxf(0.0, thief.safe - dt)
	thief.happy = maxf(0.0, thief.happy - dt)
	if thief.caught > 0:
		thief.caught -= dt
		if thief.caught <= 0:
			_leave(thief, "Caught!")
		return
	if thief.request > 0:
		thief.request -= dt
		if thief.request <= 0:
			thief.supply = maxf(0.0, thief.supply - 35.0)
			feedback.emit("grumble", thief.pos, "Hmph!")
	var espresso := "espresso" in gadgets
	var drain := 1.5 if thief.role == Role.BURGLAR else 1.0
	thief.supply = maxf(0.0, thief.supply - dt * drain * (1.3 if espresso else 1.0))
	var pace := 1.4 if espresso else 1.0
	_move(thief, dt, Book.ROLES[thief.role].speed * pace)
	if thief.supply == 0:
		thief.hungry += dt
		if thief.hungry >= QUIT_TIME:
			_leave(thief, "Quit!")
		return
	thief.ability -= dt
	if thief.role == Role.CON and thief.ability <= 0 and lockdown < 0:
		heat = maxf(elapsed * MIN_HEAT_RATE, heat - 1.6 - thief.rank * 0.2)
		thief.ability = 25.0
		feedback.emit("con", thief.pos, "All clear!")
	elif thief.role == Role.HACKER and thief.ability <= 0 and not patrols.is_empty():
		for guard in patrols:
			guard.stun = maxf(guard.stun, 8.0 if guard.kind == "drone" else 3.5)
		thief.ability = 22.0
		feedback.emit("jam", thief.pos, "Jammed!")
	thief.work -= dt * pace
	if thief.work <= 0:
		_steal(thief)
		thief.work += Book.ROLES[thief.role].interval * rng.randf_range(0.85, 1.15)


func _leave(thief: Thief, why: String) -> void:
	crew.erase(thief)
	counts[thief.role] -= 1
	_refresh_synergies()
	feedback.emit("lost", thief.pos, why)
	if crew.is_empty():
		_busted("Security took your last thief." if why == "Caught!" else "Your last thief ran out of supplies.")


func _lead() -> Thief:
	var lead := crew.front() as Thief
	for thief in crew:
		if thief.xp > lead.xp:
			lead = thief
	return lead


func _steal(thief: Thief) -> void:
	var kind := "coin"
	var amount := 5 * rng.randi_range(1, 3)
	match thief.role:
		Role.PICKPOCKET:
			amount = 5 * rng.randi_range(2, 4)
		Role.BURGLAR:
			amount = 35 if rng.randf() < 0.6 else 80
		Role.CON:
			amount = 5 * rng.randi_range(2, 5)
		Role.HACKER:
			amount = 5 * rng.randi_range(4, 7)
		Role.JEWEL:
			amount = 5 * rng.randi_range(16, 31)
	if amount >= 70:
		kind = "gold"
	elif amount >= 15:
		kind = "cash"
	if thief.role == Role.JEWEL or (thief.rank > 0 and rng.randf() < 0.023):
		kind = Book.GEMS[rng.randi_range(0, 2)]
		amount = maxi(amount, 75)
		if rng.randf() < 0.06:
			kind = "diamond"
			amount = 1000
	if thief.rank == 3 and rng.randf() < 0.015:
		kind = "goose"
		amount = 625
	var bonus := 1 << thief.rank
	if thief.happy > 0:
		bonus *= 2
	if "star" in gadgets and _lead() == thief:
		bonus *= 3
	amount *= bonus
	if thief.role == Role.ROOKIE and "small" in synergies:
		amount = roundi(amount * 1.5)
	if venue == Book.Venue.CASINO:
		amount = roundi(amount * [0.5, 0.75, 1.0, 1.0, 1.25, 2.5][rng.randi_range(0, 5)])
	_spawn_loot(thief.pos, kind, amount)
	if kind in Book.GEMS and crown_time > 0:
		_spawn_loot(thief.pos, kind, amount)
	heat += 0.125 * (0.75 if "ghost" in synergies else 1.0) * (1.3 if "dirty" in gadgets else 1.0)
	thief.xp += 1
	if thief.rank < 3:
		if thief.role == Role.ROOKIE and "chaos" in synergies and rng.randf() < 0.035:
			thief.xp = RANK_AT[thief.rank + 1]
		if thief.xp >= RANK_AT[thief.rank + 1]:
			thief.rank += 1
			feedback.emit("promote", thief.pos, Book.RANKS[thief.rank] + "!")


func _spawn_loot(at: Vector2, kind: String, amount: int) -> void:
	var item := Loot.new()
	item.kind = kind
	item.value = amount
	item.origin = at - Vector2(0, 64)
	item.life = 9.0 * (3 if "overtime" in gadgets else 1) * (2 if "relay" in synergies else 1)
	if kind == "chip":
		item.life = 5.0
	# Pile up near other loot when busy, but keep individual expiry and combo credit.
	for attempt in 6:
		item.target = Vector2(clampf(at.x + rng.randf_range(-256, 256), -half_width, half_width),
			rng.randf_range(255, minf(485, at.y - 111)))
		if absf(item.target.x) < 136:
			item.target.x = 136 if item.target.x >= 0 else -136
		var collision := false
		for old in loot:
			if item.target.distance_squared_to(old.target) < 94.0 * 94.0:
				item.target = old.target
				collision = true
				break
		if not collision:
			break
	loot.append(item)


func combo_bonus() -> float:
	if streak >= 20:
		return 2.0
	if streak >= 10:
		return 1.5
	return 1.2 if streak >= 5 else 1.0


func heat_level() -> int:
	return mini(4, floori(heat / 20.0))


func _collect(index: int) -> int:
	var item := loot[index]
	loot.remove_at(index)
	pickups += 1
	if item.kind == "chip":
		jackpot = 7.0
		feedback.emit("jackpot", item.position(), "Jackpot!  Double loot for 7s")
	if "hands" in gadgets and pickups % 20 == 0:
		item.kind = "diamond"
		item.value = maxi(1000, item.value)
	var rare := item.kind in Book.GEMS or item.kind == "goose"
	if rare:
		combo_until = elapsed + 3.0
	if streak_time <= 0:
		recent.clear()
	streak_time = 3.0 if elapsed < combo_until else 2.0
	while not recent.is_empty() and elapsed - recent[0] > streak_time:
		recent.pop_front()
	recent.append(elapsed)
	streak = recent.size()
	best_streak = maxi(best_streak, streak)
	if venue == Book.Venue.JEWELRY and item.kind in Book.GEMS and item.kind not in gems:
		gems.append(item.kind)
		if gems.size() == Book.GEMS.size():
			gems.clear()
			crown_time = 25.0
			feedback.emit("crown", PRIZE, "Crown Jewels!  Double gems for 25s")
	var bonus: float = Book.HEAT_BONUS[heat_level()] * combo_bonus()
	if "fence" in accomplices:
		bonus *= 1.15
	if "five" in synergies:
		bonus *= 1.25
	if "dirty" in gadgets and item.kind in ["cash", "coin"]:
		bonus *= 2
	if jackpot > 0:
		bonus *= 2
	var amount := roundi(item.value * bonus)
	cash += amount
	gross += amount
	if streak in [5, 10, 20]:
		feedback.emit("combo", item.position(), "%d combo!" % streak)
	_offer_gadgets()
	return amount


# Sweep the whole segment, including between touch samples on a fast swipe.
func sweep(start: Vector2, finish: Vector2) -> bool:
	if blocked():
		return false
	var radius := 106.0 if "magnet" in gadgets else 53.0
	var sums: Dictionary[Vector2, int] = {}
	var rare: Dictionary[Vector2, bool] = {}
	for i in range(loot.size() - 1, -1, -1):
		var item := loot[i]
		var at := item.position()
		var pt := Geometry2D.get_closest_point_to_segment(at, start, finish) if start != finish else start
		if at.distance_squared_to(pt) <= radius * radius:
			var p := item.target if item.age > 0.48 else at
			sums[p] = sums.get(p, 0) + _collect(i)
			if item.kind in Book.GEMS or item.kind == "goose":
				rare[p] = true
	for p in sums:
		feedback.emit("gem" if rare.has(p) else "coin", p, "+" + Book.money(sums[p]))
	return not sums.is_empty()


func _offer_gadgets() -> void:
	if not choices.is_empty() or gadgets.size() == Book.GADGET_AT.size():
		return
	if gross < Book.GADGET_AT[gadgets.size()]:
		return
	var remaining := Book.GADGETS.keys()
	for key in gadgets:
		remaining.erase(key)
	for i in 3:
		choices.append(remaining.pop_at(rng.randi_range(0, remaining.size() - 1)))


func choose(key: String) -> void:
	if key not in choices:
		return
	gadgets.append(key)
	choices.clear()
	if key == "jail":
		free_rescues = 3
	elif key == "smoke":
		smoke_cooldown = 0.0
	feedback.emit("gadget", PRIZE, Book.GADGETS[key].name)
	_offer_gadgets()


func _spawn_patrol(level: int, flank := 0.0) -> void:
	var guard := Patrol.new()
	var roll := rng.randf()
	if level >= 3 and roll < 0.42:
		guard.kind = "riot"
		guard.hp = 3
	elif level >= 2 and roll < 0.77:
		guard.kind = "drone"
	guard.face = flank if flank != 0 else (-1.0 if rng.randf() < 0.5 else 1.0)
	guard.pos = Vector2(-half_width * guard.face, rng.randf_range(BACK, FRONT))
	patrols.append(guard)
	if flank == 0:
		feedback.emit("warning", guard.pos, "Patrol!")
	else:
		guard.warning += 0.8


func _pursue(guard: Patrol, dt: float) -> void:
	guard.life -= dt
	if guard.life <= 0:
		patrols.erase(guard)
		return
	guard.warning = maxf(0, guard.warning - dt)
	guard.stun = maxf(0, guard.stun - dt)
	if guard.warning > 0 or guard.stun > 0 or smoke_left > 0:
		return
	var target: Thief
	var distance := INF
	for thief in crew:
		if thief.caught > 0 or thief.safe > 0:
			continue
		var d := guard.pos.distance_squared_to(thief.pos)
		if d < distance:
			target = thief
			distance = d
	if target == null:
		return
	var speed := 164.0 if guard.kind == "drone" else 93.0
	guard.face = signf(target.pos.x - guard.pos.x) if absf(target.pos.x - guard.pos.x) > 3 else guard.face
	guard.pos = guard.pos.move_toward(target.pos, speed * dt)
	guard.stride += dt * 10
	if guard.pos.distance_to(target.pos) < 46:
		patrols.erase(guard)
		target.caught = RESCUE_TIME
		if "lawyer" in accomplices and next_lawyer <= elapsed:
			next_lawyer = elapsed + 60
			_rescue(target, "Lawyer!")
		elif free_rescues > 0:
			free_rescues -= 1
			_rescue(target, "Key!")
		else:
			feedback.emit("capture", target.pos, "Help!")


func _rescue(thief: Thief, label: String) -> void:
	thief.caught = 0.0
	thief.safe = 6.0
	rescues += 1
	feedback.emit("rescue", thief.pos, label)


func interact(at: Vector2, allow_purchase := true) -> bool:
	if blocked():
		return false
	for thief in crew:
		if thief.caught <= 0:
			continue
		var label := Rect2(thief.pos - Vector2(66, 180), Vector2(132, 56))
		if label.has_point(at) or at.distance_to(thief.pos - Vector2(0, 62)) < 88:
			_rescue(thief, "Free!")
			return true
	for guard in patrols:
		var height := 90 if guard.kind == "drone" else 62
		var center := guard.pos - Vector2(0, height)
		var bell := guard.warning > 0 and at.distance_to(center - Vector2(0, 99)) < 45
		if bell or at.distance_to(center) < 86:
			guard.hp -= 1
			guard.stun = maxf(guard.stun, 0.65)
			if guard.hp == 0:
				patrols.erase(guard)
				stopped += 1
				if venue == Book.Venue.CASINO:
					_spawn_loot(guard.pos, "chip", 100)
				if "inside" in gadgets:
					_spawn_loot(guard.pos, "gold", 250)
			feedback.emit("bonk", guard.pos, "Poof!" if guard.hp == 0 else "Bonk!")
			return true
	if allow_purchase:
		for thief in crew:
			if thief.request <= 0 or thief.caught > 0 or thief.supply < 26:
				continue
			if at.distance_to(thief.pos - Vector2(0, 135)) < 60:
				if cash < thief.tip():
					feedback.emit("notice", at, "Not enough cash for a bonus")
				else:
					cash -= thief.tip()
					thief.happy = 30.0
					thief.request = 0.0
					feedback.emit("bonus", thief.pos, "2x haul!")
				return true
	return sweep(at, at)


func smoke() -> bool:
	if blocked() or smoke_cooldown > 0:
		return false
	smoke_left = 7.0
	smoke_cooldown = Book.SMOKE_TIME * (0.5 if "smoke" in gadgets else 1.0)
	feedback.emit("smoke", PRIZE, "Security blinded for 7s")
	return true


func buy_lock() -> bool:
	if blocked() or vault == 3 or cash < next_cost():
		return false
	cash -= next_cost()
	vault += 1
	feedback.emit("vault", PRIZE, job().prize + " secured!" if vault == 3 else "Lock %d cracked!" % vault)
	return true


func banked() -> int:
	return 0 if outcome == "busted" else floori(mini(gross, cash) * 0.35)


func infamy() -> int:
	if outcome == "busted":
		return 1 + vault if gross >= 750 else 0
	return floori(sqrt(gross / 600.0)) + floori(sqrt(banked() / 500.0)) + vault * 3 + (20 if vault == 3 else 0)


func extract() -> void:
	if not blocked():
		outcome = "grand" if vault == 3 else "escaped"


func _busted(why: String) -> void:
	reason = why
	outcome = "busted"


func blocked() -> bool:
	return not outcome.is_empty() or not choices.is_empty()


func _pressure(dt: float) -> void:
	heat = clampf(heat + 0.055 * dt, elapsed * MIN_HEAT_RATE, 100.0)
	var level := heat_level()
	if level == 4:
		if lockdown < 0:
			lockdown = 35.0 + (15.0 if "driver" in accomplices else 0.0)
			feedback.emit("lockdown", PRIZE, "Lockdown! Extract before time runs out")
		lockdown -= dt
		if lockdown <= 0:
			_busted("The vault went into lockdown.")
			return
	if level >= 1:
		next_patrol -= dt
		if next_patrol <= 0:
			_spawn_patrol(level)
			if level >= 3 and rng.randf() < (0.6 if level == 4 else 0.28):
				_spawn_patrol(level, -patrols[-1].face)
			next_patrol = [0.0, 18.0, 13.0, 8.5, 5.5][level] * rng.randf_range(0.85, 1.15)
	for i in range(patrols.size() - 1, -1, -1):
		_pursue(patrols[i], dt)


func _crew_events() -> void:
	if elapsed >= next_bonus:
		next_bonus += rng.randf_range(50, 78)
		var lead := _lead()
		if lead.rank > 0 and lead.caught <= 0 and lead.supply > 30:
			lead.request = 14.0
			feedback.emit("request", lead.pos, "Tap the bonus for 30s of double loot")
	if "mechanic" in accomplices and elapsed >= next_delivery:
		next_delivery += 45.0
		var thief := neediest()
		if thief != null:
			supply(thief.pos, true)
	if "recruiter" in accomplices and elapsed >= next_rookie:
		next_rookie += 75.0
		if crew.size() < Book.CREW_MAX:
			_join(Role.ROOKIE, _destination(), 1.5)
			feedback.emit("hire", crew.back().pos, "Free rookie!")


func step(dt: float) -> void:
	if blocked():
		return
	elapsed += dt
	streak_time = maxf(0, streak_time - dt)
	if streak_time == 0:
		streak = 0
	crown_time = maxf(0, crown_time - dt)
	jackpot = maxf(0, jackpot - dt)
	smoke_left = maxf(0, smoke_left - dt)
	smoke_cooldown = maxf(0, smoke_cooldown - dt)
	for i in range(bags.size() - 1, -1, -1):
		bags[i].life -= dt
		if bags[i].life <= 0:
			bags.remove_at(i)
	for i in range(crew.size() - 1, -1, -1):
		_work(crew[i], dt)
	if crew.is_empty():
		return
	_make_room(dt)
	_crew_events()
	_pressure(dt)
	if not outcome.is_empty():
		return
	for i in range(loot.size() - 1, -1, -1):
		var item := loot[i]
		item.age += dt
		if item.age >= item.life:
			loot.remove_at(i)
		elif "magpie" in accomplices and item.kind in Book.GEMS and item.age >= 2.0:
			var amount := _collect(i)
			feedback.emit("gem", item.position(), "+" + Book.money(amount))
