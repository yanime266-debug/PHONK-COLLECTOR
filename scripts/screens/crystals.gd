extends Control

const CrystalCardScene = preload("res://scenes/components/crystal_card.tscn")

@onready var inventory_grid = $ScrollContainer/VBoxContainer/InventoryGrid
@onready var empty_label    = $ScrollContainer/VBoxContainer/EmptyLabel

func _ready() -> void:
	_update_ui()

func _exit_tree() -> void:
	if PlayerData.data_changed.is_connected(_update_ui):
		PlayerData.data_changed.disconnect(_update_ui)

func _update_ui() -> void:
	for child in inventory_grid.get_children():
		child.queue_free()

	var has_any = false

	for crystal in GameData.CRYSTALS:
		var count = PlayerData.crystals.get(crystal["id"], 0)
		if count <= 0:
			continue
		has_any = true
		var card = CrystalCardScene.instantiate()
		inventory_grid.add_child(card)
		card.setup(crystal, count)
		card.open_requested.connect(_on_open_requested)

	empty_label.visible = not has_any

func _on_open_requested(crystal_id: String) -> void:
	var main = get_tree().get_root().get_node_or_null("Main")
	if main == null:
		push_error("Main introuvable")
		return
	main.load_opening(crystal_id)
