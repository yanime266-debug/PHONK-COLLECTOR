extends Control

const SCREENS = {
	"home":       "res://scenes/screens/home.tscn",
	"crystals":   "res://scenes/screens/crystals.tscn",
	"collection": "res://scenes/screens/collection.tscn",
	"shop":       "res://scenes/screens/shop_menu.tscn",
	"pass":       "res://scenes/screens/pass_menu.tscn",
	"profile":    "res://scenes/screens/profile.tscn",
}

var current_screen: Node        = null
var current_screen_name: String = ""

@onready var screen_container  = $ScreenContainer
@onready var money_label       = $Header/HeaderContent/Currencies/MoneyLabel
@onready var aura_points_label = $Header/HeaderContent/Currencies/AuraPointsLabel
@onready var btn_home          = $BottomNav/NavButtons/BtnHome
@onready var btn_crystals      = $BottomNav/NavButtons/BtnCrystals
@onready var btn_collection    = $BottomNav/NavButtons/BtnCollection
@onready var btn_shop          = $BottomNav/NavButtons/BtnShop
@onready var btn_pass          = $BottomNav/NavButtons/BtnPass
@onready var btn_profile       = $BottomNav/NavButtons/BtnProfile

func _ready() -> void:
	screen_container.set_anchor_and_offset(SIDE_TOP,    0, 64)
	screen_container.set_anchor_and_offset(SIDE_BOTTOM, 1, -90)
	screen_container.set_anchor_and_offset(SIDE_LEFT,   0, 0)
	screen_container.set_anchor_and_offset(SIDE_RIGHT,  1, 0)

	btn_home.pressed.connect(_on_nav_pressed.bind("home"))
	btn_crystals.pressed.connect(_on_nav_pressed.bind("crystals"))
	btn_collection.pressed.connect(_on_nav_pressed.bind("collection"))
	btn_shop.pressed.connect(_on_nav_pressed.bind("shop"))
	btn_pass.pressed.connect(_on_nav_pressed.bind("pass"))
	btn_profile.pressed.connect(_on_nav_pressed.bind("profile"))

	PlayerData.data_changed.connect(_update_currencies)
	PassManager.level_up.connect(_on_level_up)

	_load_screen("home")
	_update_currencies()

func _process(delta: float) -> void:
	PlayerData.add_accumulated(delta)

func _on_nav_pressed(screen_name: String) -> void:
	_load_screen(screen_name)

func _load_screen(screen_name: String) -> void:
	if current_screen_name == screen_name:
		return
	if current_screen != null:
		current_screen.queue_free()
		current_screen = null
	var scene = load(SCREENS[screen_name])
	if scene == null:
		push_error("Scène introuvable : " + SCREENS[screen_name])
		return
	current_screen = scene.instantiate()
	screen_container.add_child(current_screen)
	current_screen_name = screen_name
	_update_nav_buttons(screen_name)

func _update_nav_buttons(active: String) -> void:
	var buttons = {
		"home":       btn_home,
		"crystals":   btn_crystals,
		"collection": btn_collection,
		"shop":       btn_shop,
		"pass":       btn_pass,
		"profile":    btn_profile,
	}
	for key in buttons:
		if key == active:
			buttons[key].modulate = Color(1, 1, 1, 1)
		else:
			buttons[key].modulate = Color(1, 1, 1, 0.45)

func _update_currencies() -> void:
	money_label.text       = _format_number(PlayerData.money)
	aura_points_label.text = _format_number(PlayerData.aura_points)

func load_opening(crystal_id: String) -> void:
	if current_screen != null:
		current_screen.queue_free()
		current_screen = null
	await get_tree().process_frame
	var scene = load("res://scenes/screens/opening.tscn")
	if scene == null:
		push_error("opening.tscn introuvable")
		return
	current_screen = scene.instantiate()
	current_screen.crystal_id = crystal_id
	screen_container.add_child(current_screen)
	current_screen_name = "opening"
	_update_nav_buttons("")

func go_to_screen(screen_name: String) -> void:
	_load_screen(screen_name)

func _on_level_up(new_level: int, reward: Dictionary) -> void:
	var notif = Label.new()
	notif.text = "🎉 Pass Niveau %d ! %s" % [new_level, reward.get("label", "")]
	notif.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notif.add_theme_font_size_override("font_size", 14)
	notif.position = Vector2(40, 80)
	notif.z_index  = 100
	add_child(notif)
	var tween = create_tween()
	tween.tween_property(notif, "position", Vector2(40, 50), 0.5)
	tween.tween_interval(2.0)
	tween.tween_property(notif, "modulate", Color(1, 1, 1, 0), 0.5)
	await tween.finished
	notif.queue_free()

func _format_number(n: float) -> String:
	if n >= 1_000_000_000: return "%.1fB" % (n / 1_000_000_000.0)
	elif n >= 1_000_000:   return "%.1fM" % (n / 1_000_000.0)
	elif n >= 1_000:       return "%.1fK" % (n / 1_000.0)
	else:                  return str(int(n))
