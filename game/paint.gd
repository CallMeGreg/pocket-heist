extends Node2D

const Game := preload("res://game/heist.gd")
const Book := preload("res://game/catalog.gd")
const Profile := preload("res://game/profile.gd")
const DISPLAY := preload("res://assets/fonts/LilitaOne.ttf")
const BODY := preload("res://assets/fonts/Nunito-ExtraBold.ttf")
const ATLAS := preload("res://assets/icons.png")
const PRIZES := [preload("res://assets/diamond.png"), preload("res://assets/slots.png")]
const ROOMS := [preload("res://assets/store/jewelry.png"), preload("res://assets/store/casino.png")]
const CHIP := preload("res://assets/chip.png")
const VAN := preload("res://assets/getaway.png")
const ICONS := [
	"coin", "cash", "gold", "ruby", "diamond", "emerald", "sapphire", "goose",
	"bag", "smoke", "van", "lock", "open", "key", "ticket", "star",
	"bolt", "coffee", "magnet", "ghost", "time", "crown", "eye", "bell",
	"hideout", "gear", "help", "book", "sound", "mute", "trophy", "badge",
	"pause", "play", "exit", "plus", "back", "check", "cross", "hand",
]
const CAST := {
	"rookie": preload("res://assets/cast/rookie.png"),
	"pickpocket": preload("res://assets/cast/pickpocket.png"),
	"burglar": preload("res://assets/cast/burglar.png"),
	"con": preload("res://assets/cast/con.png"),
	"hacker": preload("res://assets/cast/hacker.png"),
	"jewel": preload("res://assets/cast/jewel.png"),
	"guard": preload("res://assets/cast/guard.png"),
	"riot": preload("res://assets/cast/riot.png"),
	"drone": preload("res://assets/cast/drone.png"),
}
const INK := Color("10112c")
const PANEL := Color("232750")
const LIGHT := Color("474e88")
const CREAM := Color("fff5d8")
const GOLD := Color("ffcf47")
const MINT := Color("52f6bf")
const ICE := Color("80e9ff")
const RED := Color("ff6b6b")
const MUTED := Color("b7c3e6")

var profile: Profile
var run: Game
var half := 760.0
var top := 23.0
var bottom := 872.0
var frame_height := 900.0
var clock := 0.0
var _boxes := {}
var _halo: GradientTexture2D


func _ready() -> void:
	_halo = GradientTexture2D.new()
	_halo.width = 128
	_halo.height = 128
	_halo.fill = GradientTexture2D.FILL_RADIAL
	_halo.fill_from = Vector2(0.5, 0.5)
	_halo.fill_to = Vector2(1, 0.5)
	_halo.gradient = Gradient.new()
	_halo.gradient.offsets = PackedFloat32Array([0, 0.36, 1])
	_halo.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.56), Color(1, 1, 1, 0)])


func title_scale() -> float:
	return clampf(half / 790.0, 0.73, 1.06)


func title_x() -> float:
	return 0.0 if poster() else -379 * title_scale()


func poster() -> bool:
	return frame_height >= 1160.0


func box(center: Vector2, w: float, h: float, radius: int, color: Color,
		border := Color.TRANSPARENT, weight := 0) -> void:
	var key := [radius, color, border, weight]
	if not _boxes.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(radius)
		style.corner_detail = 12
		style.border_color = border
		style.set_border_width_all(weight)
		_boxes[key] = style
	var size := Vector2(w, h)
	draw_style_box(_boxes[key], Rect2(center - size * 0.5, size))


func picture(tex: Texture2D, center: Vector2, size: Vector2, tint := Color.WHITE) -> void:
	draw_texture_rect(tex, Rect2(center - size * 0.5, size), false, tint)


func glow(at: Vector2, diameter: float, color: Color) -> void:
	picture(_halo, at, Vector2.ONE * diameter, color)


func icon(key: String, at: Vector2, size: float, angle := 0.0, color := Color.WHITE) -> void:
	if key == "chip":
		picture(CHIP, at, Vector2.ONE * size, color)
		return
	var i := ICONS.find(key)
	if i < 0:
		push_error("Unknown icon: " + key)
		return
	var src := Rect2(Vector2(i % 8, floori(i / 8.0)) * 192 + Vector2(8, 8), Vector2(176, 176))
	if angle != 0:
		draw_set_transform(at, angle)
		at = Vector2.ZERO
	draw_texture_rect_region(ATLAS, Rect2(at - Vector2.ONE * size * 0.5, Vector2.ONE * size), src, color)
	if angle != 0:
		draw_set_transform(Vector2.ZERO)


func character(key: String, feet: Vector2, size: float, frame := 0, face := 1.0,
		bob := 0.0, angle := 0.0, tint := Color.WHITE) -> void:
	draw_set_transform(feet, angle, Vector2(face, 1.0))
	draw_texture_rect_region(CAST[key], Rect2(-size / 2, -size * 0.969 + bob, size, size - bob),
		Rect2(frame * 256, 0, 256, 256), tint)
	draw_set_transform(Vector2.ZERO)


func line(s: String, at: Vector2, px: int, color := CREAM, max_width := 0.0,
		font: Font = DISPLAY, outline := 0) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if max_width > 0 and w > max_width:
		px = maxi(1, floori(px * max_width / w))
		w = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var point := (at + Vector2(-w, font.get_ascent(px) - font.get_descent(px)) * 0.5).round()
	if outline:
		draw_string_outline(font, point, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, outline, INK)
	draw_string(font, point, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


func copy(s: String, center: Vector2, width: float, px := 25, color := MUTED) -> void:
	var height := BODY.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_CENTER, width, px).y
	var p := center + Vector2(-width * 0.5, BODY.get_ascent(px) - height * 0.5)
	draw_multiline_string(BODY, p.round(), s, HORIZONTAL_ALIGNMENT_CENTER, width, px, -1, color)


func sparkle(at: Vector2, radius: float, color := Color.WHITE) -> void:
	if radius < 1.0:
		return
	var x := Vector2.RIGHT * radius
	var y := Vector2.DOWN * radius * 1.35
	draw_colored_polygon(PackedVector2Array([at - x, at - (x + y) * 0.18, at - y,
		at + (x - y) * 0.18, at + x, at + (x + y) * 0.18, at + y, at + (y - x) * 0.18]), color)


func shadow(at: Vector2, size: Vector2, opacity := 0.4) -> void:
	draw_set_transform(at, 0, size * 0.5)
	draw_circle(Vector2.ZERO, 1, Color(0.025, 0.018, 0.105, opacity))
	draw_set_transform(Vector2.ZERO)
