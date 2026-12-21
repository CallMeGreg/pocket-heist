extends SceneTree

const Game := preload("res://game/heist.gd")
const Book := preload("res://game/catalog.gd")
const Profile := preload("res://game/profile.gd")
const Main := preload("res://game/main.gd")

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_loot_and_gadgets()
	_crew_and_supplies()
	_capture_and_lockdown()
	_checkpoint_and_reward()
	_casino()
	_full_heist(Book.Venue.JEWELRY)
	_full_heist(Book.Venue.CASINO)
	_session_controls()
	print("Pocket Heist: %d failed checks" % failures)
	quit(1 if failures else 0)


func check(ok: bool, description: String) -> void:
	if not ok:
		failures += 1
		push_error(description)


func _loot_and_gadgets() -> void:
	var game := Game.new([], 101)
	for i in 5:
		var drop := Game.Loot.new()
		drop.origin = Vector2(120 * i - 260, 476)
		drop.value = 10
		game.loot.append(drop)
	game.sweep(Vector2(-450, 476), Vector2(450, 476))
	check(game.loot.is_empty() and game.gross == 52, "A fast sweep must hit intervening loot and pay the fifth-item bonus")
	for i in 130:
		game.step(1.0 / 60)
	check(game.streak == 0, "Combos must expire even without a new pickup")
	game.gross = 748
	game.sweep(game.loot[0].position(), game.loot[0].position())
	var unique := {}
	for key in game.choices:
		unique[key] = true
	check(unique.size() == 3, "An earnings milestone offers three different gadgets")
	var before := game.elapsed
	game.step(0.5)
	check(game.elapsed == before, "No theft or threat clock should advance during a choice")
	var choice := game.choices[0]
	game.choose(choice)
	check(choice in game.gadgets and not game.blocked(), "A gadget remains active after play resumes")


func _crew_and_supplies() -> void:
	var game := Game.new([], 102)
	var original := game.crew[0].pos
	check(game.recruit(Book.Role.ROOKIE), "The starting cash can recruit the third rookie")
	check(not game.recruit(Book.Role.JEWEL) and game.cash == 100, "An unaffordable hire cannot debit cash")
	check("small" in game.synergies, "The third rookie activates Small-Time Crime")
	game.crew[0].xp = 15
	for i in 60:
		game.step(1.0 / 60)
	check(game.crew[0].pos != original and game.crew[0].rank == 1, "Autonomous movement and promotion")
	var thief := game.crew[0]
	thief.supply = 0.0
	var work := thief.work
	game.step(0.25)
	check(thief.work == work, "An empty thief stops stealing")
	game.supply(thief.pos)
	game.step(0.25)
	check(thief.work < work and game.bags[0].doses == 2, "A bag restores a worker and keeps its other refills")
	thief.supply = 0
	thief.hungry = Game.QUIT_TIME - 0.01
	game.bags.clear()
	game.step(0.02)
	check("small" not in game.synergies and "small" in game.discovered, "Losing a thief removes the bonus, not the discovery")


func _capture_and_lockdown() -> void:
	var game := Game.new([], 103)
	var thief := game.crew[0]
	thief.safe = 0
	var guard := Game.Patrol.new()
	guard.warning = 0
	guard.pos = thief.pos
	game.patrols.append(guard)
	game.step(0.01)
	check(thief.caught > 0 and game.patrols.is_empty(), "A guard in reach captures a thief")
	game.interact(thief.pos - Vector2(0, 62))
	check(thief.caught == 0 and thief.safe > 0, "Popping a bubble gives a brief escape window")
	for member in game.crew:
		member.caught = 0.02
	game.step(0.03)
	check(game.outcome == "busted", "The last expired rescue ends the run")
	var timed := Game.new(["driver"], 104)
	timed.heat = 80
	timed.step(0.1)
	check(timed.lockdown > 49, "The Driver extends the final extraction window")
	timed.lockdown = 0.1
	timed.step(0.2)
	timed.extract()
	check(timed.outcome == "busted" and timed.banked() == 0, "A late extraction can't overwrite a bust")


func _checkpoint_and_reward() -> void:
	var path := "user://check-%d.save" % OS.get_process_id()
	var data := Profile.new(path)
	var game := Game.new(["lawyer", "fence"], 105)
	game.recruit(0)
	game.heat = 25
	for i in 120:
		game.step(1.0 / 60)
	game.supply(game.crew[1].pos)
	game.crew[0].caught = 3.0
	data.active = game
	data.save()
	var saved := Profile.new(path)
	saved.load_save()
	check(saved.active != null and saved.error.is_empty(), "A suspended run can be loaded")
	if saved.active != null:
		var restored := saved.active
		check(restored.loot.size() == game.loot.size() and restored.patrols.size() == 1 and restored.bags.size() == 1,
			"Save restores pickups, supplies and patrols")
		check(restored.crew[0].caught == 3.0 and restored.rng.state == game.rng.state, "Save preserves timers and future randomness")
		restored.cash = 50100
		restored.gross = 51000
		for i in 3:
			check(restored.buy_lock(), "All three vault purchases are reachable")
		check(not restored.buy_lock() and restored.cash == 100, "A fourth purchase cannot spend more")
		restored.extract()
		saved.settle()
		saved.settle()
		var next := Profile.new(path)
		next.load_save()
		check(next.active == null and next.diamonds == 1 and next.bank == 35, "A grand heist banks exactly once across relaunch")
		check("small" in next.handbook and next.infamy >= 12, "Discoveries and Infamy survive settlement")
		next.equip("magpie")
		check("magpie" in next.unlocked and next.helpers.size() == 3, "Unlocking doesn't silently replace equipped helpers")
	DirAccess.remove_absolute(path)


func _casino() -> void:
	var game := Game.new([], 106, Book.Venue.CASINO)
	var guard := Game.Patrol.new()
	guard.pos = Vector2(450, 620)
	game.patrols.append(guard)
	game.interact(guard.pos - Vector2(0, 62))
	check(game.loot.size() == 1 and game.loot[0].kind == "chip", "A stopped casino patrol opens a jackpot opportunity")
	game.sweep(game.loot[0].position(), game.loot[0].position())
	check(game.gross == 200 and game.jackpot > 0, "Grabbing a jackpot chip doubles the payout")
	for i in 80:
		game.step(0.1)
	check(game.jackpot == 0, "Jackpot payouts are temporary")


func _full_heist(venue: int) -> void:
	var game := Game.new(["driver", "fence", "mechanic"], 19, venue)
	var roles := [0, 1, 2, 3, 4, 5, 1, 0, 5, 2]
	for i in 9000:
		game.step(0.1)
		if not game.choices.is_empty():
			game.choose(game.choices[0])
		if i % 15 == 0:
			for item in game.loot.duplicate():
				game.sweep(item.position(), item.position())
		if i % 10 == 0:
			for guard in game.patrols.duplicate():
				game.interact(guard.pos - Vector2(0, 62))
			for thief in game.crew:
				if thief.caught > 0:
					game.interact(thief.pos - Vector2(0, 62))
			var low := game.neediest()
			if low != null and low.supply < 22 and game.bags.is_empty():
				game.supply(low.pos)
			if game.hires < roles.size():
				game.recruit(roles[game.hires])
			elif game.vault < 3:
				game.buy_lock()
		if game.lockdown > 0 or game.outcome != "":
			break
	game.extract()
	check(game.outcome == "grand" and game.stopped > 0, "A player can fund the prize from actual drops and escape lockdown")


func _session_controls() -> void:
	var app := Main.new()
	app.size = Vector2(1600, 900)
	app.profile.path = "user://session-check-%d.save" % OS.get_process_id()
	root.add_child(app)
	app._activate("start")
	var run := app.profile.active
	app._press(0, Vector2(-450, 640), true, false)
	app._drag(0, Vector2(300, 620))
	app._press(0, Vector2(300, 620), false, false)
	check(run.cash == 200 and run.bags.is_empty(), "Dragging over an empty room must not buy supplies")
	app._press(1, Vector2(-340, 635), true, false)
	app._press(1, Vector2(-340, 635), false, false)
	check(run.cash == 190 and run.bags.size() == 1, "A tap buys only one bag")
	run.crew[0].request = 4.0
	var offer := run.crew[0].pos - Vector2(0, 135)
	app._press(2, offer, true, false)
	app._drag(2, offer + Vector2(130, 0))
	app._press(2, offer + Vector2(130, 0), false, false)
	check(run.cash == 190 and run.crew[0].request > 0, "A swipe beginning on a bonus must not spend money")
	app._activate("pause")
	app._physics_process(1.0)
	check(run.elapsed == 0, "A paused mobile game must not advance")
	app._activate("home")
	app._activate("start")
	check(app.profile.active == run and run.cash == 190, "Returning from the title resumes the saved heist")
	app._activate("extract")
	app._activate("confirm")
	check(app.profile.active == null and app.profile.jobs == 1, "Save the result before the getaway animation")
	app._activate("skip")
	app._activate("start")
	check(app.profile.active != run and app.profile.active.cash == 200, "Skip and replay must start a clean run")
	if AudioServer.get_driver_name() == "Dummy":
		check(AudioServer.is_bus_mute(0) and not app.sound.music.playing, "Playtest music must stay muted on resume")
		for voice in app.sound.voices:
			check(not voice.playing, "Playtest effects must be silent too")
		check(app.profile.music and app.profile.sound, "Session mute must not change player preferences")
	DirAccess.remove_absolute(app.profile.path)
	app.free()
