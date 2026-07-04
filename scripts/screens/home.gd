extends Control

@onready var phonk_emoji   = $ScrollContainer/VBoxContainer/EquippedPanel/EquippedContent/PhonkEmoji
@onready var phonk_name    = $ScrollContainer/VBoxContainer/EquippedPanel/EquippedContent/PhonkInfo/PhonkName
@onready var phonk_rarity  = $ScrollContainer/VBoxContainer/EquippedPanel/EquippedContent/PhonkInfo/PhonkRarity
@onready var phonk_income  = $ScrollContainer/VBoxContainer/EquippedPanel/EquippedContent/PhonkInfo/PhonkIncome
@onready var play_btn      = $ScrollContainer/VBoxContainer/EquippedPanel/EquippedContent/PlayBtn

@onready var stat_collected = $ScrollContainer/VBoxContainer/StatsGrid/StatCollected/StatCollectedContent/StatCollectedValue
@onready var stat_crystals  = $ScrollContainer/VBoxContainer/StatsGrid/StatCrystals/StatCrystalsContent/StatCrystalsValue
@onready var stat_level     = $ScrollContainer/VBoxContainer/StatsGrid/StatLevel/StatLevelContent/StatLevelValue
@onready var stat_income    = $ScrollContainer/VBoxContainer/StatsGrid/StatIncome/StatIncomeContent/StatIncomeValue

@onready var income_amount  = $ScrollContainer/VBoxContainer/IncomePanel/IncomeContent/IncomeAmount
@onready var income_rate    = $ScrollContainer/VBoxContainer/IncomePanel/IncomeContent/IncomeRate
@onready var collect_btn    = $ScrollContainer/VBoxContainer/CollectBtn

func _ready() -> void:
	PlayerData.data_changed.connect(_update_ui)
	collect_btn.pressed.connect(_on_collect_pressed)
	play_btn.pressed.connect(_on_play_pressed)
	_update_ui()

func _exit_tree() -> void:
	if PlayerData.data_changed.is_connected(_update_ui):
		PlayerData.data_changed.disconnect(_update_ui)

func _process(_delta: float) -> void:
	if is_instance_valid(income_amount):
		income_amount.text    = _fmt(floor(PlayerData.accumulated)) + " 💰"
		collect_btn.disabled  = PlayerData.accumulated < 1.0

func _update_ui() -> void:
	_update_equipped()
	_update_stats()
	_update_income()

func _update_equipped() -> void:
	if PlayerData.equipped_id == -1:
		# Pas de Phonk équipée
		if phonk_emoji is TextureRect:
			phonk_emoji.texture = null
		else:
			phonk_emoji.text = "🎵"
		phonk_name.text   = "Aucune Phonk équipée"
		phonk_rarity.text = "— ouvre un cristal pour commencer —"
		phonk_income.text = ""
		return

	var phonk = GameData.get_phonk(PlayerData.equipped_id)
	if phonk.is_empty():
		return

	# Image ou emoji
	var img_path = "res://assets/images/phonks/phonk_%d.png" % PlayerData.equipped_id
	if phonk_emoji is TextureRect:
		if ResourceLoader.exists(img_path):
			phonk_emoji.texture = load(img_path)
		else:
			phonk_emoji.texture = null
	else:
		phonk_emoji.text = phonk["emoji"]

	var lvl = PlayerData.levels.get(PlayerData.equipped_id, 1)
	phonk_name.text   = phonk["name"]
	phonk_rarity.text = phonk["rarity"]
	phonk_rarity.add_theme_color_override("font_color", phonk["color"])
	phonk_income.text = "+%s 💰/s" % _fmt(phonk["income"] * PlayerData.get_income_multiplier(PlayerData.equipped_id))

	# Lance la musique automatiquement
	AudioManager.play_phonk(PlayerData.equipped_id)

func _update_stats() -> void:
	var discovered      = PlayerData.get_discovered_count()
	stat_collected.text = "%d/%d" % [discovered, GameData.PHONKS.size()]
	stat_crystals.text  = str(PlayerData.get_total_crystals())

	var level       = max(1, int(discovered / 3.0) + 1)
	stat_level.text = str(level)

	var income      = PlayerData.get_income_per_sec()
	stat_income.text = _fmt(income)

func _update_income() -> void:
	var income = PlayerData.get_income_per_sec()
	if income > 0:
		income_rate.text = "+%s 💰/sec" % _fmt(income)
	else:
		income_rate.text = "Obtiens des Phonks pour générer des revenus"

func _on_collect_pressed() -> void:
	PlayerData.collect_income()

func _on_play_pressed() -> void:
	if PlayerData.equipped_id != -1:
		AudioManager.play_phonk(PlayerData.equipped_id)

func _fmt(n: float) -> String:
	if n >= 1_000_000_000: return "%.1fB" % (n / 1_000_000_000.0)
	elif n >= 1_000_000:   return "%.1fM" % (n / 1_000_000.0)
	elif n >= 1_000:       return "%.1fK" % (n / 1_000.0)
	else:                  return str(int(n))
