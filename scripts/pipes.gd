extends Area2D

@export var speed = 200.0 

func _process(delta):
	# Borular sadece oyun "PLAY" durumundayken sola kaysın (Ölünce dursunlar)
	if get_tree().current_scene.game_state == "PLAY":
		position.x -= speed * delta

		if position.x < -100:
			queue_free()

func _on_body_entered(body):
	if body.name == "bird":
		# Kuş çarptığında oyunu bitir
		get_tree().current_scene.game_over()

func _on_score_area_body_entered(body):
	if body.name == "bird":
		get_tree().current_scene.add_score()
