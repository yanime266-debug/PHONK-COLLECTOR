extends PanelContainer

signal buy_requested(crystal_id)

@onready var item_emoji = $ItemContent/ItemEmoji
@onready var item_name  = $ItemContent/ItemName
@onready var item_desc  = $ItemContent/ItemDesc
@onready var buy_btn    = $ItemContent/BuyBtn

var crystal_id: String = ""

func setup(crystal_data: Dictionary) -> void:
	crystal_id = crystal_data["id"]

	item_emoji.text = crystal_data["emoji"]
	item_name.text  = crystal_data["name"] + " Crystal"

	item_desc.text = _get_desc(crystal_data["id"])

	var icon = _get_icon(crystal_data["cost_type"])
	buy_btn.text = "%s %d" % [icon, crystal_data["cost"]]

	if buy_btn.pressed.is_connected(_on_buy_pressed):
		buy_btn.pressed.disconnect(_on_buy_pressed)
	buy_btn.pressed.connect(_on_buy_pressed)

	_update_btn()

func _get_icon(cost_type: String) -> String:
	match cost_type:
		"aura":        return "✦"
		"aura_points": return "⭐"
		_:             return "💰"

func _update_btn() -> void:
	var crystal = GameData.get_crystal(crystal_id)
	if crystal.is_empty():
		return
	match crystal["cost_type"]:
		"gold":
			buy_btn.disabled = PlayerData.money < crystal["cost"]
		"aura":
			buy_btn.disabled = PlayerData.aura < crystal["cost"]
		"aura_points":
			buy_btn.disabled = PlayerData.aura_points < crystal["cost"]

func _on_buy_pressed() -> void:
	var success = PlayerData.buy_crystal(crystal_id)
	if success:
		emit_signal("buy_requested", crystal_id)
		_update_btn()

func _get_desc(id: String) -> String:
	match id:
		"basic": return "Common → Epic"
		"rare":  return "Rare → Legendary"
		"epic":  return "Epic → Cosmic"
		"aura":  return "Mythic → Secret ⭐100 pts"
		_:       return ""
