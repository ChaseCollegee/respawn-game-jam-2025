extends CharacterBody2D

class_name Guard

var main
var guardManager

@onready var navigationAgent2D = $NavigationAgent2D

var state: int = 0
var previousState: int = 0
var currentPosition: Vector2
var target: Node2D = null
var patrolTarget: Node2D = null
var pathDistance: float
var pathCompleted: bool = false
var speed: float = 0
var visionScale: float = 1
var rotationSpeed = 3

var player: Player = null
var thiefInView: bool = false
var detectionTime: float = 0
var maxDetectionTime: float = 1.2
var inPursuit: bool = false
var pursuitTime: float = 5
var thiefInRange: bool = false
var arrestTime: float = 0
var maxArrestTime: float = 5

# Called when the node enters the scene tree for the first time.
func _ready():
	var parent = get_parent()
	while(!parent is Main):
		if(parent is GuardManager):
			guardManager = parent
		parent = parent.get_parent()
	main = parent

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	$DetectionBar.value = detectionTime
	$ArrestBar.value = arrestTime
	if(inPursuit):
		$VisionCone/CollisionPolygon2D2.color = Color(150, 0, 0)
	elif(thiefInView):
		$VisionCone/CollisionPolygon2D2.color = Color(120, 120, 0)
	else:
		$VisionCone/CollisionPolygon2D2.color = Color(0, 150, 0)
	if(detectionTime > 0 && !inPursuit):
		$DetectionBar.visible = true
		$ArrestBar.visible = false
	elif(arrestTime > 0):
		$DetectionBar.visible = false
		$ArrestBar.visible = true
	else:
		$DetectionBar.visible = false
		$ArrestBar.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	if(main.timePassing):
		$VisionCone.visible = true
		currentPosition = global_position
		if target != null:
			navigationAgent2D.target_position = target.global_position
		if navigationAgent2D.is_navigation_finished():
			pathCompleted = true
		else:
			var nextPathPosition = navigationAgent2D.get_next_path_position()
			velocity = currentPosition.direction_to(nextPathPosition) * speed
		if(thiefInView):
			detectionTime += delta
			if(detectionTime >= maxDetectionTime):
				detectionTime = 0
				inPursuit = true
		else:
			detectionTime = max(detectionTime - delta, 0)
		match state:
			0:
				$VisionCone.visible = false
			1:
				move_and_slide()
				$VisionCone.rotation = velocity.angle() + PI/2
			2:
				move_and_slide()
				$VisionCone.rotation = velocity.angle() + PI/2 + (PI/4) * sin(main.timePassed)
			3:
				velocity *= 2
				move_and_slide()
				$VisionCone.rotation = velocity.angle() + PI/2
			4:
				var direction_to_player = (player.position - global_position).normalized()
				var target_angle = direction_to_player.angle()
				$VisionCone.rotation = lerp_angle($VisionCone.rotation, target_angle + deg_to_rad(90), delta * rotationSpeed)
			5:
				target = player
				if(thiefInView):
					var direction_to_player = (player.position - global_position).normalized()
					var target_angle = direction_to_player.angle()
					$VisionCone.rotation = lerp_angle($VisionCone.rotation, target_angle + deg_to_rad(90), delta * rotationSpeed)
					pursuitTime = max(pursuitTime, 3)
				else:
					$VisionCone.rotation = velocity.angle() + PI/2
					pursuitTime -= delta
					if(pursuitTime <= 0):
						inPursuit = false
				velocity *= 2
				move_and_slide()
		

func _on_vision_cone_area_area_entered(area):
	#Gets the parent node of the area that was hit (parent is what actually matters)
	var targetNode = area.get_parent()
	if(targetNode is Player && area.get_meta("isHitbox")):
		thiefInView = true
		player = targetNode

func _on_vision_cone_area_area_exited(area):
	#Gets the parent node of the area that was hit (parent is what actually matters)
	var targetNode = area.get_parent()
	if(targetNode is Player && area.get_meta("isHitbox")):
		thiefInView = false
