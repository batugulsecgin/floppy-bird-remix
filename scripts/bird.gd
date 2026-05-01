extends CharacterBody2D

@export var jump_force = -400.0 
@export var gravity = 1200.0

var max_up_angle = deg_to_rad(-30)
var max_down_angle = deg_to_rad(90)

# Sesi koda tanımlıyoruz
@onready var flap_sound = $FlapSound

func _physics_process(delta):
	# Başlangıç ekranında sabit dur
	if get_parent().game_state == "START":
		rotation = 0
		return
		
	# Yerçekimi uygula
	velocity.y += gravity * delta

	# Zıplama kontrolü
	if Input.is_action_just_pressed("flap") and get_parent().game_state == "PLAY":
		velocity.y = jump_force
		flap_sound.play() # Zıpladığında sesi çal

	# Hareketi uygula
	move_and_slide()
	
	# Tavan kontrolü
	if position.y < 0:
		position.y = 0
		velocity.y = 0
		# Kuş tavana değdiği an oyunu "yere çarpmış" gibi bitir
		get_parent().game_over(true)
		
	# Rotasyon efekti
	if (get_parent().game_state == "PLAY" or get_parent().game_state == "OVER") and not is_on_floor():
		if velocity.y < 0:
			rotation = max_up_angle
		else:
			rotation = lerp(rotation, max_down_angle, 3.5 * delta)
