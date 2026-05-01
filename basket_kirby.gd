extends CharacterBody2D

# ─── Exports ──────────────────────────────────────────────────────────────────
@export var move_speed  : float = 420.0
@export var basket_half_width : float = 52.0   # half the visual width for clamping

# ─── State ────────────────────────────────────────────────────────────────────
var screen_width  : float = 0.0
var screen_height : float = 0.0

# ─── Ready ────────────────────────────────────────────────────────────────────
func _ready() -> void:
	var vp_size   = get_viewport_rect().size
	screen_width  = vp_size.x
	screen_height = vp_size.y
	reset_position()

# ─── Physics Process ──────────────────────────────────────────────────────────
func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return

	var direction : float = 0.0

	if Input.is_action_pressed("ui_left")  or Input.is_action_pressed("move_left"):
		direction -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_action_pressed("move_right"):
		direction += 1.0

	velocity = Vector2(direction * move_speed, 0.0)
	move_and_slide()

	# Clamp to screen edges
	position.x = clampf(position.x, basket_half_width, screen_width - basket_half_width)

# ─── Public API ───────────────────────────────────────────────────────────────
func reset_position() -> void:
	position = Vector2(screen_width * 0.5, screen_height - 60.0)
