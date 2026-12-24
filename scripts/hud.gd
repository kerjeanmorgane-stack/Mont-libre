extends CanvasLayer

var stats_label: Label
var hint_label: Label
var toast_label: Label
var toast_time := 0.0


func _ready() -> void:
	layer = 10

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(300, 0)
	add_child(panel)

	stats_label = Label.new()
	stats_label.add_theme_font_size_override("font_size", 16)
	panel.add_child(stats_label)

	hint_label = Label.new()
	hint_label.anchor_left = 0.5
	hint_label.anchor_right = 0.5
	hint_label.anchor_top = 1.0
	hint_label.anchor_bottom = 1.0
	hint_label.offset_left = -300.0
	hint_label.offset_right = 300.0
	hint_label.offset_top = -90.0
	hint_label.offset_bottom = -50.0
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 20)
	add_child(hint_label)

	toast_label = Label.new()
	toast_label.anchor_left = 0.5
	toast_label.anchor_right = 0.5
	toast_label.offset_left = -350.0
	toast_label.offset_right = 350.0
	toast_label.offset_top = 20.0
	toast_label.offset_bottom = 60.0
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 22)
	add_child(toast_label)

	GameState.stats_changed.connect(_refresh)
	GameState.message_posted.connect(_on_message)
	_refresh()


func _process(delta: float) -> void:
	if toast_time > 0.0:
		toast_time -= delta
		if toast_time <= 0.0:
			toast_label.text = ""


func set_hint(text: String) -> void:
	hint_label.text = text


func _refresh() -> void:
	stats_label.text = "%s — Jour %d\nMétier : %s\nFamille : %s\nPièces : %d\nBonheur : %d/100\nMonde #%d  [G] régénérer" % [
		GameState.player_name,
		GameState.day,
		GameState.job,
		GameState.family_status,
		GameState.wealth,
		GameState.happiness,
		GameState.world_seed
	]


func _on_message(text: String) -> void:
	toast_label.text = text
	toast_time = 4.0
