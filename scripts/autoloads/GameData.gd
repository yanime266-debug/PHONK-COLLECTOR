extends Node

const PHONKS = [
	{"id":1,  "name":"Ghost Ride",     "emoji":"👻", "rarity":"Common",    "income":1,         "color":Color(0.13,0.77,0.37)},
	{"id":2,  "name":"Dark Matter",    "emoji":"🌑", "rarity":"Common",    "income":5,         "color":Color(0.13,0.77,0.37)},
	{"id":3,  "name":"Montagem Occulta",   "emoji":"🎹", "rarity":"Common",    "income":50,         "color":Color(0.13,0.77,0.37)},
	{"id":4,  "name":"Midnight Run",   "emoji":"🌃", "rarity":"Common",    "income":10,         "color":Color(0.13,0.77,0.37)},
	{"id":5,  "name":"808 Soul",       "emoji":"🥁", "rarity":"Common",    "income":80,        "color":Color(0.13,0.77,0.37)},
	{"id":6,  "name":"Neon Streets",   "emoji":"🌆", "rarity":"Rare",      "income":100,        "color":Color(0.23,0.51,0.96)},
	{"id":7,  "name":"Vapor Wave",     "emoji":"💎", "rarity":"Rare",      "income":130,        "color":Color(0.23,0.51,0.96)},
	{"id":8,  "name":"Chrome Dreams",  "emoji":"🔮", "rarity":"Rare",      "income":200,        "color":Color(0.23,0.51,0.96)},
	{"id":9,  "name":"Montagem Supersonic",    "emoji":"⚡", "rarity":"Rare",      "income":550,        "color":Color(0.23,0.51,0.96)},
	{"id":10, "name":"Ice Cold",       "emoji":"🧊", "rarity":"Rare",      "income":800,       "color":Color(0.23,0.51,0.96)},
	{"id":11, "name":"Purple Haze",    "emoji":"🔮", "rarity":"Epic",      "income":1000,       "color":Color(0.66,0.33,0.97)},
	{"id":12, "name":"Hommage Funk",    "emoji":"🌀", "rarity":"Epic",      "income":1300,       "color":Color(0.66,0.33,0.97)},
	{"id":13, "name":"Tiki Tiki", "emoji":"🔔", "rarity":"Epic",      "income":2500,       "color":Color(0.66,0.33,0.97)},
	{"id":14, "name":"Shadow Mode",    "emoji":"🕶", "rarity":"Epic",      "income":3500,       "color":Color(0.66,0.33,0.97)},
	{"id":15, "name":"Phantom Bass",   "emoji":"🎸", "rarity":"Epic",      "income":5000,       "color":Color(0.66,0.33,0.97)},
	{"id":16, "name":"Montagem Alquima",     "emoji":"🌕", "rarity":"Mythic",    "income":10000,      "color":Color(0.94,0.27,0.27)},
	{"id":17, "name":"Montagem Xonada",    "emoji":"💀", "rarity":"Mythic",    "income":50000,      "color":Color(0.94,0.27,0.27)},
	{"id":18, "name":"Accelerada",   "emoji":"🌊", "rarity":"Mythic",    "income":150000,     "color":Color(0.94,0.27,0.27)},
	{"id":19, "name":"Inferno Drift",  "emoji":"🔥", "rarity":"Mythic",    "income":500000,     "color":Color(0.94,0.27,0.27)},
	{"id":20, "name":"NO BATIDAO",    "emoji":"⚰️", "rarity":"Legendary", "income":1000000,    "color":Color(0.96,0.62,0.07)},
	{"id":21, "name":"God Mode",       "emoji":"👑", "rarity":"Legendary", "income":1500000,    "color":Color(0.96,0.62,0.07)},
	{"id":22, "name":"Eternal Grind",  "emoji":"♾️", "rarity":"Legendary", "income":2000000,    "color":Color(0.96,0.62,0.07)},
	{"id":23, "name":"Heavenly Jumpstyle",   "emoji":"🌌", "rarity":"Cosmic",    "income":5000000,    "color":Color(0.93,0.33,0.61)},
	{"id":24, "name":"Montagem Tomada",      "emoji":"💫", "rarity":"Cosmic",    "income":10000000,   "color":Color(0.93,0.33,0.61)},
	{"id":25, "name":"Matadora",      "emoji":"🎭", "rarity":"Secret",    "income":1000000000, "color":Color(0.55,0.55,0.55)},
	{"id":26, "name":"en cours",      "emoji":"🎭", "rarity":"Secret",    "income":10000000000, "color":Color(0.55,0.55,0.55)},
	{"id":27, "name":"en cours",      "emoji":"🎭", "rarity":"Secret",    "income":100000000000, "color":Color(0.55,0.55,0.55)},
	{"id":28, "name":"en cours",      "emoji":"🎭", "rarity":"Secret",    "income":1000000000000, "color":Color(0.55,0.55,0.55)},
	]

const CRYSTALS = [
	{
		"id": "basic", "name": "Basic", "emoji": "💠",
		"cost": 1000000, "cost_type": "gold",
		"chances": {
			"Common":70.0,"Rare":22.0,"Epic":6.0,
			"Mythic":1.5,"Legendary":0.4,"Cosmic":0.09,"Secret":0.01
		}
	},
	{
		"id": "rare", "name": "Rare", "emoji": "🔷",
		"cost": 1000000000, "cost_type": "gold",
		"chances": {
			"Common":40.0,"Rare":35.0,"Epic":16.0,
			"Mythic":6.0,"Legendary":2.5,"Cosmic":0.49,"Secret":0.01
		}
	},
	{
		"id": "epic", "name": "Epic", "emoji": "🟣",
		"cost": 10000000000, "cost_type": "gold",
		"chances": {
			"Common":15.0,"Rare":30.0,"Epic":30.0,
			"Mythic":16.0,"Legendary":7.0,"Cosmic":1.99,"Secret":0.01
		}
	},
	{
		"id": "aura", "name": "Aura", "emoji": "✨",
		"cost": 100, "cost_type": "aura_points",
		"chances": {
			"Common":10.0,"Rare":25.0,"Epic":30.0,
			"Mythic":22.0,"Legendary":10.0,"Cosmic":2.99,"Secret":0.01
		}
	},
]

const RARITY_COLORS = {
	"Common":    Color(0.13,0.77,0.37),
	"Rare":      Color(0.23,0.51,0.96),
	"Epic":      Color(0.66,0.33,0.97),
	"Mythic":    Color(0.94,0.27,0.27),
	"Legendary": Color(0.96,0.62,0.07),
	"Cosmic":    Color(0.93,0.33,0.61),
	"Secret":    Color(0.55,0.55,0.55),
}

func get_phonk(id: int) -> Dictionary:
	for phonk in PHONKS:
		if phonk["id"] == id:
			return phonk
	return {}

func get_crystal(id: String) -> Dictionary:
	for crystal in CRYSTALS:
		if crystal["id"] == id:
			return crystal
	return {}

func roll_phonk(crystal_id: String) -> Dictionary:
	var crystal = get_crystal(crystal_id)
	if crystal.is_empty():
		return {}
	var roll   = randf() * 100.0
	var cumul  = 0.0
	var rarity = "Common"
	for r in crystal["chances"]:
		cumul += crystal["chances"][r]
		if roll <= cumul:
			rarity = r
			break
	var pool = []
	for phonk in PHONKS:
		if phonk["rarity"] == rarity:
			pool.append(phonk)
	if pool.is_empty():
		return PHONKS[0]
	return pool[randi() % pool.size()]
