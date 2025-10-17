extends Node2D

class_name SecurityCamera

@export var Rotation: int
@export var broken: bool

var main
var guardManager

var thiefInView: bool = false
var alerted: bool = false
var rotatingClockwise: bool = true
var rotationVelocity: float = 12
var rotationDeviation: float = 60
var detectionTime: float = 0
var maxDetectionTime: float = 2
var lockdownDetectionTime: float = 1
var localIsDay: bool = true
var revealedBroken: bool = true

# Called when the node enters the scene tree for the first time.
func _ready():
	var parent = get_parent()
	while(!parent is Main):
		if(parent is GuardManager):
			guardManager = parent
		parent = parent.get_parent()
	main = parent
	$CameraBody.rotation_degrees = Rotation
	if(Rotation == 90):
		$DetectionBar.position += Vector2(-8, -8)
	if(Rotation == 180):
		$DetectionBar.position += Vector2(0, -16)
	if(Rotation == 270):
		$DetectionBar.position += Vector2(8, -8)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(localIsDay != main.isDay):
		localIsDay = main.isDay
		revealedBroken = false
	if(main.timePassing):
		$DetectionBar.visible = false
		if(main.isDay):
			swivel(delta)
			if(broken):
				$CameraBody/VisionCone/CollisionPolygon2D2.color = Color(0, 0, 150)
			else:
				$CameraBody/VisionCone/CollisionPolygon2D2.color = Color(0, 150, 0)
		else:
			if(revealedBroken):
				swivel(delta)
				$CameraBody/VisionCone/CollisionPolygon2D2.color = Color(0, 0, 150)
			elif(!thiefInView):
				if(alerted):
					alerted = false
					detectionTime = 0
				if(detectionTime > 0 && !broken):
					guardManager.localAwareness += 25 * detectionTime
					guardManager.updateAwareness()
					detectionTime = 0
				swivel(delta)
				$CameraBody/VisionCone/CollisionPolygon2D2.color = Color(0, 150, 0)
			elif(!alerted):
				detectionTime += delta
				$DetectionBar.visible = true
				$DetectionBar.value = detectionTime
				$CameraBody/VisionCone/CollisionPolygon2D2.color = Color(120, 120, 0)
				if(guardManager.lockdown):
					maxDetectionTime = lockdownDetectionTime
					$DetectionBar.max_value = lockdownDetectionTime
				else:
					maxDetectionTime = lockdownDetectionTime * 2
					$DetectionBar.max_value = lockdownDetectionTime * 2
				if(detectionTime > maxDetectionTime):
					if(broken):
						revealedBroken = true
					else:
						alerted = true
			else:
				$CameraBody/VisionCone/CollisionPolygon2D2.color = Color(150, 0, 0)
				guardManager.lastKnownThiefPosition = guardManager.player.position

func swivel(delta):
	if(rotatingClockwise):
		$CameraBody/VisionCone.rotation += deg_to_rad(rotationVelocity * delta)
		if($CameraBody/VisionCone.rotation > deg_to_rad(rotationDeviation)):
			rotatingClockwise = false
	else:
		$CameraBody/VisionCone.rotation -= deg_to_rad(rotationVelocity * delta)
		if($CameraBody/VisionCone.rotation < deg_to_rad(-rotationDeviation)):
			rotatingClockwise = true

func _on_vision_cone_area_area_entered(area):
	#Gets the parent node of the area that was hit (parent is what actually matters)
	var targetNode = area.get_parent()
	if(targetNode is Player && area.get_meta("isHitbox")):
		thiefInView = true

func _on_vision_cone_area_area_exited(area):
	#Gets the parent node of the area that was hit (parent is what actually matters)
	var targetNode = area.get_parent()
	if(targetNode is Player && area.get_meta("isHitbox")):
		thiefInView = false
