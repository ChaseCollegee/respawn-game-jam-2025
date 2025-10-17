extends Node2D

class_name Door

var doorSprite: int = 0
@export var isMini: bool
@export var isVertical: bool
@export var clearance: int

var doorSprites: Array[Texture] = [preload("res://Sprites/Legacy/Doors/Guard Door H.png"), preload("res://Sprites/Legacy/Doors/Guard Door V.png"), preload("res://Sprites/Legacy/Doors/Mini Guard Door H.png"), preload("res://Sprites/Legacy/Doors/Mini Guard Door V.png"),
preload("res://Sprites/Legacy/Doors/Aqua Door H.png"), preload("res://Sprites/Legacy/Doors/Aqua Door V.png"), preload("res://Sprites/Legacy/Doors/Mini Aqua Door H.png"), preload("res://Sprites/Legacy/Doors/Mini Aqua Door V.png")]

# Called when the node enters the scene tree for the first time.
func _ready():
	doorSprite += clearance * 4
	if(isVertical):
		doorSprite += 1
		if(isMini):
			doorSprite += 2
			$Hitbox.scale.y = 3
			$Collider.scale.y = 3
		else:
			$Hitbox.scale.y = 4
			$Collider.scale.y = 4
	else:
		if(isMini):
			doorSprite += 2
			$Hitbox.scale.x = 3
			$Collider.scale.x = 3
		else:
			$Hitbox.scale.x = 4
			$Collider.scale.x = 4
	$Sprite2D.texture = doorSprites[doorSprite]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
