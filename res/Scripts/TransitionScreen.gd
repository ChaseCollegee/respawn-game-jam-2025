extends TextureRect

var main
var player

var velocity = 0
var acceleration = 0
var dropping: bool = false
var raising: bool = false

var buttonTime = 2
var isPressable = true

# Called when the node enters the scene tree for the first time.
func _ready():
	var parent = get_parent()
	while(!parent is Main):
		if(parent is Player):
			player = parent
		parent = parent.get_parent()
	main = parent
	visible = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	buttonTime += delta
	if(dropping && position.y >= -316):
		position.y = -316
		velocity = 0
		acceleration = 0
		dropping = false
	if(raising && position.y <= -888):
		position.y = -888
		velocity = 0
		acceleration = 0
		raising = false
	velocity += acceleration * delta
	position.y += velocity * delta

func updateText():
	$MoneyCounter.text = "[center]" + "Money Earned: $" + str(player.moneyEarned) + "[/center]"
	if(main.isDay):
		$DayCounter.text = "[center]" + "Day " + str(main.dayNumber) + "[/center]"
	else:
		$DayCounter.text = "[center]" + "Night " + str(main.dayNumber) + "[/center]"

func dropScreen():
	dropping = true
	velocity = -10
	acceleration = 400
	updateText()
	
	buttonTime = 0
	isPressable = true

func raiseScreen():
	raising = true
	velocity = 10
	acceleration = -400

	isPressable = false

func _on_button_button_up():
	if(buttonTime > 2 && isPressable):
		raiseScreen()
		if(main.isDay):
			main.startDay()
		else:
			main.startNight()
