extends Node

var case_file := "res://cases/case_02.json"
var case_list := [
	"res://cases/case_01.json",
	"res://cases/case_02.json",
	"res://cases/case_03.json",
	"res://cases/case_04.json",
	"res://cases/case_05.json",
	"res://cases/case_06.json"
]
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
	var f:= FileAccess.open("user://save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"solved": solved}))

func mark_solved(case_id: String) -> void:
	if not solved.has(case_id):
		solved.append(case_id)
	save_game()

func case_id(path: String) -> String:
	var f:= FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY:
		return ""
	return str(d.get("id",""))

func next_case() -> bool:
	for path in case_list:
		if not solved.has(case_id(path)):
			case_file = path
			return true
	return false
