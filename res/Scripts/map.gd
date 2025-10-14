extends Control


@onready var canvas_layer = $CanvasLayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	canvas_layer.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("Toggle Map"):
		toggle_map()
		get_viewport().set_input_as_handled()


func toggle_map():
	canvas_layer.visible = not canvas_layer.visible
