extends Control

@onready var btn_play  : Button = $VBox/BtnPlay
@onready var btn_quit  : Button = $VBox/BtnQuit

func _ready() -> void:
	btn_play.pressed.connect(_on_play_pressed)
	btn_quit.pressed.connect(_on_quit_pressed)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
