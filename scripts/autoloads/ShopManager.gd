extends Node

# Catégories
enum Category { CRYSTALS, PACKS, BOOSTERS, DAILY }

# Définition complète de tous les items de la boutique
const SHOP_ITEMS = {
	"crystals": [
		{
			"id": "buy_basic", "name": "Cristal Basic",
			"desc": "Common → Epic", "emoji": "💠",
			"cost": 100000000, "cost_type": "gold",
			"rarity": "Common", "type": "crystal", "crystal_id": "basic", "amount": 1
		},
		{
			"id": "buy_basic_x5", "name": "5x Cristal Basic",
			"desc": "Common → Epic", "emoji": "💠",
			"cost": 500000000, "cost_type": "gold",
			"rarity": "Common", "type": "crystal", "crystal_id": "basic", "amount": 5
		},
		{
			"id": "buy_rare", "name": "Cristal Rare",
			"desc": "Rare → Legendary", "emoji": "🔷",
			"cost": 10000000000, "cost_type": "gold",
			"rarity": "Rare", "type": "crystal", "crystal_id": "rare", "amount": 1
		},
		{
			"id": "buy_rare_x3", "name": "3x Cristal Rare",
			"desc": "Rare → Legendary", "emoji": "🔷",
			"cost": 30000000000, "cost_type": "gold",
			"rarity": "Rare", "type": "crystal", "crystal_id": "rare", "amount": 3
		},
		{
			"id": "buy_epic", "name": "Cristal Epic",
			"desc": "Epic → Cosmic", "emoji": "🟣",
			"cost": 5000000000000, "cost_type": "gold",
			"rarity": "Epic", "type": "crystal", "crystal_id": "epic", "amount": 1
		},
		{
			"id": "buy_aura", "name": "Cristal Aura",
			"desc": "Mythic → Secret", "emoji": "✨",
			"cost": 100, "cost_type": "aura_points",
			"rarity": "Mythic", "type": "crystal", "crystal_id": "aura", "amount": 1
		},
	],
	"packs": [
		{
			"id": "pack_starter", "name": "Pack Starter",
			"desc": "5 Basic + 500K 💰", "emoji": "🎁",
			"cost": 5000000, "cost_type": "gold",
			"rarity": "Common", "type": "pack",
			"contents": [
				{"type": "crystal", "crystal_id": "basic", "amount": 5},
				{"type": "money", "amount": 500000},
			]
		},
		{
			"id": "pack_boost", "name": "Pack Boost",
			"desc": "3 Rare + 2 Epic + 5M 💰", "emoji": "🔥",
			"cost": 500000000, "cost_type": "gold",
			"rarity": "Rare", "type": "pack",
			"contents": [
				{"type": "crystal", "crystal_id": "rare", "amount": 3},
				{"type": "crystal", "crystal_id": "epic", "amount": 2},
				{"type": "money", "amount": 5000000},
			]
		},
		{
			"id": "pack_event", "name": "Pack Event",
			"desc": "2 Epic + 1 Aura + 50 pts", "emoji": "⚡",
			"cost": 2000000000, "cost_type": "gold",
			"rarity": "Epic", "type": "pack",
			"contents": [
				{"type": "crystal", "crystal_id": "epic", "amount": 2},
				{"type": "crystal", "crystal_id": "aura", "amount": 1},
				{"type": "aura_points", "amount": 50},
			]
		},
		{
			"id": "pack_ultra", "name": "Pack Ultra Rare",
			"desc": "3 Aura + 200 pts + 1B 💰", "emoji": "👑",
			"cost": 200, "cost_type": "aura_points",
			"rarity": "Legendary", "type": "pack",
			"contents": [
				{"type": "crystal", "crystal_id": "aura", "amount": 3},
				{"type": "aura_points", "amount": 200},
				{"type": "money", "amount": 1000000000},
			]
		},
	],
	"boosters": [
		{
			"id": "boost_x2", "name": "Booster x2",
			"desc": "Revenus x2 pendant 1h", "emoji": "⚡",
			"cost": 5000000, "cost_type": "gold",
			"rarity": "Rare", "type": "booster",
			"boost_mult": 2.0, "boost_duration": 3600
		},
		{
			"id": "boost_x5", "name": "Booster x5",
			"desc": "Revenus x5 pendant 30min", "emoji": "🚀",
			"cost": 50000000, "cost_type": "gold",
			"rarity": "Epic", "type": "booster",
			"boost_mult": 5.0, "boost_duration": 1800
		},
		{
			"id": "boost_x10", "name": "Booster x10",
			"desc": "Revenus x10 pendant 15min", "emoji": "💥",
			"cost": 100, "cost_type": "aura_points",
			"rarity": "Legendary", "type": "booster",
			"boost_mult": 10.0, "boost_duration": 900
		},
	],
}

# Offres du jour — régénérées chaque jour
var daily_offers: Array = []
var daily_timer: float  = 0.0
var daily_seed: int     = 0

signal booster_started(multiplier, duration)
signal daily_refreshed

func _ready() -> void:
	_generate_daily_offers()

func _process(delta: float) -> void:
	daily_timer -= delta
	if daily_timer <= 0:
		_generate_daily_offers()

func _generate_daily_offers() -> void:
	# Utilise la date comme seed pour que les offres soient les mêmes toute la journée
	var time    = Time.get_datetime_dict_from_system()
	var new_seed = time["year"] * 10000 + time["month"] * 100 + time["day"]
	if new_seed == daily_seed and not daily_offers.is_empty():
		return
	daily_seed = new_seed
	seed(daily_seed)

	# Calcule le temps restant jusqu'à minuit
	var seconds_now = time["hour"] * 3600 + time["minute"] * 60 + time["second"]
	daily_timer = 86400 - seconds_now

	# Génère 3 offres aléatoires avec réduction
	daily_offers = []
	var all_items = []
	for cat in SHOP_ITEMS:
		for item in SHOP_ITEMS[cat]:
			all_items.append(item)

	all_items.shuffle()
	for i in range(min(3, all_items.size())):
		var base    = all_items[i].duplicate()
		var discount = [10, 20, 25, 30, 40, 50][randi() % 6]
		base["original_cost"] = base["cost"]
		base["cost"]          = int(base["cost"] * (1.0 - discount / 100.0))
		base["discount"]      = discount
		base["daily"]         = true
		daily_offers.append(base)

	emit_signal("daily_refreshed")

func get_daily_timer_text() -> String:
	var h = int(daily_timer) / 3600
	var m = (int(daily_timer) % 3600) / 60
	var s = int(daily_timer) % 60
	return "%02d:%02d:%02d" % [h, m, s]

# --- Achat ---
func buy_item(item: Dictionary) -> bool:
	if not can_afford(item):
		return false
	# Débite la monnaie
	match item["cost_type"]:
		"gold":        PlayerData.money       -= item["cost"]
		"aura":        PlayerData.aura        -= item["cost"]
		"aura_points": PlayerData.aura_points -= item["cost"]

	# Donne le contenu
	match item["type"]:
		"crystal":
			PlayerData.add_crystal(item["crystal_id"], item.get("amount", 1))
		"pack":
			for content in item["contents"]:
				_give_content(content)
		"booster":
			_activate_booster(item)

	PlayerData.save_game()
	PlayerData.emit_signal("data_changed")
	return true

func _give_content(content: Dictionary) -> void:
	match content["type"]:
		"crystal":     PlayerData.add_crystal(content["crystal_id"], content["amount"])
		"money":       PlayerData.money       += content["amount"]
		"aura_points": PlayerData.aura_points += content["amount"]

func _activate_booster(item: Dictionary) -> void:
	PlayerData.boost_multiplier = item.get("boost_mult", 1.0)
	PlayerData.boost_end_time   = Time.get_unix_time_from_system() + item.get("boost_duration", 0)
	PlayerData.save_game()
	emit_signal("booster_started", item["boost_mult"], item["boost_duration"])

func can_afford(item: Dictionary) -> bool:
	match item["cost_type"]:
		"gold":        return PlayerData.money       >= item["cost"]
		"aura":        return PlayerData.aura        >= item["cost"]
		"aura_points": return PlayerData.aura_points >= item["cost"]
	return false

func get_cost_icon(cost_type: String) -> String:
	match cost_type:
		"aura":        return "✦"
		"aura_points": return "⭐"
		_:             return "💰"

func get_rarity_color(rarity: String) -> Color:
	return GameData.RARITY_COLORS.get(rarity, Color.WHITE)
