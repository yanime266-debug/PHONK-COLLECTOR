extends Control

@onready var level_label      = $ScrollContainer/MarginContainer/VBoxContainer/HeaderPanel/HeaderContent/LevelLabel
@onready var xp_bar           = $ScrollContainer/MarginContainer/VBoxContainer/HeaderPanel/HeaderContent/XPBar
@onready var xp_label         = $ScrollContainer/MarginContainer/VBoxContainer/HeaderPanel/HeaderContent/XPLabel
@onready var points_label     = $ScrollContainer/MarginContainer/VBoxContainer/HeaderPanel/HeaderContent/PointsLabel
@onready var next_reward_label= $ScrollContainer/MarginContainer/VBoxContainer/NextRewardLabel
@onready var rewards_list     = $ScrollContainer/MarginContainer/VBoxContainer/RewardsList

func _ready() -> void:
	PassManager.level_up.connect(on_level_up)
	PassManager.xp_changed.connect(_update_ui)
	PlayerData.data_changed.connect(_update_ui)
	_update_ui()
	_build_rewards_list()

func _exit_tree() -> void:
	if PassManager.level_up.is_connected(on_level_up):
		PassManager.level_up.disconnect(on_level_up)
	if PassManager.xp_changed.is_connected(_update_ui):
		PassManager.xp_changed.disconnect(_update_ui)
	if PlayerData.data_changed.is_connected(_update_ui):
		PlayerData.data_changed.disconnect(_update_ui)

func _update_ui() -> void:
	var lvl = PlayerData.pass_level
	var xp  = PlayerData.pass_xp

	level_label.text   = "Niveau %d / %d" % [lvl, PassManager.MAX_LEVEL]
	xp_bar.value       = xp
	xp_label.text      = "%d / %d XP" % [xp, PassManager.XP_PER_LEVEL]
	points_label.text  = "⭐ %d Points Aura" % PlayerData.aura_points
	next_reward_label.text = "Prochain niveau : " + PassManager.get_next_reward_label()

func _build_rewards_list() -> void:
	for child in rewards_list.get_children():
		child.queue_free()

	for lvl in range(1, PassManager.MAX_LEVEL + 1):
		var reward = PassManager.REWARDS.get(lvl, {})
		var row    = _make_reward_row(lvl, reward)
		rewards_list.add_child(row)

func _make_reward_row(lvl: int, reward: Dictionary) -> PanelContainer:
	var panel   = PanelContainer.new()
	var hbox    = HBoxContainer.new()
	var lbl_lvl = Label.new()
	var lbl_rew = Label.new()
	var claimed = lvl <= PlayerData.pass_level

	lbl_lvl.text = "Niv. %d" % lvl
	lbl_lvl.custom_minimum_size = Vector2(70, 0)

	lbl_rew.text = reward.get("label", "—")
	lbl_rew.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if claimed:
		panel.modulate = Color(1, 1, 1, 0.4)
		lbl_rew.text  += "  ✅"

	hbox.add_child(lbl_lvl)
	hbox.add_child(lbl_rew)
	panel.add_child(hbox)
	return panel

func on_level_up(new_level: int, reward: Dictionary) -> void:
	# Affiche une notification de level up
	show_levelup_notif(new_level, reward.get("label", ""))
	_update_ui()
	_build_rewards_list()

func show_levelup_notif(lvl: int, reward_label: String) -> void:
	var notif = Label.new()
	notif.text = "🎉 NIVEAU %d ! %s" % [lvl, reward_label]
	notif.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notif.add_theme_font_size_override("font_size", 16)
	notif.position = Vector2(40, 100)
	add_child(notif)
	var tween = create_tween()
	tween.tween_property(notif, "position", Vector2(40, 60), 0.5)
	tween.tween_interval(1.5)
	tween.tween_property(notif, "modulate", Color(1, 1, 1, 0), 0.5)
	await tween.finished
	notif.queue_free()
