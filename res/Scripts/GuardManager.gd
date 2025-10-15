extends Node2D

class_name GuardManager

var main

var guardList: Array[Guard] = []
var patrolPoints: Array[PatrolPoint] = []
var patrolPointDistances: Array[float] = []
var reportPoint: ReportPoint = null
var pursuitPoint: PursuitPoint = null
var securityCameras: Array[SecurityCamera] = []

var deploymentGap: int = 10
var timeSinceDeployment: float = 0
var baseSpeed: int = 30
var baseSweepScale: float = 1.0
var runningScale: float = 2
var currentSpeed: float = 30
var currentSweepScale: float = 1

var localAwareness: float = 0
var storedGlobalAwareness: float = 0
var totalAwareness: float = 0
var maxAwareness: float = 200
var lockdown: bool = false
var thiefPositionKnown: bool = false
var lastKnownThiefPosition: Vector2
var awarenessPercent: float
var awarenessSpeedScale: float = 2
var awarenessSweepScale: float = 3

var localTimesNightExtended

var acceptableDistDeviation: int = 100
var correctingSpeedScale: float = 0.25

# The RID of the navigation map.
var NavigationMap: RID

# Called when the node enters the scene tree for the first time.
func _ready():
	var parent = get_parent()
	while(!parent is Main):
		parent = parent.get_parent()
	main = parent
	
	# Store the default navigation map RID immediately
	NavigationMap = get_world_2d().get_navigation_map()

	# Find children
	for child in get_children():
		if child is Guard:
			guardList.append(child)
		if child is PatrolPoint:
			patrolPoints.append(child)
		if child is ReportPoint:
			reportPoint = child
		if child is PursuitPoint:
			pursuitPoint = child
		if child is SecurityCamera:
			securityCameras.append(child)
			
	for i in range(patrolPoints.size()):
		if(i < patrolPoints.size() - 1):
			patrolPoints[i].nextPoint = patrolPoints[i + 1]
		else:
			patrolPoints[i].nextPoint = patrolPoints[0]
			
	for i in range(guardList.size()):
		guardList[i].speed = currentSpeed

	call_deferred("init_pathfinding")

func init_pathfinding():
	# Wait for the next physics frame to ensure the map is synchronized.
	await get_tree().physics_frame
	# Now that the map is ready, you can get the path.
	getRouteDistance()
	
func getRouteDistance():
	for i in range(patrolPoints.size()):
		var path
		if(i == patrolPoints.size() - 1):
			path = NavigationServer2D.map_get_path(NavigationMap, patrolPoints[i].position, patrolPoints[0].position, false)
		else:
			path = NavigationServer2D.map_get_path(NavigationMap, patrolPoints[i].position, patrolPoints[i + 1].position, false)
		patrolPointDistances.append(getPathDistance(path))
		
func getPathDistance(path_array: Array):
	var total_distance = 0.0
	if path_array.size() < 2:
		return total_distance

	for i in range(path_array.size() - 1):
		var current_point = path_array[i]
		var next_point = path_array[i+1]
		total_distance += current_point.distance_to(next_point)

	return total_distance

func updateAwareness():
	totalAwareness = localAwareness + main.globalAwareness
	awarenessPercent = min(totalAwareness / maxAwareness, 1)
	if(awarenessPercent >= 1):
		lockdown = true
	currentSpeed = baseSpeed + baseSpeed * awarenessPercent * (awarenessSpeedScale - 1)
	currentSweepScale = baseSweepScale + baseSweepScale * awarenessPercent * (awarenessSweepScale - 1)
	for i in range(guardList.size()):
		guardList[i].speed = currentSpeed
		guardList[i].sweepScale = currentSweepScale

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	timeSinceDeployment += delta
	thiefPositionKnown = false
	if(lockdown && main.timesNightExtended != localTimesNightExtended):
		localTimesNightExtended = main.timesNightExtended
		thiefPositionKnown = true
	if(main.globalAwareness != storedGlobalAwareness):
		storedGlobalAwareness = main.globalAwareness
		updateAwareness()
	for i in range(guardList.size()):
		if(guardList[i].thiefInView && guardList[i].state == 5):
			thiefPositionKnown = true
		match guardList[i].state:
			0:
				if (awarenessPercent >= float(i) / guardList.size() && timeSinceDeployment > deploymentGap):
					guardList[i].state = 1
					guardList[i].target = patrolPoints[0]
					guardList[i].patrolTarget = patrolPoints[0]
					guardList[i].pathCompleted = false
					timeSinceDeployment = 0
			1:
				if(guardList[i].thiefInView):
					guardList[i].state = 4
					guardList[i].previousState = 1
				if(guardList[i].pathCompleted):
					guardList[i].state = 2
					guardList[i].target = guardList[i].target.nextPoint
					guardList[i].patrolTarget = guardList[i].target.nextPoint
					guardList[i].pathCompleted = false
				if(guardList[i].inPursuit):
					guardList[i].state = 5
					guardList[i].previousState = 1
			2:
				if(guardList[i].thiefInView):
					guardList[i].state = 4
					guardList[i].previousState = 2
				if(guardList[i].pathCompleted):
					guardList[i].target = guardList[i].target.nextPoint
					guardList[i].patrolTarget = guardList[i].target.nextPoint
					guardList[i].pathCompleted = false
				if(guardList[i].inPursuit):
					guardList[i].state = 5
					guardList[i].previousState = 2
			3:
				if(guardList[i].pathCompleted):
					guardList[i].state = 0
					guardList[i].target = patrolPoints[0]
					guardList[i].pathCompleted = false
					localAwareness = maxAwareness
					updateAwareness()
			4:
				if(!guardList[i].thiefInView):
					localAwareness += 25
					updateAwareness()
					guardList[i].state = guardList[i].previousState
				if(guardList[i].inPursuit):
					guardList[i].state = 5
			5:
				if(!lockdown):
					guardList[i].state = 3
					guardList[i].target = reportPoint
				else:
					guardList[i].target = pursuitPoint
					if(guardList[i].pathCompleted && !guardList[i].thiefInView):
						guardList[i].state = 1
						guardList[i].target = guardList[i].patrolTarget
						guardList[i].pathCompleted = false
	if(thiefPositionKnown):
		pursuitPoint.position = lastKnownThiefPosition
