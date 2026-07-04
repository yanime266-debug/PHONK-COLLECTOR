extends PanelContainer

signal equip_requested(phonk_id)

@onready var phonk_emoji  = $CardContent/PhonkEmoji
@onready var phonk_name   = $CardContent/PhonkName
@onready var phonk_rarity = $CardContent/PhonkRarity
@onready var phonk_level  = $CardContent/PhonkLevel

var phonk_id: int       = -1
var is_discovered: bool = false

func setup(phonk_data: Dictionary, discovered: bool, level: int, is_equipped: bool) -> void:
	phonk_id      = phonk_data["id"]
	is_discovered = discovered

	if discovered:
		var img_path = "res://assets/images/phonks/phonk_%d.png" % phonk_data["id"]
		if phonk_emoji is TextureRect:
			phonk_emoji.texture = load(img_path) if ResourceLoader.exists(img_path) else null
		else:
			phonk_emoji.text = phonk_data["emoji"]

		phonk_name.text   = phonk_data["name"]
		phonk_rarity.text = phonk_data["rarity"]
		phonk_rarity.add_theme_color_override("font_color", phonk_data["color"])
		phonk_level.text  = "Lv.%d" % level
		modulate          = Color(1, 1, 1, 1)

		if is_equipped:
			add_theme_stylebox_override("panel", _make_equipped_style())
	else:
		# Phonk non découverte — TextureRect ne supporte pas le texte
		if phonk_emoji is TextureRect:
			phonk_emoji.texture = null
		# Si c'est encore un Label on met le ?
		elif phonk_emoji is Label:
			phonk_emoji.text = "❓"

		phonk_name.text   = "???"
		phonk_rarity.text = "?"
		phonk_level.text  = ""
		modulate          = Color(1, 1, 1, 0.35)

func _gui_input(event: InputEvent) -> void:
	if is_discovered and event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			emit_signal("equip_requested", phonk_id)

func _make_equipped_style() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color     = Color(0.54, 0.36, 0.97, 0.2)
	style.border_color = Color(0.54, 0.36, 0.97, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	return style
