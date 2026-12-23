extends Control


func _ready() -> void:
	$MenuBox/StartButton.pressed.connect(_on_start)
	$MenuBox/QuitButton.pressed.connect(_on_quit)

func _on_start() -> void:
	get_tree().change_scene_to_file("res://main.tscn")

func _on_quit() -> void:
	get_tree().quit()
