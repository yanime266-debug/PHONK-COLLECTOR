extends Control

var phonk_id: int = -1

@onready var phonk_emoji    = $Panel/Content/PhonkEmoji
@onready var phonk_name     = $Panel/Content/PhonkName
@onready var phonk_rarity   = $Panel/Content/PhonkRarity
@onready var level_value    = $Panel/Content/StatsGrid/LevelValue
@onready var income_value   = $Panel/Content/StatsGrid/IncomeValue
@onready var count_value    = $Panel/Content/StatsGrid/CountValue
@onready var progress_label = $Panel/Content/ProgressLabel
@onready var upgrade_btn    = $Panel/Content/UpgradeBtn
@onready var max_label      = $Panel/Content/MaxLabel
@onready var equip_btn      = $Panel/Content/EquipBtn
@onready var close_btn      = $Panel/Content/CloseBtn

func setup(id: int) -> void:
	phonk_id = id
	close_btn.pressed.connect(on_close_pressed)
	upgrade_btn.pressed.connect(on_upgrade_pressed)
	equip_btn.pressed.connect(on_equip_pressed)
	_update_ui()

func _update_ui() -> void:
	var phonk = GameData.get_phonk(phonk_id)
	if phonk.is_empty():
		return

	var lvl    = PlayerData.levels.get(phonk_id, 1)
	var count  = PlayerData.owned.get(phonk_id, 0)
	var multi  = PlayerData.get_income_multiplier(phonk_id)
	var income = phonk["income"] * multi

	# Image ou emoji
	var img_path = "res://assets/images/phonks/phonk_%d.png" % phonk_id
	if phonk_emoji is TextureRect:
		if ResourceLoader.exists(img_path):
			phonk_emoji.texture = load(img_path)
		else:
			phonk_emoji.texture = null
	else:
		phonk_emoji.text = phonk["emoji"]

	phonk_name.text   = phonk["name"]
	phonk_rarity.text = phonk["rarity"]
	phonk_rarity.add_theme_color_override("font_color", phonk["color"])

	level_value.text  = "Lv.%d" % lvl
	income_value.text = "+%s 💰/s" % _fmt(income)
	count_value.text  = "x%d" % count

	# Bouton équiper
	if PlayerData.equipped_id == phonk_id:
		equip_btn.text     = "✅ Phonk principale"
		equip_btn.disabled = true
	else:
		equip_btn.text     = "🎵 Équiper comme principale"
		equip_btn.disabled = false

	# Bouton upgrade
	if lvl >= 11:
		upgrade_btn.visible  = false
		max_label.visible    = true
		progress_label.text  = "Niveau maximum atteint !"
	else:
		var cost = PlayerData.get_upgrade_cost(phonk_id)
		var can  = PlayerData.can_upgrade(phonk_id)
		upgrade_btn.visible  = true
		max_label.visible    = false
		upgrade_btn.disabled = not can
		upgrade_btn.text     = "AMÉLIORER → Lv.%d (%d doublons)" % [lvl + 1, cost]
		if can:
			progress_label.text = "Tu as %d/%d doublons" % [count - 1, cost]
		else:
			progress_label.text = "Il te faut %d doublons (tu en as %d)" % [cost, count - 1]

func on_equip_pressed() -> void:
	PlayerData.equip_phonk(phonk_id)
	_update_ui()

func on_upgrade_pressed() -> void:
	PlayerData.upgrade_phonk(phonk_id)
	_update_ui()

func on_close_pressed() -> void:
	queue_free()

func _fmt(n: float) -> String:
	if n >= 1_000_000_000: return "%.1fB" % (n / 1_000_000_000.0)
	elif n >= 1_000_000:   return "%.1fM" % (n / 1_000_000.0)
	elif n >= 1_000:       return "%.1fK" % (n / 1_000.0)
	else:                  return str(int(n))
