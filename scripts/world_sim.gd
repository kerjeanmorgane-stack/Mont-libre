extends Node

signal world_event(text: String)

const PLAYER_REALM := "Valdoria"
const EVENT_INTERVAL := 20.0

var factions: Array[Dictionary] = []
var event_timer := 0.0


func _ready() -> void:
	factions = [
		{"name": "Empire de Karg", "relation": "paix", "power": 80},
		{"name": "Duché de Lumer", "relation": "alliance", "power": 40},
		{"name": "Clans des Hautes-Terres", "relation": "paix", "power": 50},
		{"name": "Marches de Veyr", "relation": "paix", "power": 35},
	]
	event_timer = EVENT_INTERVAL * 0.5


func _process(delta: float) -> void:
	event_timer += delta
	if event_timer >= EVENT_INTERVAL:
		event_timer = 0.0
		_tick()


func _tick() -> void:
	_diplomacy_tick()
	_advisor_tick()
	_village_event()


func _emit(text: String) -> void:
	world_event.emit(text)
	print(text)


func _diplomacy_tick() -> void:
	if factions.is_empty():
		return
	var faction: Dictionary = factions[randi() % factions.size()]
	var roll := randf()
	match faction.relation:
		"paix":
			if roll < 0.20:
				faction.relation = "guerre"
				_emit("⚔️ %s déclare la guerre à %s !" % [faction.name, PLAYER_REALM])
				GameState.announce("Guerre avec %s : bonheur -8, impôts de guerre -5 pièces" % faction.name)
				GameState.adjust_happiness(-8)
				GameState.wealth = maxi(0, GameState.wealth - 5)
				GameState.stats_changed.emit()
			elif roll < 0.28:
				faction.relation = "alliance"
				_emit("🤝 Alliance scellée avec %s !" % faction.name)
				GameState.announce("Alliance avec %s : les échanges rapportent +15 pièces" % faction.name)
				GameState.earn_money(15)
		"guerre":
			if roll < 0.35:
				faction.relation = "paix"
				_emit("🕊️ Paix signée avec %s." % faction.name)
				GameState.announce("La paix revient avec %s. Bonheur +5" % faction.name)
				GameState.adjust_happiness(5)
		"alliance":
			if roll < 0.06:
				faction.relation = "paix"
				_emit("💔 %s rompt son alliance avec %s." % [faction.name, PLAYER_REALM])
				GameState.announce("Alliance rompue avec %s. Bonheur -5" % faction.name)
				GameState.adjust_happiness(-5)


func _advisor_tick() -> void:
	if GameState.advisor == "":
		return
	GameState.advisor_loyalty = maxi(0, GameState.advisor_loyalty - randi_range(0, 6))
	if GameState.advisor_loyalty < 30 and randf() < 0.35:
		var lost := int(GameState.wealth * 0.5)
		var traitor: String = GameState.advisor
		GameState.lose_advisor(lost)
		_emit("🗡️ TRAHISON ! %s, votre bras droit, vous a trahi et emporte %d pièces !" % [traitor, lost])
		GameState.announce("Trahison de %s ! -%d pièces, bonheur -25" % [traitor, lost])
	elif GameState.advisor_loyalty >= 80 and randf() < 0.20:
		GameState.advisor_gift(8)
		_emit("💰 %s gère brillamment les affaires du royaume : +8 pièces." % GameState.advisor)
	else:
		GameState.stats_changed.emit()


func _village_event() -> void:
	if randf() < 0.45:
		return
	var roll := randf()
	if roll < 0.25:
		_emit("🌾 Bonne récolte dans les champs ! Bonheur +5")
		GameState.adjust_happiness(5)
	elif roll < 0.45:
		_emit("🦠 Épidémie dans le village... Bonheur -5")
		GameState.adjust_happiness(-5)
	elif roll < 0.65:
		_emit("🏪 Les marchands affluent au marché : +5 pièces.")
		GameState.earn_money(5)
	elif roll < 0.85 and factions.size() >= 2:
		var a: Dictionary = factions[randi() % factions.size()]
		var b: Dictionary = factions[randi() % factions.size()]
		if a.name != b.name:
			_emit("🗡️ Des affrontements éclatent entre %s et %s !" % [a.name, b.name])
		else:
			_emit("🧙 Un voyageur conte des légendes étranges.")
	else:
		_emit("🧙 Un voyageur conte des légendes étranges.")
