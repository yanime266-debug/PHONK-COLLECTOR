extends PanelContainer

signal open_requested(crystal_id)

@onready var emoji_label = $CardContent/EmojiLabel
@onready var name_label  = $CardContent/NameLabel
@onready var count_label = $CardContent/CountLabel
@onready var open_btn    = $CardContent/OpenBtn

var crystal_id: String = ""

func setup(crystal_data: Dictionary, count: int) -> void:
	crystal_id        = crystal_data["id"]
	emoji_label.text  = crystal_data["emoji"]
	name_label.text   = crystal_data["name"]
	count_label.text  = "x%d" % count
	open_btn.disabled = count <= 0
	# Déconnecte d'abord au cas où
	if open_btn.pressed.is_connected(_on_open_pressed):
		open_btn.pressed.disconnect(_on_open_pressed)
	open_btn.pressed.connect(_on_open_pressed)

func _on_open_pressed() -> void:
	emit_signal("open_requested", crystal_id)
