extends Node

signal stats_changed
signal message_posted(text: String)

const JOBS := [
	"Sans emploi", "Fermier", "Boulanger", "Boucher",
	"Forgeron", "Marchand", "Chevalier", "Artisan", "Barde"
]
const FAMILY_STATES := ["Célibataire", "En couple", "Marié", "Famille"]
const ADVISOR_NAMES := ["Aldric", "Brunhilde", "Gausse", "Isabeau", "Renaud", "Ysolde"]

var player_name := "Aventureur"
var job := "Sans emploi"
var family_status := "Célibataire"
var wealth := 10
var happiness := 50
var day := 1
var world_seed := 0
var advisor := ""
var advisor_loyalty := 0


func _ready() -> void:
	randomize()
	world_seed = randi()


func change_job() -> void:
	var index := JOBS.find(job)
	job = JOBS[(index + 1) % JOBS.size()]
	happiness = clampi(happiness + 3, 0, 100)
	_post("Vous êtes maintenant : %s" % job)
	stats_changed.emit()


func cycle_family() -> void:
	var index := FAMILY_STATES.find(family_status)
	family_status = FAMILY_STATES[(index + 1) % FAMILY_STATES.size()]
	happiness = clampi(happiness + 5, 0, 100)
	_post("Statut familial : %s" % family_status)
	stats_changed.emit()


func earn_money(amount: int = 10) -> void:
	wealth += amount
	happiness = clampi(happiness + 2, 0, 100)
	_post("+%d pièces ! Total : %d" % [amount, wealth])
	stats_changed.emit()


func spend_money(amount: int) -> bool:
	if wealth < amount:
		_post("Pas assez de pièces ! (%d nécessaires)" % amount)
		return false
	wealth -= amount
	stats_changed.emit()
	return true


func rest() -> void:
	day += 1
	happiness = clampi(happiness + 10, 0, 100)
	_post("Jour %d. Vous vous reposez bien." % day)
	stats_changed.emit()


func adjust_happiness(amount: int) -> void:
	happiness = clampi(happiness + amount, 0, 100)
	stats_changed.emit()


func castle_interaction() -> void:
	if job != "Chevalier":
		job = "Chevalier"
		happiness = clampi(happiness + 8, 0, 100)
		_post("Vous prêtez serment au château : vous êtes maintenant Chevalier !")
	elif advisor == "":
		advisor = ADVISOR_NAMES[randi() % ADVISOR_NAMES.size()]
		advisor_loyalty = 70
		_post("Vous nommez %s votre bras droit." % advisor)
	else:
		_post("Bras droit : %s — il vous semble %s." % [advisor, advisor_mood()])
	stats_changed.emit()


func advisor_mood() -> String:
	if advisor_loyalty >= 80:
		return "très loyal"
	elif advisor_loyalty >= 50:
		return "loyal"
	elif advisor_loyalty >= 30:
		return "inquiet"
	return "suspicieux"


func lose_advisor(lost: int) -> void:
	wealth = maxi(0, wealth - lost)
	advisor = ""
	advisor_loyalty = 0
	happiness = clampi(happiness - 25, 0, 100)
	stats_changed.emit()


func advisor_gift(amount: int) -> void:
	wealth += amount
	stats_changed.emit()


func announce(text: String) -> void:
	_post(text)


func _post(text: String) -> void:
	message_posted.emit(text)
	print(text)
