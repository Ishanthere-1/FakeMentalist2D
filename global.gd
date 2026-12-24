extends Node

var case_file := "res://cases/case_02.json"
var solved = []
var click_player: AudioStreamPlayer2D 
 
func _ready() -> void:
	load_save()
	click_player = AudioStreamPlayer2D.new()
	click_player.stream = load("res://emilianodleon-select-button-ui-395763.mp3")
	click_player.volume_db = -8
	add_child(click_player)

func click() -> void:
	click_player.play()

func load_save() -> void:
	var f:= FileAccess.open("user://save.json", FileAccess.READ)
	if f != null:
		var d = JSON.parse_string(f.get_as_text())
		if d != null and d.has("solved"):
			solved = d["solved"]

func save_game() -> void:
	var f:= FileAccess.open("user://save.jscn", FileAccess.WRITE)
	f.store_string(JSON.stringify({"solved": solved}))

func mark_solved(case_id: String) -> void:
	if not solved.has(case_id):
		solved.append(case_id)
	save_game()
