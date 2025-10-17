extends CanvasLayer

var main

#Two arrays that are storing a lot of sprites
var inventoryList
var itemList

var DayClock: CompressedTexture2D = preload("res://Sprites/Legacy/Day Clock.png")
var NightClock: CompressedTexture2D = preload("res://Sprites/Legacy/Night Clock.png")
var AvailableSlot: CompressedTexture2D = preload("res://Sprites/Legacy/Available Slot.png")
var EmptySlot: CompressedTexture2D = preload("res://Sprites/Legacy/Empty Slot.png")

var localIsDay: bool
var alarmThreshold: float
var onDuration = 0.5
var offDuration = 0.5

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = true
	var parent = get_parent()
	while(!parent is Main):
		parent = parent.get_parent()
	main = parent
	alarmThreshold = main.nightLength * 0.875
	localIsDay = main.isDay
	inventoryList = [$Backpack/Slot1, $Backpack/Slot2, $Backpack/Slot3, $Backpack/Slot4, $Backpack/Slot5, $Backpack/Slot6, $Backpack/Slot7, $Backpack/Slot8, $Backpack/Slot9, $Backpack/Slot10, $Backpack/Slot11, $Backpack/Slot12]
	itemList = [$Backpack/Item1, $Backpack/Item2, $Backpack/Item3, $Backpack/Item4, $Backpack/Item5, $Backpack/Item6, $Backpack/Item7, $Backpack/Item8, $Backpack/Item9, $Backpack/Item10, $Backpack/Item11, $Backpack/Item12]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(main.gameOver):
		$GameOverScreen.visible = true
	if(main.timePassed >= alarmThreshold && !main.isDay && fmod(main.timePassed, onDuration + offDuration) >= onDuration):
		$Alarm.visible = true
	else:
		$Alarm.visible = false
	if(localIsDay != main.isDay):
		localIsDay = main.isDay
		updateClock()
		$TransitionScreen.dropScreen()
	if(localIsDay):
		$ClockHand.rotation_degrees = 360 * (main.timePassed / main.dayLength) - 45
	else:
		$ClockHand.rotation_degrees = 360 * (main.timePassed / main.nightLength) - 45
		
func updateClock():
	if(localIsDay):
		$Clock.texture = DayClock
	else:
		$Clock.texture = NightClock

#Updates the texture of each slot (either available or empty), this only needs to be called when the max size of backpack would change
func updateInventory():
	var newMaxSize: int = get_parent().maxLootListSize
	var curSlot = 0
	while curSlot < inventoryList.size():
		if curSlot + 1 <= newMaxSize:
			inventoryList[curSlot].texture = AvailableSlot
		else:
			inventoryList[curSlot].texture = EmptySlot
		curSlot += 1

#Goes through each exhibit in the backpack and updates its slots in the UI
func updateLoot():
	var newLootList: Array [Exhibit] = get_parent().lootList
	var curInventorySize: int = 0
	var lootSize: int
	var firstAddition: bool
	#Reset loot UI
	for item in itemList:
		item.texture = null
	#This happens for each piece of loot
	for loot in newLootList:
		lootSize = loot.size
		firstAddition = true
		#This happens for each unit of size the loot is
		while lootSize > 0:
			itemList[curInventorySize].texture = loot.sprite
			if(firstAddition):
				itemList[curInventorySize].modulate.a = 1
				firstAddition = false
			else:
				itemList[curInventorySize].modulate.a = 0.4
			lootSize -= 1
			curInventorySize += 1

func _on_quit_button_button_up():
	if(main.gameOver):
		get_tree().quit()
