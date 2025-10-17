extends Interactable

class_name Exhibit

var main
var guardManager

@export var displayName: String
@export var sprite: Texture
@export var price: int
@export var size: int
@export var awarenessWhenStolen: int

var Poop: CompressedTexture2D = preload("res://Sprites/Legacy/Poop.png")

var stolen: bool = false
var stolenTonight: bool = false
var priceRevealed = false
var localIsDay

# Called when the node enters the scene tree for the first time.
func _ready():
	var parent = get_parent()
	while(!parent is Main):
		if(parent is GuardManager):
			guardManager = parent
		parent = parent.get_parent()
	main = parent
	
	displaying = false;
	inThiefRange = false;
	interactionTime = 0;
	localIsDay = main.isDay
	
	#Initialize UI elements from export values
	$Sprite2D.texture = sprite

	$Price.text = "[center]" + "$" + str(price) + "[/center]"
	$Price.visible = false

	$Name.text = "[center]" + str(displayName) + " (" + str(size) + ")" + "[/center]"
	$Name.visible = false
	
	$SizeReminder.text = "[center]" + "Too big!" + "[/center]"
	$SizeReminder.visible = false
	
	$ProgressBar.max_value = maxInteractionTime
	$ProgressBar.visible = false
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if(localIsDay != main.isDay):
		if(main.isDay && stolen):
			stolenTonight = false
		localIsDay = main.isDay
	
	#Update steal bar and size reminder based on steal time
	if(main.isDay):
		$ProgressBar.value = interactionTime * 2
	else:
		$ProgressBar.value = interactionTime
	if(interactionTime > maxInteractionTime):
		$SizeReminder.visible = true
	else:
		$SizeReminder.visible = false

func update():
	#Update status based on relation to thief (out of range, in range, or stolen)
	if (stolen):
		interactionTime = 0
		displaying = false
		$Sprite2D.texture = Poop
	elif(inThiefRange && !displaying):
		displaying = true
	elif(!inThiefRange && displaying):
		displaying = false
		
	$Price.visible = displaying
	$Name.visible = displaying
	$ProgressBar.visible = displaying
	
	#Update information displayed
	if(priceRevealed):
		$Price.text = "[center]" + "$" + str(price) + "[/center]"
	else:
		$Price.text = "[center]" + "$????" + "[/center]"
