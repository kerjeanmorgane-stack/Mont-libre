extends CanvasLayer

signal regenerate_requested

var stats_label: Label
var hint_label: Label
var toast_label: Label
var chronicle_label: Label
var toast_time := 0.0
var chronicle_lines: Array[String] = []
var player


func _ready() -> void:
	layer = 10

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(300, 0)
	add_child(panel)

	stats_label = Label.new()
	stats_label.add_theme_font_size_override("font_size", 16)
	panel.add_child(stats_label)

	var chron_panel := PanelContainer.new()
	chron_panel.anchor_left = 1.0
	chron_panel.anchor_right = 1.0
	chron_panel.offset_left = -340.0
	chron_panel.offset_right = -16.0
	chron_panel.offset_top = 16.0
	add_child(chron_panel)

	chronicle_label = Label.new()
	chronicle_label.add_theme_font_size_override("font_size", 14)
	chronicle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chronicle_label.custom_minimum_size = Vector2(300, 0)
	chronicle_label.text = "📜 Chronique\n(le monde évolue tout seul...)"
	chron_panel.add_child(chronicle_label)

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

	var interact_button := Button.new()
	interact_button.text = "⚔ Interagir"
	interact_button.anchor_left = 1.0
	interact_button.anchor_right = 1.0
	interact_button.anchor_top = 1.0
	interact_button.anchor_bottom = 1.0
	interact_button.offset_left = -200.0
	interact_button.offset_right = -16.0
	interact_button.offset_top = -100.0
	interact_button.offset_bottom = -16.0
	interact_button.pressed.connect(_on_interact_pressed)
	add_child(interact_button)

	var regen_button := Button.new()
	regen_button.text = "🌍 Nouveau monde"
	regen_button.anchor_left = 1.0
	regen_button.anchor_right = 1.0
	regen_button.anchor_top = 1.0
	regen_button.anchor_bottom = 1.0
	regen_button.offset_left = -200.0
	regen_button.offset_right = -16.0
	regen_button.offset_top = -160.0
	regen_button.offset_bottom = -110.0
	regen_button.pressed.connect(_on_regen_pressed)
	add_child(regen_button)

	GameState.stats_changed.connect(_refresh)
	GameState.message_posted.connect(_on_message)
	WorldSim.world_event.connect(_on_world_event)
	_refresh()


func _process(delta: float) -> void:
	if toast_time > 0.0:
		toast_time -= delta
		if toast_time <= 0.0:
			toast_label.text = ""


func _on_interact_pressed() -> void:
	if player != null and player.has_method("interact"):
		player.interact()


func _on_regen_pressed() -> void:
	regenerate_requested.emit()


func set_hint(text: String) -> void:
	hint_label.text = text


func _refresh() -> void:
	var text := "%s — Jour %d\nMétier : %s\nFamille : %s\nPièces : %d\nBonheur : %d/100\nMonde #%d" % [
		GameState.player_name,
		GameState.day,
		GameState.job,
		GameState.family_status,
		GameState.wealth,
		GameState.happiness,
		GameState.world_seed
	]
	if GameState.advisor != "":
		text += "\nBras droit : %s (%d%%)" % [GameState.advisor, GameState.advisor_loyalty]
	stats_label.text = text


func _on_message(text: String) -> void:
	toast_label.text = text
	toast_time = 4.0


func _on_world_event(text: String) -> void:
	chronicle_lines.push_front(text)
	if chronicle_lines.size() > 5:
		chronicle_lines.resize(5)
	chronicle_label.text = "📜 Chronique\n" + "\n".join(chronicle_lines)
