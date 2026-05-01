extends CanvasLayer

@onready var score_label     : Label        = $MarginContainer/ScoreLabel
@onready var lives_container : HBoxContainer = $LivesContainer

@onready var start_overlay   : Control = $StartOverlay
@onready var pause_overlay   : Control = $PauseOverlay
@onready var game_over_panel : Control = $GameOverPanel

@onready var final_score_label : Label = $GameOverPanel/VBoxContainer/FinalScoreLabel

@onready var btn_restart     : Button = $GameOverPanel/VBoxContainer/BtnRestart
@onready var btn_menu_go     : Button = $GameOverPanel/VBoxContainer/BtnMainMenu

@onready var btn_pause       : Button = $HUDButtons/BtnPause
@onready var btn_menu_ingame : Button = $HUDButtons/BtnMainMenu

@onready var btn_resume    : Button = $PauseOverlay/VBoxContainer/BtnResume
@onready var btn_restart_p : Button = $PauseOverlay/VBoxContainer/BtnRestart
@onready var btn_menu_p    : Button = $PauseOverlay/VBoxContainer/BtnMainMenu

@onready var btn_start : Button = $StartOverlay/VBoxContainer/BtnStart

var game : Node = null

func _ready() -> void:
	print("HUD ready called")
	print("btn_start is: ", btn_start)
	print("game parent is: ", get_parent())
	game = get_parent()
	btn_start.pressed.connect(func(): game.start_game())
	btn_pause.pressed.connect(func(): game.pause_game())
	btn_menu_ingame.pressed.connect(func(): game.go_to_main_menu())
	btn_resume.pressed.connect(func(): game.pause_game())
	btn_restart_p.pressed.connect(func(): game.restart_game())
	btn_menu_p.pressed.connect(func(): game.go_to_main_menu())
	btn_restart.pressed.connect(func(): game.restart_game())
	btn_menu_go.pressed.connect(func(): game.go_to_main_menu())
	update_lives(3)
	update_score(0)
	show_start_screen()

func update_score(value: int) -> void:
	score_label.text = "Score: %d" % value

func update_lives(value: int) -> void:
	for c in lives_container.get_children():
		c.queue_free()
	for i in range(3):
		var heart := Label.new()
		heart.text = "♥"
		heart.add_theme_font_size_override("font_size", 28)
		if i < value:
			heart.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
		else:
			heart.add_theme_color_override("font_color", Color(0.35, 0.35, 0.35))
		lives_container.add_child(heart)

func flash_lives() -> void:
	var tween := create_tween()
	tween.tween_property(lives_container, "modulate", Color(1, 0, 0, 1), 0.1)
	tween.tween_property(lives_container, "modulate", Color.WHITE, 0.2)

func show_score_popup(text: String) -> void:
	var popup := Label.new()
	popup.text = text
	popup.add_theme_font_size_override("font_size", 22)
	popup.add_theme_color_override("font_color", Color(0.2, 1.0, 0.3))
	popup.position = score_label.global_position + Vector2(100, 0)
	add_child(popup)
	var tween := create_tween()
	tween.tween_property(popup, "position:y", popup.position.y - 40, 0.7)
	tween.parallel().tween_property(popup, "modulate:a", 0.0, 0.7)
	tween.tween_callback(popup.queue_free)

func show_start_screen() -> void:
	start_overlay.visible   = true
	pause_overlay.visible   = false
	game_over_panel.visible = false

func hide_overlays() -> void:
	start_overlay.visible   = false
	pause_overlay.visible   = false
	game_over_panel.visible = false

func set_paused_ui(paused: bool) -> void:
	pause_overlay.visible = paused
	btn_pause.text = "Resume" if paused else "Pause"

func show_game_over(final_score: int) -> void:
	game_over_panel.visible = true
	pause_overlay.visible   = false
	final_score_label.text  = "Final Score: %d" % final_score


func _on_btn_start_pressed() -> void:
	pass # Replace with function body.	


	game.start_game()
