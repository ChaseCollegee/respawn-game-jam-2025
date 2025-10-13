extends Node2D

class_name SecurityCamera

@export var Rotation: int

var main
var guardManager

# Called when the node enters the scene tree for the first time.
func _ready():
	var parent = get_parent()
	while(!parent is Main):
		if(parent is GuardManager):
			guardManager = parent
		parent = parent.get_parent()
	main = parent
	rotation_degrees = Rotation

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
