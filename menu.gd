extends Control

const FONT_BODY = "res://SpecialElite-Regular.ttf"
const FONT_HEAD = "res://CourierPrime-BoldItalic.ttf"

func _ready() -> void:
	var t:= Theme.new()
	t.default_font = load(FONT_BODY)
	t.default_font_size = 16
	theme = t
	for old in [$MenuBox/CaseOne, $MenuBox/CaseTwo, $MenuBox/CaseThree]:
		old.queue_free()
	for i in Global.case_list.size():
		var path: String = Global.case_list[i]
		var b:= Button.new()
		b.text = _case_label(path)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(_on_case.bind(path))
		$MenuBox.add_child(b)
		$MenuBox.move_child(b, i)
	for n in [$MenuBox/QuitButton, $MenuBox/HelpButton]:
		n.add_theme_font_size_override("font_size", 22)
	$Title.add_theme_font_override("font", load(FONT_HEAD))
	$Title.add_theme_font_size_override("font_size", 72)
	$MenuBox/QuitButton.pressed.connect(_on_quit)
	$MenuBox/HelpButton.pressed.connect(toggle_help)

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
		label += " [Solved]"
	return label

func toggle_help() -> void:
	Global.click()
	var old := find_child("HelpPanel", true, false)
	if old != null:
		old.queue_free()
		return
	var panel:= Control.new()
	panel.name = "HelpPanel"
	add_child(panel)
	_rect(panel,0,0,1,1,0,0,0,0)
	var bg:= ColorRect.new()
	bg.color = Color("#e8e0ce")
	panel.add_child(bg)
	_rect(bg,0,0,1,1,0,0,0,0)
	var t:= Label.new()
	t.text =  "HOW TO PLAY\n\nPick a case.\n\nClick a suspect on the left to pick them up. Talk hears their story, Ask about gets what they know, Present item shows them a clue and they react.\n\nThe pale patches on the walls and floor are things you can search. Click them.\n\nPress B for the evidence board. Everything you have found lives there.\n\nWhen you know who did it, tick the clues that prove it and hit Accuse."
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_theme_font_override("font", load(FONT_BODY))
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", Color("1c1a17"))
	panel.add_child(t)
	_rect(t,0,0,1,1,60,50,-60,-110)
	var c:= Button.new()
	c.text = "Back"
	c.pressed.connect(toggle_help)
	panel.add_child(c)
	_rect(c,0,1,0,1,60,-90,220,-40)

func _rect(c: Control, al: float,at: float, ar: float, ab: float, l: float,t: float, r: float, b: float) -> void:
	c.anchor_left = al
	c.anchor_right = ar
	c.anchor_bottom = ab
	c.anchor_top = at
	c.offset_left = l
	c.offset_bottom = b
	c.offset_right = r
	c.offset_top = t
