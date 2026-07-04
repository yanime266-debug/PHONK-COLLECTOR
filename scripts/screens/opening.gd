extends Control

var crystal_id: String = ""
var presses: int = 0
const NEEDED: int = 5
var can_press: bool = true
var guaranteed_rarity: String = ""
var current_bg_rarity: String = ""
var bg_tween: Tween = null

const RARITY_COLORS = {
	"Common":    Color(0.13, 0.77, 0.37),
	"Rare":      Color(0.23, 0.51, 0.96),
	"Epic":      Color(0.66, 0.33, 0.97),
	"Mythic":    Color(0.94, 0.27, 0.27),
	"Legendary": Color(0.96, 0.62, 0.07),
	"Cosmic":    Color(0.93, 0.33, 0.61),
	"Secret":    Color(0.20, 0.20, 0.20),
}

const RARITY_ORDER = ["Common", "Rare", "Epic", "Mythic", "Legendary", "Cosmic", "Secret"]

const CRYSTAL_START_RARITY = {
	"basic": "Common",
	"rare":  "Rare",
	"epic":  "Epic",
	"aura":  "Mythic",
}

const UPGRADE_CHANCES = {
	"basic": {
		2: {"Rare": 50},
		3: {"Epic": 20},
		4: {"Mythic": 10},
		5: {"Legendary": 5, "Cosmic": 3, "Secret": 1},
	},
	"rare": {
		2: {"Epic": 50},
		3: {"Mythic": 20},
		4: {"Legendary": 10},
		5: {"Cosmic": 5, "Secret": 1},
	},
	"epic": {
		2: {"Mythic": 50},
		3: {"Legendary": 20},
		4: {"Cosmic": 10},
		5: {"Secret": 3},
	},
	"aura": {
		2: {"Legendary": 50},
		3: {"Cosmic": 20},
		4: {"Secret": 5},
		5: {"Secret": 10},
	},
}

const BIG_RARITIES     = ["Mythic", "Legendary", "Cosmic", "Secret"]
const SPECIAL_RARITIES = ["Rare", "Epic", "Mythic", "Legendary", "Cosmic", "Secret"]

@onready var background        = $Background
@onready var crystal_phase     = $CrystalPhase
@onready var crystal_emoji     = $CrystalPhase/CrystalEmoji
@onready var instruction_label = $CrystalPhase/InstructionLabel
@onready var result_phase      = $ResultPhase
@onready var continue_btn      = $ResultPhase/ContinueBtn
@onready var result_emoji      = $ResultPhase/ResultPanel/ResultContent/ResultEmoji
@onready var result_name       = $ResultPhase/ResultPanel/ResultContent/ResultName
@onready var result_rarity     = $ResultPhase/ResultPanel/ResultContent/ResultRarity
@onready var result_owned      = $ResultPhase/ResultPanel/ResultContent/ResultOwned
@onready var flash_overlay     = $FlashOverlay
@onready var rarity_announce   = $RarityAnnounce
@onready var rarity_label      = $RarityAnnounce/RarityLabel

@onready var dots = [
	$CrystalPhase/PressDotsContainer/Dot1,
	$CrystalPhase/PressDotsContainer/Dot2,
	$CrystalPhase/PressDotsContainer/Dot3,
	$CrystalPhase/PressDotsContainer/Dot4,
	$CrystalPhase/PressDotsContainer/Dot5,
]

func _ready() -> void:
	result_phase.visible    = false
	crystal_phase.visible   = true
	flash_overlay.visible   = false
	rarity_announce.visible = false
	continue_btn.pressed.connect(on_continue_pressed)

	var start_rarity  = CRYSTAL_START_RARITY.get(crystal_id, "Common")
	guaranteed_rarity = start_rarity
	current_bg_rarity = start_rarity

	background.color = RARITY_COLORS[start_rarity] * 0.3

	var crystal = GameData.get_crystal(crystal_id)
	if not crystal.is_empty():
		crystal_emoji.text = crystal["emoji"]

	for dot in dots:
		dot.modulate = Color(1, 1, 1, 0.2)

	start_bg_pulse(RARITY_COLORS[start_rarity])

func start_bg_pulse(color: Color) -> void:
	if bg_tween:
		bg_tween.kill()
	bg_tween = create_tween().set_loops()
	bg_tween.tween_property(background, "color", color * 0.45, 0.6)
	bg_tween.tween_property(background, "color", color * 0.15, 0.6)

func _input(event: InputEvent) -> void:
	if not can_press or result_phase.visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		on_press()
	elif event is InputEventScreenTouch and event.pressed:
		on_press()

func on_press() -> void:
	if presses >= NEEDED:
		return
	presses += 1

	dots[presses - 1].modulate = Color(0.54, 0.36, 0.97, 1.0)
	shake_crystal(presses * 4.0)

	var tween = create_tween()
	tween.tween_property(crystal_emoji, "scale", Vector2(1.0 + presses * 0.05, 1.0 + presses * 0.05), 0.1)
	tween.tween_property(crystal_emoji, "scale", Vector2(1.0, 1.0), 0.15)

	var upgraded = try_upgrade_rarity(presses)
	if upgraded != "":
		can_press = false
		await show_rarity_upgrade(upgraded)
		can_press = true

	var remaining = NEEDED - presses
	if remaining > 0:
		instruction_label.text = "ENCORE %d FOIS..." % remaining
	else:
		instruction_label.text = "!!!"
		can_press = false
		await get_tree().create_timer(0.3).timeout
		reveal_phonk()

func try_upgrade_rarity(click: int) -> String:
	var chances = UPGRADE_CHANCES.get(crystal_id, {})
	if not click in chances:
		return ""
	var click_chances = chances[click]
	for rarity in click_chances:
		var roll = randf() * 100.0
		if roll <= click_chances[rarity]:
			var current_idx = RARITY_ORDER.find(current_bg_rarity)
			var new_idx     = RARITY_ORDER.find(rarity)
			if new_idx > current_idx:
				current_bg_rarity = rarity
				guaranteed_rarity = rarity
				return rarity
	return ""

func show_rarity_upgrade(rarity: String) -> void:
	var color = RARITY_COLORS[rarity]

	if bg_tween:
		bg_tween.kill()

	var tween_bg = create_tween()
	tween_bg.tween_property(background, "color", color * 0.6, 0.15)
	await tween_bg.finished

	if rarity in BIG_RARITIES:
		shake_screen()
		await get_tree().create_timer(0.1).timeout
		shake_screen()
	else:
		shake_screen()

	rarity_announce.visible  = true
	rarity_announce.modulate = Color(1, 1, 1, 0)
	rarity_label.text        = rarity.to_upper() + (" !!!" if rarity in BIG_RARITIES else " !")
	rarity_label.add_theme_color_override("font_color", color)
	rarity_label.scale = Vector2(2.0, 2.0)

	var tween_in = create_tween()
	tween_in.set_parallel(true)
	tween_in.tween_property(rarity_announce, "modulate", Color(1, 1, 1, 1), 0.2)
	tween_in.tween_property(rarity_label, "scale", Vector2(1.0, 1.0), 0.35).set_trans(Tween.TRANS_BACK)
	await tween_in.finished

	var display_time = 1.2 if rarity in BIG_RARITIES else 0.7
	await get_tree().create_timer(display_time).timeout

	var tween_out = create_tween()
	tween_out.tween_property(rarity_announce, "modulate", Color(1, 1, 1, 0), 0.2)
	await tween_out.finished
	rarity_announce.visible = false

	start_bg_pulse(color)

func reveal_phonk() -> void:
	var phonk = roll_with_minimum(guaranteed_rarity)
	if phonk.is_empty():
		return

	PlayerData.use_crystal(crystal_id)
	PlayerData.add_phonk(phonk["id"])

	# XP Pass
	PassManager.on_crystal_opened()
	if PlayerData.owned.get(phonk["id"], 0) == 1:
		PassManager.on_new_phonk()

	var rarity       = phonk["rarity"]
	var rarity_color = RARITY_COLORS.get(rarity, Color.WHITE)

	var current_idx = RARITY_ORDER.find(current_bg_rarity)
	var final_idx   = RARITY_ORDER.find(rarity)
	if final_idx > current_idx:
		await show_rarity_upgrade(rarity)
	else:
		await do_flash()

	if bg_tween:
		bg_tween.kill()
	var tween = create_tween()
	tween.tween_property(background, "color", rarity_color * 0.4, 0.4)

	shake_screen()

	# Affiche l'image ou l'emoji
	var img_path = "res://assets/images/phonks/phonk_%d.png" % phonk["id"]
	if result_emoji is TextureRect:
		if ResourceLoader.exists(img_path):
			result_emoji.texture = load(img_path)
		else:
			result_emoji.texture = null
	else:
		result_emoji.text = phonk["emoji"]

	result_name.text  = phonk["name"]
	result_rarity.text = rarity
	result_rarity.add_theme_color_override("font_color", rarity_color)
	var count = PlayerData.owned.get(phonk["id"], 1)
	result_owned.text = "Possédée : x%d" % count

	await get_tree().create_timer(0.2).timeout
	crystal_phase.visible = false
	result_phase.visible  = true
	result_phase.modulate = Color(1, 1, 1, 0)
	result_phase.scale    = Vector2(0.5, 0.5)
	var tween2 = create_tween()
	tween2.set_parallel(true)
	tween2.tween_property(result_phase, "modulate", Color(1, 1, 1, 1), 0.4)
	tween2.tween_property(result_phase, "scale", Vector2(1.0, 1.0), 0.4).set_trans(Tween.TRANS_BACK)

func roll_with_minimum(min_rarity: String) -> Dictionary:
	var min_idx = RARITY_ORDER.find(min_rarity)
	var pool    = []
	for phonk in GameData.PHONKS:
		var phonk_idx = RARITY_ORDER.find(phonk["rarity"])
		if phonk_idx >= min_idx:
			pool.append(phonk)
	if pool.is_empty():
		return GameData.PHONKS[0]
	var weights = {
		"Common":70.0, "Rare":22.0, "Epic":6.0,
		"Mythic":1.5, "Legendary":0.4, "Cosmic":0.09, "Secret":0.01
	}
	var total_weight = 0.0
	for p in pool:
		total_weight += weights.get(p["rarity"], 1.0)
	var roll  = randf() * total_weight
	var cumul = 0.0
	for p in pool:
		cumul += weights.get(p["rarity"], 1.0)
		if roll <= cumul:
			return p
	return pool[pool.size() - 1]

func do_flash() -> void:
	flash_overlay.visible  = true
	flash_overlay.modulate = Color(1, 1, 1, 0)
	var tween = create_tween()
	tween.tween_property(flash_overlay, "modulate", Color(1, 1, 1, 1), 0.1)
	tween.tween_property(flash_overlay, "modulate", Color(1, 1, 1, 0), 0.3)
	await tween.finished
	flash_overlay.visible = false

func shake_crystal(intensity: float) -> void:
	var original_pos = crystal_emoji.position
	var tween = create_tween()
	for i in range(4):
		var offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		tween.tween_property(crystal_emoji, "position", original_pos + offset, 0.05)
	tween.tween_property(crystal_emoji, "position", original_pos, 0.05)

func shake_screen() -> void:
	var original = crystal_phase.position
	var tween = create_tween()
	for i in range(6):
		var offset = Vector2(randf_range(-12, 12), randf_range(-12, 12))
		tween.tween_property(crystal_phase, "position", original + offset, 0.04)
	tween.tween_property(crystal_phase, "position", original, 0.04)

func on_continue_pressed() -> void:
	var main = get_tree().get_root().get_node_or_null("Main")
	if main:
		main.go_to_screen("crystals")
