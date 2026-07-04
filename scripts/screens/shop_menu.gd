extends Control

const ShopItemCardScene = preload("res://scenes/components/shop_item_card.tscn")

var current_tab: String = "crystals"

@onready var money_label    = $MainLayout/ShopHeader/HeaderContent/WalletRow/MoneyLabel
@onready var aura_label     = $MainLayout/ShopHeader/HeaderContent/WalletRow/AuraLabel
@onready var points_label   = $MainLayout/ShopHeader/HeaderContent/WalletRow/PointsLabel
@onready var tab_crystals   = $MainLayout/TabsRow/TabCrystals
@onready var tab_packs      = $MainLayout/TabsRow/TabPacks
@onready var tab_boosters   = $MainLayout/TabsRow/TabBoosters
@onready var tab_daily      = $MainLayout/TabsRow/TabDaily
@onready var items_grid     = $MainLayout/ScrollContainer/MarginContainer/ItemsGrid
@onready var booster_banner = $MainLayout/BoosterBanner
@onready var booster_label  = $MainLayout/BoosterBanner/BoosterLabel

func _ready() -> void:
	# Force le MainLayout à couvrir tout l'écran disponible
	$MainLayout.set_anchor_and_offset(SIDE_TOP,    0, 0)
	$MainLayout.set_anchor_and_offset(SIDE_BOTTOM, 1, 0)
	$MainLayout.set_anchor_and_offset(SIDE_LEFT,   0, 0)
	$MainLayout.set_anchor_and_offset(SIDE_RIGHT,  1, 0)

	tab_crystals.pressed.connect(_on_tab_pressed.bind("crystals"))
	tab_packs.pressed.connect(_on_tab_pressed.bind("packs"))
	tab_boosters.pressed.connect(_on_tab_pressed.bind("boosters"))
	tab_daily.pressed.connect(_on_tab_pressed.bind("daily"))

	PlayerData.data_changed.connect(_update_wallet)
	ShopManager.daily_refreshed.connect(_on_daily_refreshed)
	ShopManager.booster_started.connect(_on_booster_started)

	_update_wallet()
	_update_tab_buttons()
	_load_tab("crystals")
	_check_booster()

func _exit_tree() -> void:
	if PlayerData.data_changed.is_connected(_update_wallet):
		PlayerData.data_changed.disconnect(_update_wallet)
	if ShopManager.daily_refreshed.is_connected(_on_daily_refreshed):
		ShopManager.daily_refreshed.disconnect(_on_daily_refreshed)
	if ShopManager.booster_started.is_connected(_on_booster_started):
		ShopManager.booster_started.disconnect(_on_booster_started)

func _process(_delta: float) -> void:
	if current_tab == "daily":
		tab_daily.text = "🔥 " + ShopManager.get_daily_timer_text()

func _on_tab_pressed(tab: String) -> void:
	current_tab = tab
	_update_tab_buttons()
	_load_tab(tab)

func _update_tab_buttons() -> void:
	tab_crystals.modulate = Color(1,1,1,1) if current_tab == "crystals" else Color(1,1,1,0.5)
	tab_packs.modulate    = Color(1,1,1,1) if current_tab == "packs"    else Color(1,1,1,0.5)
	tab_boosters.modulate = Color(1,1,1,1) if current_tab == "boosters" else Color(1,1,1,0.5)
	tab_daily.modulate    = Color(1,1,1,1) if current_tab == "daily"    else Color(1,1,1,0.5)

func _load_tab(tab: String) -> void:
	for child in items_grid.get_children():
		child.queue_free()

	var items = []
	match tab:
		"crystals":  items = ShopManager.SHOP_ITEMS["crystals"]
		"packs":     items = ShopManager.SHOP_ITEMS["packs"]
		"boosters":  items = ShopManager.SHOP_ITEMS["boosters"]
		"daily":     items = ShopManager.daily_offers

	for item in items:
		var card = ShopItemCardScene.instantiate()
		items_grid.add_child(card)
		card.setup(item)
		card.purchase_requested.connect(_on_purchase)

func _on_purchase(item: Dictionary) -> void:
	_load_tab(current_tab)
	_show_toast("✅ " + item["name"] + " acheté !")

func _update_wallet() -> void:
	money_label.text  = _fmt(PlayerData.money)
	aura_label.text   = _fmt(PlayerData.aura)
	points_label.text = str(PlayerData.aura_points)

func _check_booster() -> void:
	var now = Time.get_unix_time_from_system()
	if now < PlayerData.boost_end_time:
		booster_banner.visible = true
		var remaining = int(PlayerData.boost_end_time - now)
		booster_label.text = "⚡ Booster x%.0f actif — %dm%ds" % [
			PlayerData.boost_multiplier,
			remaining / 60,
			remaining % 60
		]
	else:
		booster_banner.visible = false

func _on_booster_started(mult: float, duration: int) -> void:
	booster_banner.visible = true
	booster_label.text = "⚡ Booster x%.0f actif — %dm !" % [mult, duration / 60]

func _on_daily_refreshed() -> void:
	if current_tab == "daily":
		_load_tab("daily")

func _show_toast(message: String) -> void:
	var label = Label.new()
	label.text = message
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 13)
	label.position = Vector2(40, 100)
	label.z_index  = 100
	add_child(label)
	var tween = create_tween()
	tween.tween_property(label, "position", Vector2(40, 70), 0.4)
	tween.tween_interval(1.5)
	tween.tween_property(label, "modulate", Color(1,1,1,0), 0.4)
	await tween.finished
	label.queue_free()

func _fmt(n: float) -> String:
	if n >= 1_000_000_000: return "%.1fB" % (n / 1_000_000_000.0)
	elif n >= 1_000_000:   return "%.1fM" % (n / 1_000_000.0)
	elif n >= 1_000:       return "%.1fK" % (n / 1_000.0)
	else:                  return str(int(n))
