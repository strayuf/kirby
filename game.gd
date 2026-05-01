extends Node2D

# ─── Exports (set in Inspector) ───────────────────────────────────────────────
@export var food_scene   : PackedScene
@export var bomb_scene   : PackedScene

# ─── Constants ────────────────────────────────────────────────────────────────
const INITIAL_SPAWN_INTERVAL : float = 1.2
const MIN_SPAWN_INTERVAL     : float = 0.28
const SPEED_RAMP             : float = 0.025   # interval reduction per second
const INITIAL_FALL_SPEED     : float = 180.0
const MAX_FALL_SPEED         : float = 580.0
const SPEED_INCREASE_RATE    : float = 14.0    # px/s per second of gameplay
const MAX_LIVES              : int   = 3

# ─── State ────────────────────────────────────────────────────────────────────
var score        : int   = 0
var lives        : int   = MAX_LIVES
var elapsed      : float = 0.0
var current_fall_speed : float = INITIAL_FALL_SPEED
var is_paused    : bool  = false
var game_active  : bool  = false

# ─── Node references ──────────────────────────────────────────────────────────
@onready var spawn_timer : Timer   = $SpawnTimer
@onready var hud         : CanvasLayer = $HUD
@onready var basket      : CharacterBody2D = $Basket

# Computed spawn boundaries
var spawn_margin : float = 40.0
var screen_width : float = 0.0

# ─── Ready ────────────────────────────────────────────────────────────────────
func _ready() -> void:
	screen_width = get_viewport_rect().size.x
	spawn_timer.wait_time = INITIAL_SPAWN_INTERVAL
	spawn_timer.one_shot  = false
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	hud.update_lives(lives)
	hud.update_score(score)
	hud.show_start_screen()

# ─── Process ──────────────────────────────────────────────────────────────────
func _process(delta: float) -> void:
	if not game_active or is_paused:
		return

	elapsed += delta

	# Ramp fall speed over time
	current_fall_speed = minf(
		INITIAL_FALL_SPEED + elapsed * SPEED_INCREASE_RATE,
		MAX_FALL_SPEED
	)

	# Ramp spawn interval down (more frequent spawns)
	var new_interval : float = maxf(
		INITIAL_SPAWN_INTERVAL - elapsed * SPEED_RAMP,
		MIN_SPAWN_INTERVAL
	)
	if abs(spawn_timer.wait_time - new_interval) > 0.02:
		spawn_timer.wait_time = new_interval

# ─── Public API ───────────────────────────────────────────────────────────────
func start_game() -> void:
	score = 0
	lives = MAX_LIVES
	elapsed = 0.0
	current_fall_speed = INITIAL_FALL_SPEED
	is_paused   = false
	game_active = true

	# Clear any leftover items
	for child in get_children():
		if child.is_in_group("falling"):
			child.queue_free()

	basket.reset_position()
	hud.update_lives(lives)
	hud.update_score(score)
	hud.hide_overlays()
	spawn_timer.start()

func pause_game() -> void:
	if not game_active:
		return
	is_paused = not is_paused
	spawn_timer.paused = is_paused
	get_tree().paused = is_paused
	hud.set_paused_ui(is_paused)

func restart_game() -> void:
	get_tree().paused = false
	start_game()

func go_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func food_caught() -> void:
	score += 10
	hud.update_score(score)
	hud.show_score_popup("+10")

func food_missed() -> void:
	lives -= 1
	hud.update_lives(lives)
	hud.flash_lives()
	if lives <= 0:
		_trigger_game_over()

func bomb_hit() -> void:
	# Hitting a bomb = instant game over regardless of lives
	lives = 0
	hud.update_lives(lives)
	_trigger_game_over()

# ─── Private ──────────────────────────────────────────────────────────────────
func _trigger_game_over() -> void:
	game_active = false
	spawn_timer.stop()
	get_tree().call_group("falling", "stop_falling")
	hud.show_game_over(score)

func _on_spawn_timer_timeout() -> void:
	_spawn_item()

func _spawn_item() -> void:
	# 30 % chance to spawn a bomb, increases slightly with elapsed time
	var bomb_chance : float = minf(0.30 + elapsed * 0.002, 0.55)
	var is_bomb     : bool  = randf() < bomb_chance
	var scene       : PackedScene = bomb_scene if is_bomb else food_scene

	var item : Node2D = scene.instantiate()
	add_child(item)
	item.add_to_group("falling")

	var x_pos : float = randf_range(spawn_margin, screen_width - spawn_margin)
	item.global_position = Vector2(x_pos, -40.0)
	item.init(current_fall_speed, self)


func _on_btn_start_pressed() -> void:
	pass # Replace with function body.


func _on_btn_pause_pressed() -> void:
	pass # Replace with function body.


func _on_btn_main_menu_pressed() -> void:
	pass # Replace with function body.


func _on_btn_resume_pressed() -> void:
	pass # Replace with function body.


func _on_btn_restart_pressed() -> void:
	pass # Replace with function body.
