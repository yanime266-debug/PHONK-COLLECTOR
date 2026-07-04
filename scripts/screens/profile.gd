extends Control

@onready var avatar_emoji   = $ScrollContainer/MarginContainer/VBoxContainer/AvatarPanel/AvatarContent/AvatarEmoji
@onready var player_name_lb = $ScrollContainer/MarginContainer/VBoxContainer/AvatarPanel/AvatarContent/PlayerInfo/PlayerName
@onready var player_level   = $ScrollContainer/MarginContainer/VBoxContainer/AvatarPanel/AvatarContent/PlayerInfo/PlayerLevel
@onready var edit_name_btn  = $ScrollContainer/MarginContainer/VBoxContainer/AvatarPanel/AvatarContent/PlayerInfo/EditNameBtn

@onready var fav_emoji      = $ScrollContainer/MarginContainer/VBoxContainer/FavoritePanel/FavoriteContent/FavoriteEmoji
@onready var fav_name       = $ScrollContainer/MarginContainer/VBoxContainer/FavoritePanel/FavoriteContent/FavoriteInfo/FavoriteName
@onready var fav_rarity     = $ScrollContainer/MarginContainer/VBoxContainer/FavoritePanel/FavoriteContent/FavoriteInfo/FavoriteRarity

@onready var pass_level     = $ScrollContainer/MarginContainer/VBoxContainer/PassPanel/PassContent/PassLevel
@onready var pass_bar       = $ScrollContainer/MarginContainer/VBoxContainer/PassPanel/PassContent/PassBar
@onready var pass_xp        = $ScrollContainer/MarginContainer/VBoxContainer/PassPanel/PassContent/PassXP

@onready var stat_value1    = $ScrollContainer/MarginContainer/VBoxContainer/StatsPanel/StatsContent/StatRow1/StatValue1
@onready var stat_value2    = $ScrollContainer/MarginContainer/VBoxContainer/StatsPanel/StatsContent/StatRow2/StatValue2
@onready var stat_value3    = $ScrollContainer/MarginContainer/VBoxContainer/StatsPanel/StatsContent/StatRow3/StatValue3
@onready var stat_value4    = $ScrollContainer/MarginContainer/VBoxContainer/StatsPanel/StatsContent/StatRow4/StatValue4
@onready var stat_value5    = $ScrollContainer/MarginContainer/VBoxContainer/StatsPanel/StatsContent/StatRow5/StatValue5

var editing_name: bool = false

func _ready() -> void:
	PlayerData.data_changed.connect(_update_ui)
	edit_name_btn.pressed.connect(_on_edit_name_pressed)
	_update_ui()

func _exit_tree() -> void:
	if PlayerData.data_changed.is_connected(_update_ui):
		PlayerData.data_changed.disconnect(_update_ui)

func _update_ui() -> void:
	# Avatar — image de la Phonk équipée
	if PlayerData.equipped_id != -1:
		var img_path = "res://assets/images/phonks/phonk_%d.png" % PlayerData.equipped_id
		if avatar_emoji is TextureRect:
			if ResourceLoader.exists(img_path):
				avatar_emoji.texture = load(img_path)
			else:
				avatar_emoji.texture = null
		else:
			var phonk = GameData.get_phonk(PlayerData.equipped_id)
			avatar_emoji.text = phonk.get("emoji", "🎵")
	else:
		if avatar_emoji is TextureRect:
			avatar_emoji.texture = null

	player_name_lb.text = PlayerData.player_name
	var discovered      = PlayerData.get_discovered_count()
	var level           = max(1, int(discovered / 3.0) + 1)
	player_level.text   = "Niveau joueur %d" % level

	# Phonk équipée
	if PlayerData.equipped_id != -1:
		var phonk    = GameData.get_phonk(PlayerData.equipped_id)
		var img_path = "res://assets/images/phonks/phonk_%d.png" % PlayerData.equipped_id
		if not phonk.is_empty():
			if fav_emoji is TextureRect:
				if ResourceLoader.exists(img_path):
					fav_emoji.texture = load(img_path)
				else:
					fav_emoji.texture = null
			else:
				fav_emoji.text = phonk["emoji"]
			fav_name.text   = phonk["name"]
			fav_rarity.text = phonk["rarity"]
			fav_rarity.add_theme_color_override("font_color", phonk["color"])
	else:
		if fav_emoji is TextureRect:
			fav_emoji.texture = null
		else:
			fav_emoji.text  = "🎵"
		fav_name.text   = "Aucune"
		fav_rarity.text = "—"

	# Pass Aura
	pass_level.text = "Niveau %d / %d" % [PlayerData.pass_level, PassManager.MAX_LEVEL]
	pass_bar.value  = int(PassManager.get_xp_progress() * 100)
	pass_xp.text    = "%d / %d XP" % [PlayerData.pass_xp, PassManager.XP_PER_LEVEL]

	# Stats
	stat_value1.text = "%d/%d" % [discovered, GameData.PHONKS.size()]
	stat_value2.text = _fmt(PlayerData.total_money_earned)
	stat_value3.text = str(PlayerData.total_crystals_opened)
	stat_value4.text = str(PlayerData.total_phonks_obtained)

	var max_lvl = 1
	for id in PlayerData.levels:
		if PlayerData.levels[id] > max_lvl:
			max_lvl = PlayerData.levels[id]
	stat_value5.text = "Lv.%d" % max_lvl if max_lvl > 1 else "—"

func _on_edit_name_pressed() -> void:
	if editing_name:
		return
	editing_name = true

	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.7)
	overlay.set_anchor_and_offset(SIDE_TOP,    0, 0)
	overlay.set_anchor_and_offset(SIDE_BOTTOM, 1, 0)
	overlay.set_anchor_and_offset(SIDE_LEFT,   0, 0)
	overlay.set_anchor_and_offset(SIDE_RIGHT,  1, 0)
	add_child(overlay)

	var panel = PanelContainer.new()
	panel.set_anchor_and_offset(SIDE_TOP,    0, 300)
	panel.set_anchor_and_offset(SIDE_BOTTOM, 0, 420)
	panel.set_anchor_and_offset(SIDE_LEFT,   0, 40)
	panel.set_anchor_and_offset(SIDE_RIGHT,  1, -40)
	add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title = Label.new()
	title.text = "Modifier le pseudo"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var name_input = LineEdit.new()
	name_input.text             = PlayerData.player_name
	name_input.placeholder_text = "Ton pseudo..."
	name_input.max_length       = 16
	vbox.add_child(name_input)

	var confirm_btn = Button.new()
	confirm_btn.text = "✅ Confirmer"
	confirm_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(confirm_btn)

	confirm_btn.pressed.connect(func():
		var new_name = name_input.text.strip_edges()
		if new_name.length() > 0:
			PlayerData.player_name = new_name
			PlayerData.save_game()
		overlay.queue_free()
		panel.queue_free()
		editing_name = false
		_update_ui()
	)

func _fmt(n: float) -> String:
	if n >= 1_000_000_000: return "%.1fB" % (n / 1_000_000_000.0)
	elif n >= 1_000_000:   return "%.1fM" % (n / 1_000_000.0)
	elif n >= 1_000:       return "%.1fK" % (n / 1_000.0)
	else:                  return str(int(n))
