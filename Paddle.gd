extends CharacterBody2D

@export var paddle_speed: float = 400.0
@export var is_ai: bool = false

var screen_size: Vector2
var min_y: float
var max_y: float

func _ready():
	screen_size = get_viewport_rect().size
	
	# Get paddle height to calculate boundaries
	var collision_shape = $CollisionShape2D
	if collision_shape:
		var shape = collision_shape.shape as RectangleShape2D
		if shape:
			var paddle_height = shape.size.y
			min_y = paddle_height / 2
			max_y = screen_size.y - paddle_height / 2

func _physics_process(delta):
	if not is_ai:
		handle_player_input(delta)
	
	# Clamp position to screen bounds
	position.y = clamp(position.y, min_y, max_y)
	move_and_slide()

func handle_player_input(delta):
	var direction = 0
	
	if Input.is_action_pressed("ui_up"):
		direction = -1
	elif Input.is_action_pressed("ui_down"):
		direction = 1
	
	velocity.y = direction * paddle_speed
	velocity.x = 0

func move_ai_toward(target_y: float, delta: float):
	var direction = 0
	var distance = target_y - position.y
	
	# Add slight imperfection - don't move if too close
	if abs(distance) > 10:
		if distance > 0:
			direction = 1
		else:
			direction = -1
		
		# Slight delay in AI reaction (makes it beatable)
		velocity.y = direction * paddle_speed * 0.85
	else:
		velocity.y = 0
	
	velocity.x = 0
