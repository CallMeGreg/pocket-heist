extends RefCounted

const Game := preload("res://game/heist.gd")
const Book := preload("res://game/catalog.gd")
const VERSION := 2
const ENTITIES := {
	"crew": Game.Thief, "loot": Game.Loot, "bags": Game.Bag, "patrols": Game.Patrol,
}

var helpers: Array[String] = ["driver", "fence", "mechanic"]
var unlocked: Array[String] = ["driver", "fence", "mechanic", "lawyer"]
var handbook: Array[String] = []
var learned: Array[String] = []
var music := true
var sound := true
var haptics := true
var reduced_motion := false
var bank := 0
var infamy := 0
var jobs := 0
var diamonds := 0
var slots := 0
var best := 0
var active: Game

var path: String
var error := ""
var read_only := false


func _init(save_path := "") -> void:
	var edition := "production"
	if OS.has_feature("playtest"):
		edition = "playtest"
	elif OS.has_feature("editor"):
		edition = "editor"
	path = save_path if not save_path.is_empty() else "user://%s.save" % edition


func settle() -> void:
	if active == null or active.outcome.is_empty():
		return
	bank += active.banked()
	infamy += active.infamy()
	jobs += 1
	if active.outcome == "grand" and active.venue == Book.Venue.CASINO:
		slots += 1
	elif active.outcome == "grand":
		diamonds += 1
	best = maxi(best, active.banked())
	for key in active.discovered:
		if key not in handbook:
			handbook.append(key)
	active = null
	save()


func equip(key: String) -> String:
	if key not in unlocked:
		var cost: int = Book.ACCOMPLICES[key].cost
		if cost > infamy:
			return "Earn %d more Infamy to unlock" % (cost - infamy)
		infamy -= cost
		unlocked.append(key)
		save()
		return Book.ACCOMPLICES[key].name + " unlocked!"
	if key in helpers:
		helpers.erase(key)
	elif helpers.size() == 3:
		return "Deselect a helper to make room"
	else:
		helpers.append(key)
	save()
	return ""


# Store only values, never serialized objects or file-supplied script names.
# The four object arrays are reconstructed from the fixed types above.
static func _fields(obj: Object) -> Array[String]:
	var names: Array[String] = []
	for field in obj.get_property_list():
		if not (field.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) or field.type == TYPE_OBJECT:
			continue
		if obj is Game and field.name in ENTITIES:
			continue
		if field.name in ["path", "read_only", "error"]:
			continue
		names.append(field.name)
	return names


static func _values(obj: Object) -> Dictionary:
	var result := {}
	for key in _fields(obj):
		result[key] = obj.get(key)
	return result


static func _restore(obj: Object, data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key in _fields(obj):
		var before: Variant = obj.get(key)
		if not data.has(key) or typeof(before) != typeof(data[key]):
			return false
		if before is Array:
			for item in data[key]:
				if typeof(item) != before.get_typed_builtin():
					return false
			before.assign(data[key])
		else:
			obj.set(key, data[key])
	return true


func _snapshot() -> Dictionary:
	var state := {"version": VERSION, "profile": _values(self)}
	if active != null:
		state.run = _values(active)
		state.rng = active.rng.state
		for group in ENTITIES:
			state.run[group] = active.get(group).map(_values)
	return state


func _resume(data: Variant) -> bool:
	if not data is Dictionary or not data.get("profile") is Dictionary:
		return false
	if data.get("version") == 1:
		data.profile.slots = 0
		if data.get("run") is Dictionary:
			data.run.venue = Book.Venue.JEWELRY
			data.run.jackpot = 0.0
		data.version = VERSION
	if data.get("version") != VERSION:
		return false
	if not _restore(self, data.get("profile")):
		return false
	if not data.has("run"):
		return true
	var game := Game.new()
	if not _restore(game, data.run) or not data.get("rng") is int:
		return false
	for group in ENTITIES:
		if not data.run.get(group) is Array:
			return false
		var items: Array = game.get(group)
		items.clear()
		for entry in data.run[group]:
			var obj: RefCounted = ENTITIES[group].new()
			if not _restore(obj, entry):
				return false
			items.append(obj)
	if game.crew.is_empty() or game.half_width <= 0 or not game.outcome.is_empty():
		return false
	if game.venue < 0 or game.venue >= Book.JOBS.size() or game.vault not in range(4):
		return false
	if game.venue == Book.Venue.CASINO and diamonds < 1:
		return false
	if game.counts.size() != Book.ROLES.size() or game.gadgets.size() > Book.GADGET_AT.size():
		return false
	for thief in game.crew:
		if thief.role not in range(Book.ROLES.size()) or thief.rank not in range(Book.RANKS.size()):
			return false
	for guard in game.patrols:
		if guard.kind not in ["guard", "drone", "riot"]:
			return false
	for item in game.loot:
		if item.kind not in Book.GEMS and item.kind not in ["coin", "cash", "gold", "goose", "chip"]:
			return false
	for key in game.choices + game.gadgets:
		if key not in Book.GADGETS:
			return false
	if game.choices.size() not in [0, 3]:
		return false
	game.rng.state = data.rng
	active = game
	return true


func load_save() -> void:
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or not _resume(file.get_var(false)):
		read_only = true
		error = "Can't read this save. Progress won't be written."
		push_error(error + " " + path)


func save() -> void:
	if read_only:
		return
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	var result := FileAccess.get_open_error()
	if file:
		file.store_var(_snapshot(), false)
		file.flush()
		result = file.get_error()
		file.close()
	if result == OK:
		result = DirAccess.rename_absolute(temp, path)
	if result != OK:
		error = "Progress not saved: " + error_string(result)
		push_error(error + " " + path)
	else:
		error = ""
