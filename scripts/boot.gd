extends Control

func _ready() -> void:
	call_deferred("_enter_game")

func _enter_game() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/main.tscn")
