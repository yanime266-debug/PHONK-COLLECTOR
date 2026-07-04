extends Node

const SAVE_PATH = "user://save.json"

var money: float               = 0.0
var aura: float                = 10.0
var aura_points: int           = 0
var pass_level: int            = 0
var pass_xp: int               = 0
var boost_multiplier: float    = 1.0
var boost_end_time: float      = 0.0
var player_name: String        = "Joueur"
var total_crystals_opened: int = 0
var total_phonks_obtained: int = 0
var total_money_earned: float  = 0.0
var crystals: Dictionary = {
	"basic": 5,
	"rare":  0,
	"epic":  0,
	"aura":  0,
}
var owned: Dictionary    = {}
var levels: Dictionary   = {}
var equipped_id: int     = -1
var accumulated: float   = 0.0

signal data_changed

func _ready() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		load_game()

# --- Revenus passifs ---
func get_income_per_sec() -> float:
	var total = 0.0
	for id in owned:
		if owned[id] > 0:
			var phonk = GameData.get_phonk(id)
			if not phonk.is_empty():
				var multiplier = get_income_multiplier(id)
				total += phonk["income"] * multiplier
	var now = Time.get_unix_time_from_system()
	if now < boost_end_time:
		total *= boost_multiplier
	else:
		boost_multiplier = 1.0
	return total

func get_income_multiplier(phonk_id: int) -> float:
	var lvl = levels.get(phonk_id, 1)
	return 1.0 + (lvl - 1) * 0.5

func add_accumulated(delta: float) -> void:
	var income = get_income_per_sec()
	if income > 0:
		accumulated += income * delta
		emit_signal("data_changed")

func collect_income() -> void:
	total_money_earned += floor(accumulated)
	money += floor(accumulated)
	accumulated = 0.0
	save_game()
	emit_signal("data_changed")

# --- Cristaux ---
func has_crystal(crystal_id: String) -> bool:
	return crystals.get(crystal_id, 0) > 0

func use_crystal(crystal_id: String) -> void:
	if has_crystal(crystal_id):
		crystals[crystal_id] -= 1
		total_crystals_opened += 1
		save_game()
		emit_signal("data_changed")

func add_crystal(crystal_id: String, amount: int = 1) -> void:
	crystals[crystal_id] = crystals.get(crystal_id, 0) + amount
	save_game()
	emit_signal("data_changed")

func buy_crystal(crystal_id: String) -> bool:
	var crystal = GameData.get_crystal(crystal_id)
	if crystal.is_empty():
		return false
	var cost      = crystal["cost"]
	var cost_type = crystal["cost_type"]
	if cost_type == "gold" and money >= cost:
		money -= cost
		add_crystal(crystal_id)
		return true
	elif cost_type == "aura" and aura >= cost:
		aura -= cost
		add_crystal(crystal_id)
		return true
	elif cost_type == "aura_points" and aura_points >= cost:
		aura_points -= cost
		add_crystal(crystal_id)
		save_game()
		emit_signal("data_changed")
		return true
	return false

# --- Phonks ---
func add_phonk(phonk_id: int) -> void:
	owned[phonk_id] = owned.get(phonk_id, 0) + 1
	total_phonks_obtained += 1
	if not phonk_id in levels:
		levels[phonk_id] = 1
	if equipped_id == -1:
		equipped_id = phonk_id
	save_game()
	emit_signal("data_changed")

func equip_phonk(phonk_id: int) -> void:
	equipped_id = phonk_id
	save_game()
	emit_signal("data_changed")

func get_discovered_count() -> int:
	var count = 0
	for id in owned:
		if owned[id] > 0:
			count += 1
	return count

func get_total_crystals() -> int:
	var total = 0
	for key in crystals:
		total += crystals[key]
	return total

# --- Niveaux ---
func get_upgrade_cost(phonk_id: int) -> int:
	var lvl = levels.get(phonk_id, 1)
	if lvl >= 11:
		return -1
	return lvl * 4

func can_upgrade(phonk_id: int) -> bool:
	var lvl = levels.get(phonk_id, 1)
	if lvl >= 11:
		return false
	var count = owned.get(phonk_id, 0)
	var cost  = get_upgrade_cost(phonk_id)
	return count > cost

func upgrade_phonk(phonk_id: int) -> bool:
	if not can_upgrade(phonk_id):
		return false
	var cost = get_upgrade_cost(phonk_id)
	owned[phonk_id]  -= cost
	levels[phonk_id]  = levels.get(phonk_id, 1) + 1
	save_game()
	emit_signal("data_changed")
	PassManager.on_phonk_upgraded()
	return true

# --- Aura Points ---
func add_aura_points(amount: int) -> void:
	aura_points += amount
	save_game()
	emit_signal("data_changed")

# --- Sauvegarde ---
func save_game() -> void:
	var save_data = {
		"money":                 money,
		"aura":                  aura,
		"aura_points":           aura_points,
		"pass_level":            pass_level,
		"pass_xp":               pass_xp,
		"boost_multiplier":      boost_multiplier,
		"boost_end_time":        boost_end_time,
		"player_name":           player_name,
		"total_crystals_opened": total_crystals_opened,
		"total_phonks_obtained": total_phonks_obtained,
		"total_money_earned":    total_money_earned,
		"crystals":              crystals,
		"owned":                 owned,
		"levels":                levels,
		"equipped_id":           equipped_id,
		"accumulated":           accumulated,
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()

func load_game() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var content = file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(content)
	if parsed == null or typeof(parsed) != TYPE_DICTIONARY:
		return

	money                 = float(parsed.get("money",                 0.0))
	aura                  = float(parsed.get("aura",                  10.0))
	aura_points           = int(parsed.get("aura_points",             0))
	pass_level            = int(parsed.get("pass_level",              0))
	pass_xp               = int(parsed.get("pass_xp",                 0))
	boost_multiplier      = float(parsed.get("boost_multiplier",      1.0))
	boost_end_time        = float(parsed.get("boost_end_time",        0.0))
	player_name           = parsed.get("player_name",                 "Joueur")
	total_crystals_opened = int(parsed.get("total_crystals_opened",   0))
	total_phonks_obtained = int(parsed.get("total_phonks_obtained",   0))
	total_money_earned    = float(parsed.get("total_money_earned",    0.0))
	accumulated           = float(parsed.get("accumulated",           0.0))
	equipped_id           = int(parsed.get("equipped_id",             -1))

	var saved_crystals = parsed.get("crystals", {})
	if typeof(saved_crystals) == TYPE_DICTIONARY:
		for key in saved_crystals:
			crystals[key] = int(saved_crystals[key])

	owned = {}
	var saved_owned = parsed.get("owned", {})
	if typeof(saved_owned) == TYPE_DICTIONARY:
		for key in saved_owned:
			owned[int(key)] = int(saved_owned[key])

	levels = {}
	var saved_levels = parsed.get("levels", {})
	if typeof(saved_levels) == TYPE_DICTIONARY:
		for key in saved_levels:
			levels[int(key)] = int(saved_levels[key])
