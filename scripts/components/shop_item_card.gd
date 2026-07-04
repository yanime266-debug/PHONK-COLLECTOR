extends PanelContainer

signal purchase_requested(item)

@onready var item_emoji    = $CardContent/TopRow/ItemEmoji
@onready var rarity_label  = $CardContent/TopRow/RarityLabel
@onready var item_name     = $CardContent/ItemName
@onready var item_desc     = $CardContent/ItemDesc
@onready var discount_label= $CardContent/DiscountLabel
@onready var buy_btn       = $CardContent/BuyBtn

var item_data: Dictionary = {}

func setup(data: Dictionary) -> void:
	item_data = data

	item_emoji.text   = data.get("emoji", "❓")
	item_name.text    = data.get("name", "")
	item_desc.text    = data.get("desc", "")

	var rarity = data.get("rarity", "Common")
	rarity_label.text = rarity
	rarity_label.add_theme_color_override("font_color", ShopManager.get_rarity_color(rarity))

	# Réduction
	if data.get("daily", false) and data.has("discount"):
		discount_label.visible = true
		discount_label.text    = "-%d%% 🔥" % data["discount"]
		discount_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	else:
		discount_label.visible = false

	# Prix
	var icon = ShopManager.get_cost_icon(data.get("cost_type", "gold"))
	buy_btn.text = "%s %s" % [icon, _fmt(data.get("cost", 0))]

	if buy_btn.pressed.is_connected(_on_buy_pressed):
		buy_btn.pressed.disconnect(_on_buy_pressed)
	buy_btn.pressed.connect(_on_buy_pressed)

	_update_btn()

func _update_btn() -> void:
	buy_btn.disabled = not ShopManager.can_afford(item_data)

func _on_buy_pressed() -> void:
	var success = ShopManager.buy_item(item_data)
	if success:
		emit_signal("purchase_requested", item_data)
		_update_btn()

func _fmt(n) -> String:
	var f = float(n)
	if f >= 1_000_000_000: return "%.1fB" % (f / 1_000_000_000.0)
	elif f >= 1_000_000:   return "%.1fM" % (f / 1_000_000.0)
	elif f >= 1_000:       return "%.1fK" % (f / 1_000.0)
	else:                  return str(int(f))
