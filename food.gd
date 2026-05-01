extends Area2D

# ─── State ────────────────────────────────────────────────────────────────────
var fall_speed  : float = 180.0
var game_ref    : Node  = null
var active      : bool  = true
var screen_height : float = 0.0

# ─── Ready ────────────────────────────────────────────────────────────────────
func _ready() -> void:
	screen_height = get_viewport_rect().size.y
	body_entered.connect(_on_body_entered)

# ─── Init (called by game.gd after instantiation) ────────────────────────────
func init(speed: float, game: Node) -> void:
	fall_speed = speed
	game_ref   = game

# ─── Process ──────────────────────────────────────────────────────────────────
func _process(delta: float) -> void:
	if not active or get_tree().paused:
		return

	position.y += fall_speed * delta

	# Fell off screen → miss
	if position.y > screen_height + 60.0:
		_on_missed()

# ─── Collision with basket ────────────────────────────────────────────────────
func _on_body_entered(body: Node) -> void:
	if not active:
		return
	if body.is_in_group("basket_kirby"):
		_on_caught()

# ─── Outcomes ────────────────────────────────────────────────────────────────
func _on_caught() -> void:
	active = false
	if game_ref:
		game_ref.food_caught()
	queue_free()

func _on_missed() -> void:
	active = false
	if game_ref:
		game_ref.food_missed()
	queue_free()

# ─── Called by game when game over freezes everything ────────────────────────
func stop_falling() -> void:
	active = false
