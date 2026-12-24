extends Control

const FONT_BODY = "res://SpecialElite-Regular.ttf"
const FONT_HEAD = "res://CourierPrime-BoldItalic.ttf"

func _ready() -> void:
	var t:= Theme.new()
	t.default_font = load(FONT_BODY)
	t.default_font_size = 16
	theme = t
	$Title.add_theme_font_override("font", load(FONT_HEAD))
	$Title.add_theme_font_size_override("font_size", 72)
	$MenuBox/CaseOne.pressed.connect(_on_case.bind("res://cases/case_01.json"))
	$MenuBox/CaseTwo.pressed.connect(_on_case.bind("res://cases/case_02.json"))
	$MenuBox/QuitButton.pressed.connect(_on_quit)

func _on_case(path: String) -> void:
	Global.case_file = path
	get_tree().change_scene_to_file("res://main.tscn")

func _on_quit() -> void:
	get_tree().quit()
