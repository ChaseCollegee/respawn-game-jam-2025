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
var sweepScale: float = 1
var rotationSpeed = 3

var player: Player = null
var thiefInView: bool = false
var detectionTime: float = 0
var maxDetectionTime: float = 1
var lockdownDetectionTime: float = 0.5
var inPursuit: bool = false
var pursuitTime: float = 1.0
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
	player = main.player
	$DetectionBar.value = detectionTime
	$ArrestBar.value = arrestTime
	match state:
		0:
			pass
		1:
			$VisionCone/CollisionPolygon2D2.color = Color(0, 150, 0)
		2:
			$VisionCone/CollisionPolygon2D2.color = Color(0, 150, 0)
		3:
			$VisionCone/CollisionPolygon2D2.color = Color(0, 150, 0)
		4:
			$VisionCone/CollisionPolygon2D2.color = Color(120, 120, 0)
		5:
			$VisionCone/CollisionPolygon2D2.color = Color(150, 0, 0)
	if(detectionTime > 0 && state != 5):
		if(guardManager.lockdown):
			$DetectionBar.max_value = lockdownDetectionTime
		else:
			$DetectionBar.max_value = maxDetectionTime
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
		maxDetectionTime = 1
		if(guardManager.lockdown):
			maxDetectionTime = lockdownDetectionTime
		$VisionCone.visible = true
		currentPosition = global_position
		if target != null:
			navigationAgent2D.target_position = target.global_position
		if navigationAgent2D.is_navigation_finished():
			pathCompleted = true
		else:
			var nextPathPosition = navigationAgent2D.get_next_path_position()
			velocity = currentPosition.direction_to(nextPathPosition) * speed
		match state:
			0:
				$VisionCone.visible = false
			1:
				if(guardManager.lockdown):
					velocity *= guardManager.runningScale
				move_and_slide()
				$VisionCone.rotation = velocity.angle() + PI/2
			2:
				move_and_slide()
				$VisionCone.rotation = velocity.angle() + PI/2 + (PI/4) * sin(main.timePassed * sweepScale)
			3:
				velocity *= guardManager.runningScale
				move_and_slide()
				$VisionCone.rotation = velocity.angle() + PI/2
			4:
				var direction = (player.position - global_position).normalized()
				var target_angle = direction.angle()
				$VisionCone.rotation = lerp_angle($VisionCone.rotation, target_angle + deg_to_rad(90), delta * rotationSpeed)
			5:
				var direction = (guardManager.pursuitPoint.position - global_position).normalized()
				var target_angle = direction.angle()
				$VisionCone.rotation = target_angle + deg_to_rad(90)
				if(thiefInView):
					inPursuit = true
					guardManager.lastKnownThiefPosition = player.position
				if(position.distance_to(player.position) < 60):
					arrestTime += delta
					if (arrestTime >= maxArrestTime):
						main.gameOver = true
						main.timePassing = false
				else:
					arrestTime = 0
				if(position.distance_to(player.position) > 48):
					velocity *= guardManager.runningScale
					move_and_slide()
		if(velocity.x > 0 && abs(velocity.x) > abs(velocity.y) / 2):
			$Sprite2D.play("Right")
		elif(velocity.x < 0 && abs(velocity.x) > abs(velocity.y) / 2):
			$Sprite2D.play("Left")
		elif(velocity.y < 0):
			$Sprite2D.play("Up")
		elif(velocity.y > 0):
			$Sprite2D.play("Down")
		else:
			$Sprite2D.play("Idle")

func _on_vision_cone_area_area_entered(area):
	#Gets the parent node of the area that was hit (parent is what actually matters)
	var targetNode = area.get_parent()
	if(targetNode is Player && area.get_meta("isHitbox") && !main.isDay):
		thiefInView = true

func _on_vision_cone_area_area_exited(area):
	#Gets the parent node of the area that was hit (parent is what actually matters)
	var targetNode = area.get_parent()
	if(targetNode is Player && area.get_meta("isHitbox")):
		thiefInView = false
