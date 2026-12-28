extends Control

var case_data := {}
var picked_suspect := ""
var picked_name := ""
var picked_line = ""
const INK := Color("#1C1A17")
const RED := Color("ff2519ff")
var reactions := {}
var picked_sprite := ""
var faces := {}
var gives = []
var contradiction_clues: Dictionary = {}
const FONT_BODY = "res://SpecialElite-Regular.ttf"
const FONT_HEAD = "res://CourierPrime-BoldItalic.ttf"
var started_at := 0
var board: Control
var spot_layer: Control
const SPOT_FAINT = 0.22
const SPOT_HOVER = 0.22
const MAX_GUESSES := 3
var wrong_guesses := 0
var score:= 100
var spots:= [
	{"name": "the wall portraits", "rect": Rect2(0.14,0.24,0.13,0.16)},
	{"name": "the door", "rect": Rect2(0.51,0.51,0.10,0.20)},
	{"name": "the sideboard", "rect": Rect2(0.71,0.44,0.12,0.12)},
	{"name": "the floorboards", "rect": Rect2(0.14,0.73,0.18,0.12)},
	{"name": "the far corner", "rect": Rect2(0.92,0.67,0.08,0.16)}
]

func _ready() -> void:
	started_at = Time.get_ticks_msec()
	var file := FileAccess.open(Global.case_file, FileAccess.READ)
	if file == null:
		$SidePanel/PanelScroll/VBox/Result.text = "Could not open the case file."
		return
	case_data = JSON.parse_string(file.get_as_text())
	$SidePanel/PanelScroll/VBox/Title.text = case_data["title"]
	$SidePanel/PanelScroll/VBox/Brief.text = case_data["brief"]
	if case_data.has("timeline"):
		var tl := ""
		for e in case_data["timeline"]:
			tl += e["time"] + " " + e["event"] + "\n"
		$SidePanel/PanelScroll/VBox/Brief.text = case_data["brief"] + "\n\nTIMELINE\n" + tl
	var t := Theme.new()
	t.default_font = load(FONT_BODY)
	t.default_font_size = 15
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(state, "Label", INK)
		t.set_color(state, "Button", INK)
		t.set_color(state, "CheckBox", INK)
		t.set_color("font_hover_color", "Button", RED)
		t.set_color("font_pressed_color", "Button", RED)
		t.set_color("font_hover_color", "CheckBox", RED)
		t.set_color("font_pressed_color", "CheckBox", RED)
	theme = t
	$SidePanel/PanelScroll/VBox/Title.add_theme_color_override("font_color", INK)
	$SidePanel/PanelScroll/VBox/Brief.add_theme_color_override("font_color", INK)
	$SidePanel/PanelScroll/VBox/Result.add_theme_color_override("font_color", INK)
	build_suspects()
	$SidePanel/PanelScroll/VBox/AccuseButton.pressed.connect(_on_accuse_button_pressed)
	$Dialogue/PanelContainer/VBoxContainer/HBoxContainer/ChallengeButton.pressed.connect(_on_challenge)
	$Dialogue/PanelContainer/VBoxContainer/HBoxContainer/TalkButton.pressed.connect(_on_talk)
	$Dialogue/PanelContainer/VBoxContainer/HBoxContainer/AskButton.pressed.connect(_on_ask)
	$Dialogue/PanelContainer/VBoxContainer/HBoxContainer/PresentButton.pressed.connect(_on_present)
	$CaseFileButton.pressed.connect(_on_case_file)
	$SidePanel/PanelScroll/VBox/Title.add_theme_font_override("font", load(FONT_HEAD))
	$SidePanel/PanelScroll/VBox/Title.add_theme_font_size_override("font_size", 34)
	$Dialogue/PanelContainer/VBoxContainer/NamePlate.add_theme_font_override("font", load(FONT_HEAD))
	$EndScreen/EndLabel.add_theme_font_override("font", load(FONT_HEAD))
	_layout.call_deferred()
	build_spots.call_deferred()

func has_clue(clue_id: String) -> bool:
	for cb in $SidePanel/PanelScroll/VBox/Cluelist .get_children():
		if cb.get_meta("clue_id", "") == clue_id:
			return true
	return false

func add_clue(clue_id: String) -> void:
	if has_clue(clue_id):
		return
	for c in case_data["clues"]:
		if c["id"] == clue_id:
			var box:=CheckBox.new()
			box.text = c["name"] + ": " + c["detail"]
			box.autowrap_mode= TextServer.AUTOWRAP_WORD_SMART
			box.set_meta("clue_id", clue_id)
			box.custom_minimum_size = Vector2(360,0)
			box.toggled.connect(show_reaction.bind(clue_id))
			$SidePanel/PanelScroll/VBox/Cluelist .add_child(box)

func build_suspects() -> void:
	var group:= ButtonGroup.new()
	for s in case_data["suspects"]:
		var b := Button.new()
		b.text = s["name"] + " - " + s["role"]
		b.toggle_mode = true
		b.button_group = group
		b.tooltip_text = s["statement"]
		b.pressed.connect(pick_suspect.bind(s["id"], s["statement"], s["name"]))
		$SidePanel/PanelScroll/VBox/SuspectList.add_child(b)

func pick_suspect(id:String, line:String, who: String) -> void:
	picked_suspect = id
	picked_name = who
	picked_line = line
	$SidePanel/PanelScroll/VBox/Result.text = ""
	reactions = {}
	for s in case_data["suspects"]:
		if s["id"] == id:
			reactions = s.get("reactions", {})
			faces = s.get("faces", {})
			picked_sprite = s.get("sprite", "")
			gives = s.get("gives", [])
			contradiction_clues = s.get("contradiction_clues", {})
	for c in $Cast.get_children():
		var tag:= c.get_node_or_null("Mood") as Label
		if tag != null:
			tag.text = ""
	$Dialogue.say(who, line)
	for c in $Cast.get_children():
		var on:= str(c.name) == "Char" + picked_sprite
		c.modulate.a = 1.0 if on else 0.45

func _on_accuse_button_pressed() -> void:
	Global.click() 
	var result: Label = $SidePanel/PanelScroll/VBox/Result
	if picked_suspect == "":
		result.text = "Pick a suspect first."
		return
	var solution: Dictionary = case_data["solution"]
	var presented := []
	for cb in $SidePanel/PanelScroll/VBox/Cluelist .get_children():
		if cb.button_pressed:
			presented.append(cb.get_meta("clue_id"))
	if picked_suspect != solution["culprit"]:
		wrong_guesses += 1
		if wrong_guesses >= MAX_GUESSES:
			result.text = "Three wrong accusations. You're off the case. Restarting..."
			$SidePanel/PanelScroll/VBox/AccuseButton.disabled = true
			await get_tree().create_timer(3.0).timeout
			get_tree().reload_current_scene()
		else:
			result.text = "Wrong person. Accusations left: " + str(MAX_GUESSES - wrong_guesses)
		return
	for need in solution["required_clues"]:
		if not presented.has(need):
			result.text = "Right person, but you can't prove it yet. Something is missing( find something from which you can prove it.)"
			return
	var extra: int = presented.size() - solution["required_clues"].size()
	score = max(0,100 - wrong_guesses*25 - extra*10)
	end_game()

func show_reaction(on: bool, clue_id: String) -> void:
	if not on:
		set_face(picked_sprite, "")
		return
	$Dialogue.say(picked_name, reactions.get(clue_id, "They have nothing to say about that"))
	set_face(picked_sprite, faces.get(clue_id, "unhappy"))

func _on_talk() -> void:
	Global.click() 
	if picked_name == "":
		return
	$Dialogue.say(picked_name, picked_line)

func _on_ask() -> void:
	Global.click() 
	if picked_name == "":
		return
	for cid in gives:
		if not has_clue(cid):
			add_clue(cid)
			$Dialogue.say(picked_name, "Fine. " + clue_detail(cid))
			return
	$Dialogue.say(picked_name, "Ask me what you like. I already told you everything that I know.")

func _on_present() -> void:
	Global.click() 
	if picked_name == "":
		return
	var shown := ""
	for cb in $SidePanel/PanelScroll/VBox/Cluelist.get_children():
		if cb.button_pressed:
			shown = cb.get_meta("clue_id")
	if shown == "":
		$Dialogue.say(picked_name, "You are not holding anything.")
		return
	$Dialogue.say(picked_name, reactions.get(shown, "They have nothing to say about that."))
	set_face(picked_sprite, faces.get(shown, "unhappy"))

func _on_challenge() -> void:
	Global.click()
	if picked_name == "":
		return
	var shown:= ""
	for cb in $SidePanel/PanelScroll/VBox/Cluelist.get_children():
		if cb.button_pressed:
			shown = cb.get_meta("clue_id")
	if shown == "":
		$Dialogue.say("You", "Select a clue from the case file before challenging a statement. ")
		return
	var contradiction: String = str(contradiction_clues.get(shown, ""))
	if contradiction == "":
		$Dialogue.say("You", " Your statement was: \"" + picked_line + "\"\n\nBut" + clue_name(shown) + " shows: " + contradiction)
		set_face(picked_sprite, faces.get(shown, "nervous"))

func set_face(who: String, mood: String) -> void:
	var rect := $Cast.get_node_or_null("Char" + who)
	if rect == null:
		return
	var tag:= rect.get_node_or_null("Mood") as Label
	if tag == null:
		return
	if mood == "" or mood == "dutysmile" or mood == "broadsmile":
		tag.text = ""
	else:
		tag.text = mood.to_upper()

func _on_case_file() -> void:
	$SidePanel.visible = not $SidePanel.visible

func end_game() -> void:
	Global.mark_solved(case_data["id"])
	build_verdict()

func build_verdict() -> void:
	var panel:= Control.new()
	panel.name = "Verdict"
	add_child(panel)
	_rect(panel,0,0,1,1,0,0,0,0)
	var bg:= ColorRect.new()
	bg.color = Color("#e8e0ce")
	panel.add_child(bg)
	_rect(bg,0,0,1,1,0,0,0,0)
	var head := Label.new()
	head.text = "CASE CLOSED"
	head.add_theme_font_override("font", load(FONT_HEAD))
	head.add_theme_font_size_override("font_size", 52)
	head.add_theme_color_override("font_color", Color("#1c1a17"))
	panel.add_child(head)
	_rect(head,0,0,1,0,60,40,-60,110)
	var body:= Label.new()
	body.text = verdict_text()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", load(FONT_BODY))
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", Color("#1c1a17"))
	panel.add_child(body)
	_rect(body,0,0,1,1,60,120,-60,-110)
	var next:= Button.new()
	next.text = "Next case"
	next.pressed.connect(go_next)
	panel.add_child(next)
	_rect(next,0,1,0,1,60,-90,260,-40)
	var back := Button.new()
	back.text = "Back to Menu"
	back.pressed.connect(go_menu)
	panel.add_child(back)
	_rect(back, 0,1,0,1,280,-90,480,-40)

func go_menu() -> void:
	Global.click()
	get_tree().change_scene_to_file("res://menu.tscn")

func go_next() -> void:
	Global.click()
	if Global.next_case():
		get_tree().change_scene_to_file("res://main.tscn")
	else:
		get_tree().change_scene_to_file("res://menu.tscn")

func verdict_text() -> String:
	var solution: Dictionary = case_data["solution"]
	var who:= ""
	var role:= ""
	for s in case_data["suspects"]:
		if s["id"] == solution["culprit"]:
			who = s["name"]
			role = s["role"]
	var out:= who + ", " + role + ", did it.\n\nWHAT PROVES IT"
	for need in solution["required_clues"]:
		out += "\n\n" + clue_name(need) + ": " + clue_detail(need)
	if solution.has("explanation"):
		out += "\n\n" + solution["explanation"]
	var mins:= int((Time.get_ticks_msec() - started_at)/60000.0) 
	out += "\n\nSolved in " + str(mins) + " min. \nDetective score: " + str(score) + "/100"
	return out

func clue_detail(clue_id: String) -> String:
	for c in case_data["clues"]:
		if c["id"] == clue_id:
			return c["detail"]
	return ""

func _layout() -> void:
	var side:= find_child("SidePanel", true, false) as Control
	var cast:= find_child("Cast", true, false) as Control
	var dlg:= find_child("Dialogue", true, false) as Control
	if side:
		_rect(side, 0,0,0,1,0,0,420,0)
	if cast:
		_rect(cast, 0, 0, 1, 1, 420, 0, 0, -240)
		for c in cast.get_children():
			var t:= c as TextureRect
			if t:
				t.custom_minimum_size = Vector2(0,340)
				t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				t.size_flags_vertical = Control.SIZE_SHRINK_END
	if dlg:
		_rect(dlg, 0,1,1,1,420,-180,0,0)
	if side:
		var sc:= side.find_child("ScrollContainer", true, false) as ScrollContainer
		if sc:
			sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sc.size_flags_vertical = Control.SIZE_EXPAND_FILL

func _rect(c: Control, al: float, at: float, ar: float, ab: float, l: float, t: float, r: float, b: float) -> void:
	c.anchor_left = al
	c.anchor_top = at
	c.anchor_right = ar
	c.anchor_bottom = ab
	c.offset_left = l
	c.offset_top = t
	c.offset_right = r
	c.offset_bottom = b

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_B:
		toggle_board()

func toggle_board() -> void:
	if board == null:
		build_board()
	board.visible = not board.visible
	if board.visible:
		fill_board()

func build_board() -> void:
	board = Control.new()
	board.name = "EvidenceBoard"
	add_child(board)
	_rect(board, 0,0,1,1,0,0,0,0)
	var dim := ColorRect.new()
	dim.color = Color(0,0,0,0.85)
	board.add_child(dim)
	_rect(dim, 0,0,1,1,0,0,0,0)
	var head:= Label.new()
	head.text = "EVIDENCE BOARD"
	head.add_theme_font_override("font", load(FONT_HEAD))
	head.add_theme_font_size_override("font_size", 40)
	head.add_theme_color_override("font_color", Color("#E8E0CE"))
	board.add_child(head)
	_rect(head, 0,0,1,0,40,24,-40,90)
	var grid:= GridContainer.new()
	grid.name = "Grid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	board.add_child(grid)
	_rect(grid,0,0,1,1,40,100,-40,-140)
	var detail:= Label.new()
	detail.name = "Detail"
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_override("font", load(FONT_BODY))
	detail.add_theme_color_override("font_color", Color("#E8E0CE"))
	board.add_child(detail)
	_rect(detail, 0,1,1,1,40,-130,-40,-40)
	var close:= Button.new()
	close.text = "Close"
	close.pressed.connect(toggle_board)
	board.add_child(close)
	_rect(close,1,0,1,0,-140, 24, -40, 76)

func fill_board() -> void:
	var grid := board.get_node("Grid") as GridContainer
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	(board.get_node("Detail") as Label).text = ""
	var list := find_child("Cluelist", true, false)
	if list == null:
		list = find_child("Cluelist ", true, false)
	if list == null:
		return
	for cb in list.get_children():
		var id: String = cb.get_meta("clue_id", "")
		var b := Button.new()
		b.text = clue_name(id)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(280, 90)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#E8E0CE")
		sb.border_color = Color("#1C1A17")
		sb.set_border_width_all(2)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("pressed", sb)
		b.add_theme_color_override("font_color", Color("#1C1A17"))
		b.add_theme_color_override("font_hover_color", Color("ff2519ff"))
		b.pressed.connect(_show_clue.bind(id))
		grid.add_child(b)
	if grid.get_child_count() == 0:
		(board.get_node("Detail") as Label).text = "Nothing pinned up yet. Talk to the suspects and find something to pin."


func _show_clue(id: String) -> void:
	Global.click()
	(board.get_node("Detail") as Label).text = clue_name(id) + "\n\n" + clue_detail(id)

func clue_name(id: String) -> String:
	for c in case_data["clues"]:
		if c["id"] == id:
			return c["name"]
	return id

func build_spots() -> void:
	spot_layer = Control.new()
	spot_layer.name = "SpotLayer"
	add_child(spot_layer)
	_rect(spot_layer, 0, 0, 1, 1, 420, 0, 0, -240)
	for i in spots.size():
		var r: Rect2 = spots[i]["rect"]
		var cr:= ColorRect.new()
		cr.color = Color(1,1,1, SPOT_FAINT)
		cr.mouse_filter = cr.MOUSE_FILTER_IGNORE
		spot_layer.add_child(cr)
		_rect(cr, r.position.x, r.position.y, r.position.x + r.size.x, r.position.y + r.size.y, 0,0,0,0)
		var b:= Button.new()
		b.name = "Spot" + str(i)
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(search_spot.bind(i))
		b.mouse_entered.connect(_spot_hover.bind(cr,true))
		b.mouse_exited.connect(_spot_hover.bind(cr,false))
		spot_layer.add_child(b)
		_rect(b, r.position.x, r.position.y, r.position.x + r.size.x, r.position.y + r.size.y, 0, 0, 0, 0)

func _spot_hover(cr: ColorRect, on: bool) -> void:
	cr.color.a = SPOT_HOVER if on else SPOT_FAINT

func search_spot(i: int) -> void:
	Global.click()
	var room: Array = case_data.get("room_clues", [])
	var cid: String = room[i] if i < room.size() else""
	if cid == "":
		$Dialogue.say("You", "Nothing useful about " + spots[i]["name"] + ".")
		return
	if has_clue(cid):
		$Dialogue.say("You", "You already went through " + spots[i]["name"] + ".")
		return
	add_clue(cid)
	$Dialogue.say("You", "You check " + spots[i]["name"] + " and find : " + clue_detail(cid))
