extends CharacterBody2D

var speed = 200
var can_move = true

# Variables pour la liberté totale du joueur
func player_name = "Joueur"
var job = "Sans emploi"
var family_status = "Célibataire"
var wealth = 0
var happiness = 50
var day = 1

func _ready():
	update_display()

func _physics_process(delta):
	if not can_move:
		return
	
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_dir * speed
	move_and_slide()

	if input_dir != Vector2.ZERO:
		# Changer la couleur légèrement quand on bouge
		$Sprite.color = Color(0.3, 0.5, 0.9)
	else:
		$Sprite.color = Color(0.2, 0.4, 0.8)

func _input(event):
	# Touches pour interagire avec la liberté totale
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_J:
				change_job()
			KEY_F:
				toggle_family()
			KEY_E:
				earn_money()
			KEY_R:
				rest()

func change_job():
	var jobs = ["Sans emploi", "Développeur", "Artisan", "Commerçant", "Artiste", "Enseignant"]
	var current_index = jobs.find(job)
	job = jobs[(current_index + 1) % jobs.size()]
	print("Nouveau métier : ", job)
	update_display()

func toggle_family():
	if family_status == "Célibataire":
		family_status = "En couple"
	elif family_status == "En couple":
		family_status = "Famille"
	else:
		family_status = "Célibataire"
	print("Statut : ", family_status)
	update_display()

func earn_money():
	wealth += 10
	happiness = min(100, happiness + 5)
	print("Gagnez de l'argent ! Total : ", wealth, "€")
	update_display()

func rest():
	happiness = min(100, happiness + 10)
	day += 1
	print("Journée ", day, " - Bonheur : ", happiness)
	update_display()

func update_display():
	# Afficher les stats à l'écran (sera amélioré plus tard)
	print("=== ", player_name, " ===")
	print("Métier : ", job)
	print("Famille : ", family_status)
	print("Argent : ", wealth, "€")
	print("Bonheur : ", happiness, "/100")
	print("Jour : ", day)
	print("=================")
