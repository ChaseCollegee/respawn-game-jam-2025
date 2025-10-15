extends Node

class_name Main

@export var playerStartPosition: Vector2
# Map and Heist Plan
@onready var map = $Map
@onready var heist_plan = $HeistPlan

var dayNumber: int = 0
var isDay: bool = true
var gracePeriod: float
var timePassed: float
var timePassing: bool
var dayLength: float = 30
var nightLength: float = 60

# Called when the node enters the scene tree for the first time.
func _ready():
	endNight()
	
	# Map and Heist Plan
	map.heist_plan_updated.connect(_on_map_texture_updated)
	map.disable_map_input()

func endNight():
	timePassing = false
	
	isDay = true
	dayNumber += 1
	$Truck.position = Vector2(224, 640)
	gracePeriod = 2.5
	timePassed = 0

	heist_plan.hide()

func startDay():
	timePassing = true
	$Thief.position = playerStartPosition
	
	map.enable_map_input()

func endDay():
	timePassing = false
	
	isDay = false
	$Truck.position = Vector2(224, 320)
	gracePeriod = 2.5
	timePassed = 0
	
	map.disable_map_input()

func startNight():
	timePassing = true
	$Thief.position = playerStartPosition

	heist_plan.show()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(timePassing && gracePeriod <= 0):
		timePassed += delta
	elif(timePassing):
		gracePeriod -= delta
	if(isDay && timePassed >= dayLength):
		endDay()
	elif(!isDay && timePassed >= nightLength):
		timePassed = nightLength * 0.75
		#Increase guard hostility/awareness when implemented

# Map and Heist Plan
func _on_map_texture_updated(new_texture: ImageTexture):
	heist_plan.texture = new_texture
