extends Control

var case_data := {}
var picked_suspect := ""
var picked_name := ""
const INK := Color("#1C1A17")
const RED := Color("ff2519ff")
var reactions := {}

func _ready() -> void:
	var file := FileAccess.open("res://cases/case_02.json", FileAccess.READ)
	if file == null:
		$VBox/Result.text = "Could not open the case file."
		return
	case_data = JSON.parse_string(file.get_as_text())
	$VBox/Title.text = case_data["title"]
	$VBox/Brief.text = case_data["brief"]
	var t := Theme.new()
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(state, "Label", INK)
		t.set_color(state, "Button", INK)
		t.set_color(state, "CheckBox", INK)
		t.set_color("font_hover_color", "Button", RED)
		t.set_color("font_pressed_color", "Button", RED)
		t.set_color("font_hover_color", "CheckBox", RED)
		t.set_color("font_pressed_color", "CheckBox", RED)
	theme = t
	$VBox/Title.add_theme_color_override("font_color", INK)
	$VBox/Brief.add_theme_color_override("font_color", INK)
	$VBox/Result.add_theme_color_override("font_color", INK)
	build_suspects()
	build_clues()
	$VBox/AccuseButton.pressed.connect(_on_accuse_button_pressed)

func build_clues() -> void:
	for c in case_data["clues"]:
		var cb := CheckBox.new()
		cb.text = c["name"] + ":" + c["detail"]
		cb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cb.set_meta("clue_id",c["id"])
		cb.toggled.connect(show_reaction.bind(c["id"]))
		$VBox/Cluelist.add_child(cb)

func build_suspects() -> void:
	var group:= ButtonGroup.new()
	for s in case_data["suspects"]:
		var b := Button.new()
		b.text = s["name"] + "-" + s["role"]
		b.toggle_mode = true
		b.button_group = group
		b.tooltip_text = s["statement"]
		b.pressed.connect(pick_suspect.bind(s["id"], s["statement"], s["name"]))
		$VBox/SuspectList.add_child(b)

func pick_suspect(id:String, line:String, who: String) -> void:
	picked_suspect = id
	picked_name = who
	$VBox/Result.text = ""
	reactions = {}
	for s in case_data["suspects"]:
		if s["id"] == id:
			reactions = s.get("reactions", {})
	$Dialogue.say(who, line)

func _on_accuse_button_pressed() -> void:
	if picked_suspect == "":
		$VBox/Result.text = "Pick a suspect first."
		return
	var solution: Dictionary = case_data["solution"]
	var presented := []
	for cb in $VBox/Cluelist.get_children():
		if cb.button_pressed:
			presented.append(cb.get_meta("clue_id"))
	if picked_suspect != solution["culprit"]:
		$VBox/Result.text = "Wrong person. That's not who did it."
		return
	for need in solution["required_clues"]:
		if not presented.has(need):
			$VBox/Result.text = "Right person, but you can't prove it. Something is missing( find something from which you can prove it.)"
			return
	$VBox/Result.text = "Case closed. You got them, and you proved it."

func show_reaction(on: bool, clue_id: String) -> void:
	if not on:
		return
	$Dialogue.say(picked_name, reactions.get(clue_id, "They have nothing to say about that"))
