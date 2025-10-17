extends CharacterBody2D

class_name Player

var main
@export var maxLootListSize: int
@export var visionScale: float

var inputAngle: Vector2
var speed: int = 96
var dashing: bool = false
var dashCooldown: int = 10
var timeSinceDash: float = 5
var dashDuration: float = 0.5
var dashDestination: Vector2

var targetInteractable
var interactableList = []
var lootList: Array[Exhibit] = []
var lootListSize: int

var stashList: Array[Exhibit] = []
var moneyEarned: int = 0

var localIsDay: bool

# Called when the node enters the scene tree for the first time.
func _ready():
	$PointLight2D.texture_scale *= visionScale
	var parent = get_parent()
	while(!parent is Main):
		parent = parent.get_parent()
	main = parent
	
	#Initializing inventory
	lootListSize = 0
	$UI.updateInventory()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	timeSinceDash += delta
	if(main.timePassing):
		#Uses Up/Left/Down/Right from Input Map to find the angle the player is moving, then update velocity and move player
		inputAngle = Input.get_vector("Move Left", "Move Right", "Move Up", "Move Down")
		velocity = inputAngle * speed
		if(Input.is_action_just_pressed("Dash") && timeSinceDash > dashCooldown):
			dashing = true
			timeSinceDash = 0
			dashDestination = get_global_mouse_position()
		if(dashing):
			velocity *= 5
			if(timeSinceDash > dashDuration):
				dashing = false
		if(velocity.x > 0):
			$Sprite2D.play("Right")
		elif(velocity.x < 0):
			$Sprite2D.play("Left")
		elif(velocity.y < 0):
			$Sprite2D.play("Up")
		elif(velocity.y > 0):
			$Sprite2D.play("Down")
		else:
			$Sprite2D.play("Idle")
		move_and_slide()
	
func _process(delta):
	if(main.gameOver):
		main.endNight()
	if(interactableList.size() > 0):
		targetInteractable = interactableList[0]
		if(Input.is_action_pressed("Interact") && targetInteractable != null):
			targetInteractable.interactionTime += delta
			if(targetInteractable is Exhibit):
				#This looks complicated, but this is just checking whether the target exhibit is ready to be appraised/stolen
				if(main.isDay && targetInteractable.interactionTime >= targetInteractable.maxInteractionTime / 2):
					targetInteractable.interactionTime = -2
					targetInteractable.priceRevealed = true
					targetInteractable.update()
				if(!main.isDay && targetInteractable.interactionTime >= targetInteractable.maxInteractionTime &&
				 !targetInteractable.stolen && maxLootListSize >= lootListSize + targetInteractable.size):
					#Mark exhibit as stolen
					targetInteractable.stolen = true
					targetInteractable.stolenTonight = true
					#Erase exhibit from list of targets
					interactableList.erase(targetInteractable)
					#Add exhibit to backpack
					lootListSize += targetInteractable.size
					lootList.append(targetInteractable)
					#Update exhibit and backpack
					targetInteractable.update()
					$UI.updateLoot()
			if(targetInteractable is Cashout):
				if(!main.isDay && targetInteractable.interactionTime >= targetInteractable.maxInteractionTime):
					targetInteractable.interactionTime = -1
					cashout()
			if(targetInteractable is Escape):
				if(!main.isDay && targetInteractable.interactionTime >= targetInteractable.maxInteractionTime):
					targetInteractable.interactionTime = -1
					cashout()
					main.endNight()
					updateMoneyEarned()
		elif targetInteractable != null:
			targetInteractable.interactionTime = 0

func cashout():
	lootListSize = 0
	var itemsLooted: int = lootList.size()
	while(itemsLooted > 0):
		stashList.append(lootList[itemsLooted - 1])
		lootList.erase(lootList[itemsLooted - 1])
		itemsLooted -= 1
	$UI.updateLoot()
	
func updateMoneyEarned():
	moneyEarned = 0
	for loot in stashList:
		moneyEarned += loot.price

func _on_interaction_range_area_entered(area):
	#Gets the parent node of the area that was hit (parent is what actually matters)
	var targetNode = area.get_parent()
	#If the target is a nonstolen exhibit place it in range, update it, add it to the exhibits in range
	if(targetNode is Exhibit && !targetNode.stolen):
		targetNode.inThiefRange = true
		targetNode.update()
		interactableList.append(targetNode)
	if(targetNode is Cashout || targetNode is Escape):
		targetNode.inThiefRange = true
		interactableList.append(targetNode)
		targetNode.update()

func _on_interaction_range_area_exited(area):
	#Gets the parent node of the area that was hit (parent is what actually matters)
	var targetNode = area.get_parent()
	#If the target is a nonstolen exhibit place it out of range, reset its interactionTime, update it, remove it from the exhibits in range
	if(targetNode is Exhibit && !targetNode.stolen):
		targetNode.inThiefRange = false
		targetNode.interactionTime = 0
		targetNode.update()
		interactableList.erase(targetNode)
	if(targetNode is Cashout || targetNode is Escape):
		targetNode.inThiefRange = false
		interactableList.erase(targetNode)
		targetNode.update()
