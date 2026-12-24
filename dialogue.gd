extends Control

var typing := false
var skip := false 
var voice := {"Aaraav": 1.7, "Meera": 1.5, "Inspector Rathore": 1.2}

func say(speaker: String, line: String) -> void:
	$TypingSound.volume_db = -12
	$PanelContainer/VBoxContainer/HBoxContainer.visible = true
	$PanelContainer/VBoxContainer/NamePlate.text = speaker
	var t: RichTextLabel = $PanelContainer/VBoxContainer/DialogueText
	t.text = line 
	t.visible_characters = 0
	var pitch: float = voice.get(speaker, 1.5)
	typing = true
	skip = false
	for i in line.length():
		if skip:
			break
		t.visible_characters = i + 1 
		if i % 3 == 0 and line[i] != "":
			$TypingSound.play(1.5)
			await get_tree().create_timer(0.1).timeout
			t.visible_characters = -1
			$TypingSound.stop()
			typing = false

func _unhandled_input(event: InputEvent) -> void:
	if typing and event is InputEventMouseButton and event.pressed:
		skip = true
