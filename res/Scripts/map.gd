extends Control


signal heist_plan_updated(texture: ImageTexture)

@onready var canvas_layer = $CanvasLayer
@onready var draw_canvas = $CanvasLayer/PlayerDrawn

#@export var backgroudMap: Texture2D
#@onready var background = $CanvasLayer/Background

var image: Image
var image_texture: ImageTexture
var is_drawing = false
var brush_color = Color.SKY_BLUE
var brush_size = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	canvas_layer.hide()
	
	var canvas_size = draw_canvas.size
	image = Image.create(canvas_size.x, canvas_size.y, false, Image.FORMAT_RGBA8)
	image_texture = ImageTexture.create_from_image(image)
	
	draw_canvas.texture = image_texture


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("Toggle Map"):
		toggle_map()
		get_viewport().set_input_as_handled()

func _on_player_drawn_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		is_drawing = event.pressed

	if event is InputEventMouseMotion and is_drawing:
		draw_at_position(event.position)


func toggle_map():
	canvas_layer.visible = not canvas_layer.visible

func draw_at_position(position: Vector2):
	var draw_start_pos = position - Vector2(brush_size / 2, brush_size / 2)
	var brush_rect = Rect2(draw_start_pos, Vector2(brush_size, brush_size))

	image.fill_rect(brush_rect, brush_color)

	image_texture.update(image)
	
	emit_signal("heist_plan_updated", image_texture)


func disable_map_input():
	canvas_layer.visible = false
	set_process_unhandled_input(false)

func enable_map_input():
	set_process_unhandled_input(true)
