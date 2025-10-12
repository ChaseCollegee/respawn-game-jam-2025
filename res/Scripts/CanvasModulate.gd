extends CanvasModulate

var main

# Called when the node enters the scene tree for the first time.
func _ready():
	var parent = get_parent()
	while(!parent is Main):
		parent.get_parent()
	main = parent
	visible = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(main.isDay):
		color = Color(1, 1, 1)
	else:
		color = Color(0, 0, 0)
