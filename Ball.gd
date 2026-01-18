extends CharacterBody2D

@export var ball_speed: float = 300.0
@export var speed_increase: float = 1.05

var initial_velocity: Vector2
var screen_size: Vector2

signal scored(side: String)  # "left" or "right"
signal paddle_hit
signal wall_hit

func _ready():
	screen_size = get_viewport_rect().size
	reset_ball()

func reset_ball():
	# Center the ball (screen_size is set in _ready before this is called)
	if screen_size == Vector2.ZERO:
		screen_size = get_viewport_rect().size
	
	position = screen_size / 2
	
	# Random initial direction toward a player (not straight up/down)
	# Choose random angle between -60 and 60 degrees, then randomly go left or right
	var angle = randf_range(-PI / 3, PI / 3)  # -60 to 60 degrees
	var horizontal_direction = 1.0 if randf() < 0.5 else -1.0
	
	initial_velocity = Vector2(horizontal_direction * abs(cos(angle)), sin(angle)) * ball_speed
	velocity = initial_velocity

func _physics_process(delta):
	# Check if ball goes off screen (scoring) - check before moving
	if position.x < -20:
		scored.emit("left")
		reset_ball()
		return
	elif position.x > screen_size.x + 20:
		scored.emit("right")
		reset_ball()
		return

	var velocity_before_slide = velocity
	# Move the ball
	move_and_slide()
	
	# Check for collisions
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		var normal = collision.get_normal()
		
		# Determine collision type
		var is_wall = collider.name == "TopWall" or collider.name == "BottomWall"
		var is_paddle = collider.name == "PlayerPaddle" or collider.name == "AIPaddle"
		
		if is_wall:
			velocity = velocity_before_slide.bounce(normal)
			wall_hit.emit()
		elif is_paddle:
			# For paddles: calculate relative Y position (where on paddle the ball hit)
			var paddle = collider
			var collider_height = 100.0  # Paddle height
			var relative_hit_pos = (position.y - paddle.position.y) / (collider_height / 2.0)
			# Determine horizontal direction (ball bounces away from paddle)
			var horizontal_direction = 1.0 if normal.x > 0 else -1.0
			
			relative_hit_pos = clamp(relative_hit_pos, -1.0, 1.0)
			
			# Calculate angle based on hit position (max 60 degrees)
			var angle = relative_hit_pos * PI / 3
			
			# Calculate new speed based on pre-slide velocity
			var current_speed = max(velocity_before_slide.length(), ball_speed)
			var new_speed = min(current_speed * speed_increase, ball_speed * 2.0)
			
			# Create new velocity with angle-based bounce
			# For paddles: horizontal bounce (angle affects Y component)
			var new_velocity = Vector2(horizontal_direction * cos(angle), sin(angle))
			velocity = new_velocity.normalized() * new_speed
			paddle_hit.emit()

		# Ensure minimum velocity magnitude
		if velocity.length() < ball_speed * 0.5:
			velocity = velocity.normalized() * ball_speed * 0.5
		
		# Push ball away from collider to prevent sticking - can be smaller now
		position += normal * 1.0
		
		break  # Exit collision loop after handling collision
