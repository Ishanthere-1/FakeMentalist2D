extends Control


func _ready() -> void:
	$MenuBox/CaseOne.pressed.connect(_on_case.bind("res://cases/case_01.json"))
	$MenuBox/CaseTwo.pressed.connect(_on_case.bind("res://cases/case_02.json"))
	$MenuBox/QuitButton.pressed.connect(_on_quit)

func _on_case(path: String) -> void:
	Global.case_file = path
	get_tree().change_scene_to_file("res://main.tscn")

func _on_quit() -> void:
	get_tree().quit()
