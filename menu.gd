extends Control

const FONT_BODY = "res://SpecialElite-Regular.ttf"
const FONT_HEAD = "res://CourierPrime-BoldItalic.ttf"

func _ready() -> void:
	var t:= Theme.new()
	t.default_font = load(FONT_BODY)
	t.default_font_size = 16
	theme = t
	$MenuBox/CaseOne.text = _case_label("res://cases/case_01.json")
	$MenuBox/CaseTwo.text = _case_label("res://cases/case_02.json")
	$Title.add_theme_font_override("font", load(FONT_HEAD))
	$Title.add_theme_font_size_override("font_size", 72)
	$MenuBox/CaseOne.pressed.connect(_on_case.bind("res://cases/case_01.json"))
	$MenuBox/CaseTwo.pressed.connect(_on_case.bind("res://cases/case_02.json"))
	$MenuBox/QuitButton.pressed.connect(_on_quit)
	$MenuBox/CaseThree.pressed.connect(_on_case.bind("res://cases/case_03.json"))
	$MenuBox/CaseThree.text = _case_label("res://cases/case_03.json")

func _on_case(path: String) -> void:
	Global.click()
	Global.case_file = path
	get_tree().change_scene_to_file("res://main.tscn")

func _on_quit() -> void:
	Global.click() 
	get_tree().quit()

func _case_label(path: String) -> String:
	var f:= FileAccess.open(path, FileAccess.READ)
	if f == null:
		return""
	var d = JSON.parse_string(f.get_as_text())
	var label: String = d.get("title", "")
	if Global.solved.has(d.get("id","")):
		label += "[Solved]"
	return label
