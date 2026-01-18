extends Node2D

@onready var player_paddle: CharacterBody2D = $PlayerPaddle
@onready var ai_paddle: CharacterBody2D = $AIPaddle
@onready var ball: CharacterBody2D = $Ball
@onready var player_score_label: Label = $UI/PlayerScoreLabel
@onready var ai_score_label: Label = $UI/AIScoreLabel
@onready var game_over_label: Label = $UI/GameOverLabel
@onready var start_message_label: Label = $UI/StartMessageLabel

@onready var paddle_hit_sound: AudioStreamPlayer = $Sounds/PaddleHitSound
@onready var wall_hit_sound: AudioStreamPlayer = $Sounds/WallHitSound
@onready var score_sound: AudioStreamPlayer = $Sounds/ScoreSound

var player_score: int = 0
var ai_score: int = 0
var win_score: int = 11
var game_active: bool = false
var game_started: bool = false

func _ready():
	# Connect ball signals
	ball.scored.connect(_on_ball_scored)
	ball.paddle_hit.connect(_on_paddle_hit)
	ball.wall_hit.connect(_on_wall_hit)
	
	# Set paddle properties
	player_paddle.is_ai = false
	ai_paddle.is_ai = true
	
	update_score_display()

	# Initial game state
	start_message_label.visible = true
	game_over_label.visible = false
	ball.set_physics_process(false)
	ball.position = get_viewport_rect().size / 2


func _process(delta):
	if game_active and ai_paddle:
		# AI paddle follows ball
		if ball:
			ai_paddle.move_ai_toward(ball.position.y, delta)

func _on_ball_scored(side: String):
	score_sound.play()
	
	if side == "left":
		ai_score += 1
	else:
		player_score += 1
	
	update_score_display()
	check_win_condition()

func _on_paddle_hit():
	paddle_hit_sound.play()

func _on_wall_hit():
	wall_hit_sound.play()

func update_score_display():
	player_score_label.text = str(player_score)
	ai_score_label.text = str(ai_score)

func check_win_condition():
	if player_score >= win_score:
		game_over_label.text = "You Win!"
		game_over_label.visible = true
		game_active = false
	elif ai_score >= win_score:
		game_over_label.text = "AI Wins!"
		game_over_label.visible = true
		game_active = false

func _input(event):
	if event is InputEventKey and event.pressed and not game_active:
		if not game_started:
			# Start the game for the first time
			game_started = true
			game_active = true
			start_message_label.visible = false
			ball.set_physics_process(true)
			ball.reset_ball()
		else:
			# Restart game after game over
			player_score = 0
			ai_score = 0
			update_score_display()
			game_active = true
			game_over_label.visible = false
			ball.reset_ball()
