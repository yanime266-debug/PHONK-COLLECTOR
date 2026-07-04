extends Node

# XP nécessaire par niveau
const XP_PER_LEVEL = 100

# Niveaux max du pass
const MAX_LEVEL = 50

# Définition des récompenses par niveau
const REWARDS = {
	1:  {"type": "aura_points", "amount": 10,  "label": "10 Points Aura"},
	2:  {"type": "crystal",     "amount": 1,   "crystal_id": "basic", "label": "1 Cristal Basic"},
	3:  {"type": "money",       "amount": 500, "label": "500 💰"},
	4:  {"type": "aura_points", "amount": 15,  "label": "15 Points Aura"},
	5:  {"type": "crystal",     "amount": 1,   "crystal_id": "rare",  "label": "1 Cristal Rare"},
	6:  {"type": "money",       "amount": 1000,"label": "1000 💰"},
	7:  {"type": "aura_points", "amount": 20,  "label": "20 Points Aura"},
	8:  {"type": "crystal",     "amount": 2,   "crystal_id": "basic", "label": "2 Cristaux Basic"},
	9:  {"type": "money",       "amount": 2000,"label": "2000 💰"},
	10: {"type": "crystal",     "amount": 1,   "crystal_id": "epic",  "label": "1 Cristal Epic ✨"},
	11: {"type": "aura_points", "amount": 25,  "label": "25 Points Aura"},
	12: {"type": "money",       "amount": 3000,"label": "3000 💰"},
	13: {"type": "crystal",     "amount": 2,   "crystal_id": "rare",  "label": "2 Cristaux Rare"},
	14: {"type": "aura_points", "amount": 30,  "label": "30 Points Aura"},
	15: {"type": "crystal",     "amount": 1,   "crystal_id": "epic",  "label": "1 Cristal Epic ✨"},
	16: {"type": "money",       "amount": 5000,"label": "5000 💰"},
	17: {"type": "aura_points", "amount": 40,  "label": "40 Points Aura"},
	18: {"type": "crystal",     "amount": 3,   "crystal_id": "basic", "label": "3 Cristaux Basic"},
	19: {"type": "money",       "amount": 7500,"label": "7500 💰"},
	20: {"type": "crystal",     "amount": 1,   "crystal_id": "aura",  "label": "1 Cristal Aura 💫"},
	21: {"type": "aura_points", "amount": 50,  "label": "50 Points Aura"},
	22: {"type": "money",       "amount": 10000,"label": "10 000 💰"},
	23: {"type": "crystal",     "amount": 2,   "crystal_id": "epic",  "label": "2 Cristaux Epic"},
	24: {"type": "aura_points", "amount": 60,  "label": "60 Points Aura"},
	25: {"type": "crystal",     "amount": 1,   "crystal_id": "aura",  "label": "1 Cristal Aura 💫"},
	26: {"type": "money",       "amount": 15000,"label": "15 000 💰"},
	27: {"type": "aura_points", "amount": 75,  "label": "75 Points Aura"},
	28: {"type": "crystal",     "amount": 3,   "crystal_id": "rare",  "label": "3 Cristaux Rare"},
	29: {"type": "money",       "amount": 20000,"label": "20 000 💰"},
	30: {"type": "crystal",     "amount": 2,   "crystal_id": "aura",  "label": "2 Cristaux Aura 💫"},
	31: {"type": "aura_points", "amount": 100, "label": "100 Points Aura"},
	32: {"type": "money",       "amount": 25000,"label": "25 000 💰"},
	33: {"type": "crystal",     "amount": 3,   "crystal_id": "epic",  "label": "3 Cristaux Epic"},
	34: {"type": "aura_points", "amount": 120, "label": "120 Points Aura"},
	35: {"type": "crystal",     "amount": 3,   "crystal_id": "aura",  "label": "3 Cristaux Aura 💫"},
	36: {"type": "money",       "amount": 30000,"label": "30 000 💰"},
	37: {"type": "aura_points", "amount": 150, "label": "150 Points Aura"},
	38: {"type": "crystal",     "amount": 4,   "crystal_id": "epic",  "label": "4 Cristaux Epic"},
	39: {"type": "money",       "amount": 50000,"label": "50 000 💰"},
	40: {"type": "crystal",     "amount": 3,   "crystal_id": "aura",  "label": "3 Cristaux Aura 💫"},
	41: {"type": "aura_points", "amount": 200, "label": "200 Points Aura"},
	42: {"type": "money",       "amount": 75000,"label": "75 000 💰"},
	43: {"type": "crystal",     "amount": 5,   "crystal_id": "epic",  "label": "5 Cristaux Epic"},
	44: {"type": "aura_points", "amount": 250, "label": "250 Points Aura"},
	45: {"type": "crystal",     "amount": 4,   "crystal_id": "aura",  "label": "4 Cristaux Aura 💫"},
	46: {"type": "money",       "amount": 100000,"label": "100 000 💰"},
	47: {"type": "aura_points", "amount": 300, "label": "300 Points Aura"},
	48: {"type": "crystal",     "amount": 5,   "crystal_id": "aura",  "label": "5 Cristaux Aura 💫"},
	49: {"type": "aura_points", "amount": 500, "label": "500 Points Aura"},
	50: {"type": "crystal",     "amount": 10,  "crystal_id": "aura",  "label": "10 Cristaux Aura 🏆"},
}

# XP gagné selon l'action
const XP_ACTIONS = {
	"open_crystal":   15,
	"new_phonk":      30,
	"upgrade_phonk":  20,
}

signal level_up(new_level, reward)
signal xp_changed

func _ready() -> void:
	pass

# --- Ajoute de l'XP ---
func add_xp(amount: int) -> void:
	if PlayerData.pass_level >= MAX_LEVEL:
		return
	PlayerData.pass_xp += amount
	emit_signal("xp_changed")
	# Vérifie si on monte de niveau
	while PlayerData.pass_xp >= XP_PER_LEVEL and PlayerData.pass_level < MAX_LEVEL:
		PlayerData.pass_xp -= XP_PER_LEVEL
		PlayerData.pass_level += 1
		var reward = REWARDS.get(PlayerData.pass_level, {})
		if not reward.is_empty():
			give_reward(reward)
			emit_signal("level_up", PlayerData.pass_level, reward)
	PlayerData.save_game()

# --- Donne la récompense ---
func give_reward(reward: Dictionary) -> void:
	match reward["type"]:
		"money":
			PlayerData.money += reward["amount"]
		"aura_points":
			PlayerData.add_aura_points(reward["amount"])
		"crystal":
			PlayerData.add_crystal(reward["crystal_id"], reward["amount"])
	PlayerData.emit_signal("data_changed")

# --- XP par action ---
func on_crystal_opened() -> void:
	add_xp(XP_ACTIONS["open_crystal"])

func on_new_phonk() -> void:
	add_xp(XP_ACTIONS["new_phonk"])

func on_phonk_upgraded() -> void:
	add_xp(XP_ACTIONS["upgrade_phonk"])

# --- Infos utiles ---
func get_xp_progress() -> float:
	if PlayerData.pass_level >= MAX_LEVEL:
		return 1.0
	return float(PlayerData.pass_xp) / float(XP_PER_LEVEL)

func get_next_reward_label() -> String:
	var next = PlayerData.pass_level + 1
	if next > MAX_LEVEL:
		return "Pass terminé !"
	var reward = REWARDS.get(next, {})
	return reward.get("label", "—")
