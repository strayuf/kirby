# bomb.gd
# Attach to: Bomb.tscn root (Area2D)
# A bomb falls from the top; catching it triggers instant game over.
# Missing it has no penalty (it just disappears off-screen).

extends Area2D

# ─── State ────────────────────────────────────────────────────────────────────
var fall_speed    : float = 180.0
var game_ref      : Node  = null
var active        : bool  = true
var screen_height : float = 0.0

# Optional: gentle rotation for visual flair
var rotation_speed : float = 1.8   # radians/sec

# ─── Ready ────────────────────────────────────────────────────────────────────
func _ready() -> void:
	screen_height = get_viewport_rect().size.y
	# Randomise rotation direction each spawn
	rotation_speed *= (1.0 if randf() > 0.5 else -1.0)
	body_entered.connect(_on_body_entered)

# ─── Init ─────────────────────────────────────────────────────────────────────
func init(speed: float, game: Node) -> void:
	fall_speed = speed
	game_ref   = game

# ─── Process ──────────────────────────────────────────────────────────────────
func _process(delta: float) -> void:
	if not active or get_tree().paused:
		return

	position.y   += fall_speed * delta
	rotation     += rotation_speed * delta   # spin effect

	if position.y > screen_height + 60.0:
		queue_free()   # missed bomb – no penalty, just clean up

# ─── Collision ────────────────────────────────────────────────────────────────
func _on_body_entered(body: Node) -> void:
	if not active:
		return
	if body.is_in_group("basket_kirby"):
		_on_hit()

func _on_hit() -> void:
	active = false
	if game_ref:
		game_ref.bomb_hit()
	queue_free()

# ─── Stop (called on game over) ───────────────────────────────────────────────
func stop_falling() -> void:
	active = false
