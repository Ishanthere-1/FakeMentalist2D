extends Control

func say(speaker: String, line: String) -> void:
	$PanelContainer/VBoxContainer/HBoxContainer.visible = true
	$PanelContainer/VBoxContainer/NamePlate.text = speaker
	var t: RichTextLabel = $PanelContainer/VBoxContainer/DialogueText
	t.text = line 
	t.visible_characters = 0
	for i in line.length():
		t.visible_characters = i + 1 
		if i % 3 == 0 and line[i] != "":
			$TypingSound.play(1.5)
			get_tree().create_timer(2).timeout.connect($TypingSound.stop)
			await get_tree().create_timer(0.1).timeout
