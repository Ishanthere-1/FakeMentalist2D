extends Control

var typing := false
var skip := false 
var line_id:= 0
var voice := {"Aarav": 1.7, "Meera": 1.5, "Inspector Rathore": 1.2}


func say(speaker: String, line: String) -> void:
	line_id += 1
	var my_line:= line_id
	$TypingSound.volume_db = -12
	$PanelContainer/VBoxContainer/HBoxContainer.visible = true
	$PanelContainer/VBoxContainer/NamePlate.text = speaker
	var t: RichTextLabel = $PanelContainer/VBoxContainer/DialogueText
	t.text = line 
	t.visible_characters = 0
	$TypingSound.pitch_scale = voice.get(speaker, 1.5)
	typing = true
	skip = false
	for i in line.length():
		if skip:
			break
		t.visible_characters = i + 1 
		if i % 3 == 0 and line[i] != "":
			$TypingSound.play(1.5)
		await get_tree().create_timer(0.03).timeout
		if my_line != line_id:
			return
	t.visible_characters = -1
	$TypingSound.stop()
	typing = false

func stop_typing() -> void:
	line_id += 1
	typing = false
	$PanelContainer/VBoxContainer/DialogueText.visible_characters = -1
	$TypingSound.stop()

func _input(event: InputEvent) -> void:
	if typing and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if $PanelContainer.get_global_rect().has_point(event.position):
			stop_typing()
