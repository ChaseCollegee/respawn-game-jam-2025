extends Control

func _on_level_1_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/levels/LevelTutorial.tscn")


func _on_level_2_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/levels/LevelA.tscn")
