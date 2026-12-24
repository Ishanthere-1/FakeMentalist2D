extends Node

var case_file := "res://cases/case_02.json"
var solved = []
 
func _ready() -> void:
	load_save()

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
