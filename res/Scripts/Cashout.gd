extends Interactable

class_name Cashout

var main

# Called when the node enters the scene tree for the first time.
func _ready():
	var parent = get_parent()
	while(!parent is Main):
		parent = parent.get_parent()
	main = parent
	
	displaying = false;
	inThiefRange = false;
	interactionTime = 0;
	
	$Cashout.visible = false
	
	$CashoutBar.max_value = maxInteractionTime
	$CashoutBar.visible = false
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	#Update progress bar based on interaction time
	$CashoutBar.value = interactionTime

func update():
	#Update status based on relation to thief (out of range, in range, or stolen)
	if(inThiefRange && !displaying):
		displaying = true
	elif(!inThiefRange && displaying):
		displaying = false
		
	$Cashout.visible = displaying
	$CashoutBar.visible = displaying
