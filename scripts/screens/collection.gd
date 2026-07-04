extends Control

const PhonkCardScene = preload("res://scenes/components/phonk_card.tscn")

@onready var phonk_grid       = $ScrollContainer/MarginContainer/VBoxContainer/PhonkGrid
@onready var collection_title = $ScrollContainer/MarginContainer/VBoxContainer/ProgressHeader/CollectionTitle
@onready var collection_pct   = $ScrollContainer/MarginContainer/VBoxContainer/ProgressHeader/CollectionPct
@onready var progress_bar     = $ScrollContainer/MarginContainer/VBoxContainer/ProgressBar
func _ready() -> void:
	_update_ui()

func _update_ui() -> void:
	# Vide la grille
	for child in phonk_grid.get_children():
		child.queue_free()

	var total    = GameData.PHONKS.size()
	var discovered = PlayerData.get_discovered_count()
	var pct      = int(float(discovered) / float(total) * 100.0)

	collection_title.text = "COLLECTION %d/%d" % [discovered, total]
	collection_pct.text   = "%d%%" % pct
	progress_bar.value    = pct

	# Crée une carte pour chaque Phonk
	for phonk_data in GameData.PHONKS:
		var count      = PlayerData.owned.get(phonk_data["id"], 0)
		var is_disc    = count > 0
		var level      = PlayerData.levels.get(phonk_data["id"], 1)
		var is_equipped = PlayerData.equipped_id == phonk_data["id"]

		var card = PhonkCardScene.instantiate()
		phonk_grid.add_child(card)
		card.setup(phonk_data, is_disc, level, is_equipped)

		if is_disc:
			card.equip_requested.connect(_on_equip_requested)

func _on_equip_requested(phonk_id: int) -> void:
	# Ouvre le panneau de détail
	var detail_scene = load("res://scenes/screens/phonk_detail.tscn")
	var detail = detail_scene.instantiate()
	add_child(detail)
	detail.setup(phonk_id)
	# Quand le détail se ferme, rafraîchit la collection
	detail.tree_exited.connect(_update_ui)
