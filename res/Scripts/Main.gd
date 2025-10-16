extends Node

class_name Main

@export var playerStartPosition: Vector2
@onready var player = $Thief

var dayNumber: int = 0
var isDay: bool = true
var gracePeriod: float
var timePassed: float
var timePassing: bool
@export var dayLength: float = 20
@export var nightLength: float = 20
var globalAwareness: float = 0
var timesNightExtended: int = 0
var gameOver: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	endNight()

func endNight():
	timePassing = false
	
	globalAwareness = 0
	isDay = true
	dayNumber += 1
	$Truck.visible = false
	gracePeriod = 2.5
	timePassed = 0

func startDay():
	timePassing = true
	$Thief.position = playerStartPosition

func endDay():
	timePassing = false
	
	isDay = false
	$Truck.visible = true
	gracePeriod = 2.5
	timePassed = 0

func startNight():
	timePassing = true
	$Thief.position = playerStartPosition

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
		timesNightExtended += 1
		globalAwareness += 20 * timesNightExtended
