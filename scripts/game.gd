extends Node2D

@export var pipe_scene: PackedScene 
var score = 0
var game_state = "START" 

# UI elementlerimiz
@onready var score_container = $CanvasLayer/ScoreContainer
@onready var start_message = $CanvasLayer/StartMessage
@onready var game_over_message = $CanvasLayer/GameOverMessage
@onready var pipe_spawner = $PipeSpawner

# Hareketli katmanlarımız
@onready var sky_bg = $SkyBackground
@onready var ground_bg = $GroundBackground

# Ses elementlerimiz
@onready var score_sound = $ScoreSound
@onready var hit_sound = $HitSound
@onready var die_sound = $DieSound # YENİ SESİMİZ BURADA

func _ready():
	pipe_spawner.stop()
	score_container.hide()
	start_message.show()
	game_over_message.hide()
	update_score_ui()

func _process(delta):
	if Input.is_action_just_pressed("flap"):
		if game_state == "START":
			start_game()
		elif game_state == "OVER":
			get_tree().reload_current_scene() 
			
	if game_state == "PLAY":
		sky_bg.scroll_base_offset.x -= 100 * delta
		ground_bg.scroll_base_offset.x -= 200 * delta

func start_game():
	game_state = "PLAY"
	start_message.hide()
	score_container.show()
	pipe_spawner.start()

func _on_pipe_spawner_timeout():
	var new_pipe = pipe_scene.instantiate()
	var random_y = randf_range(-270.0, -45.0) 
	new_pipe.position = Vector2(450, random_y)
	add_child(new_pipe)

# Parametre ekledik: Kuş doğrudan yere mi çarptı? (Varsayılan: Hayır)
func game_over(is_ground_hit = false):
	if game_state == "OVER": return 
	
	game_state = "OVER"
	game_over_message.show()
	pipe_spawner.stop()
	
	# Her halükarda çarpma (hit) sesini çal
	hit_sound.play() 
	
	# Eğer doğrudan yere çarpmadıysa (yani boruya çarptıysa), düşme (die) sesini de çal
	if not is_ground_hit:
		die_sound.play()

func add_score():
	if game_state == "PLAY":
		score += 1
		update_score_ui()
		score_sound.play()

func update_score_ui():
	for child in score_container.get_children():
		child.queue_free()
		
	var score_str = str(score)
	for digit in score_str:
		var texture_rect = TextureRect.new()
		texture_rect.texture = load("res://assets/UI/Numbers/" + digit + ".png")
		score_container.add_child(texture_rect)

# Zemin Çarpışması
func _on_ground_area_body_entered(body):
	if body.name == "bird":
		# Doğrudan yere çarptığı için 'true' parametresini gönderiyoruz. 
		# Böylece sadece hit çalacak, die çalmayacak.
		game_over(true)
