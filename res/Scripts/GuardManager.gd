extends Node2D

class_name GuardManager

var main
var player

var guardList: Array[Guard] = []
var originalGuardPositions: Array[Vector2] = []
var patrolPoints: Array[PatrolPoint] = []
var patrolPointDistances: Array[float] = []
var reportPoint: ReportPoint = null
var pursuitPoint: PursuitPoint = null
var securityCameras: Array[SecurityCamera] = []
var exhibitList: Array[Exhibit] = []
var localExhibitStolenStatus: Array[bool] = []

var deploymentGap: int = 10
var timeSinceDeployment: float = 10
var baseSpeed: int = 30
var baseSweepScale: float = 1.0
var runningScale: float = 2
var currentSpeed: float = 30
var currentSweepScale: float = 1

var localAwareness: float = 0
var storedGlobalAwareness: float = 0
var totalAwareness: float = 0
var maxAwareness: float = 600
var lockdown: bool = false
var thiefPositionKnown: bool = false
var lastKnownThiefPosition: Vector2
var awarenessPercent: float
var awarenessSpeedScale: float = 2
var awarenessSweepScale: float = 3

var localTimesNightExtended
var localIsDay: bool = true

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
			originalGuardPositions.append(child.position)
		if child is SecurityCamera:
			securityCameras.append(child)
		if child is Exhibit:
			exhibitList.append(child)
			localExhibitStolenStatus.append(false)
		if child is PatrolPoint:
			patrolPoints.append(child)
		if child is ReportPoint:
			reportPoint = child
		if child is PursuitPoint:
			pursuitPoint = child
			
	for i in range(patrolPoints.size()):
		if(i < patrolPoints.size() - 1):
			patrolPoints[i].nextPoint = patrolPoints[i + 1]
		else:
			patrolPoints[i].nextPoint = patrolPoints[0]
			
	for i in range(guardList.size()):
		guardList[i].speed = currentSpeed

func updateAwareness():
	totalAwareness = localAwareness + main.globalAwareness
	awarenessPercent = min(totalAwareness / maxAwareness, 1)
	if(awarenessPercent >= 1):
		lockdown = true
	else:
		lockdown = false
	currentSpeed = baseSpeed + baseSpeed * awarenessPercent * (awarenessSpeedScale - 1)
	currentSweepScale = baseSweepScale + baseSweepScale * awarenessPercent * (awarenessSweepScale - 1)
	for i in range(guardList.size()):
		guardList[i].speed = currentSpeed
		guardList[i].sweepScale = currentSweepScale

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(player == null):
		player = main.player
	if(main.timePassing):
		timeSinceDeployment += delta
		thiefPositionKnown = false
		if(localIsDay != main.isDay):
			localIsDay = main.isDay
			localAwareness = 0
			for i in range(exhibitList.size()):
				if(exhibitList[i].stolen):
					localAwareness += exhibitList[i].awarenessWhenStolen
					updateAwareness()
			for i in range(guardList.size()):
				guardList[i].position = originalGuardPositions[i]
				guardList[i].state = 0
		if(main.timesNightExtended != localTimesNightExtended):
			localTimesNightExtended = main.timesNightExtended
			if(lockdown):
				lastKnownThiefPosition = player.position
				thiefPositionKnown = true
		if(main.globalAwareness != storedGlobalAwareness):
			storedGlobalAwareness = main.globalAwareness
			updateAwareness()
		for i in range(exhibitList.size()):
			if(exhibitList[i].stolen && localExhibitStolenStatus[i] == false):
				localExhibitStolenStatus[i] = true
				localAwareness += exhibitList[i].awarenessWhenStolen
		for i in range(securityCameras.size()):
			if(securityCameras[i].thiefInView && securityCameras[i].alerted):
				localAwareness = maxAwareness
				updateAwareness()
				thiefPositionKnown = true
		for i in range(guardList.size()):
			if(guardList[i].thiefInView && guardList[i].state == 5):
				thiefPositionKnown = true
		for i in range(guardList.size()):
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
					if(thiefPositionKnown):
						guardList[i].state = 5
						guardList[i].previousState = 1
				2:
					guardList[i].speed = currentSpeed
					for j in range(guardList.size()):
						if (i > j && guardList[j].state == 2 && guardList[i].position.distance_to(guardList[j].position) < 300):
							guardList[i].speed *= 0.25
					if(guardList[i].thiefInView):
						guardList[i].state = 4
						guardList[i].previousState = 2
					if(guardList[i].pathCompleted):
						guardList[i].target = guardList[i].target.nextPoint
						guardList[i].patrolTarget = guardList[i].target.nextPoint
						guardList[i].pathCompleted = false
					if(thiefPositionKnown):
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
						guardList[i].detectionTime = 0
						localAwareness += 25
						updateAwareness()
						guardList[i].state = guardList[i].previousState
					else:
						guardList[i].detectionTime += delta
					if(guardList[i].detectionTime >= guardList[i].maxDetectionTime):
						guardList[i].detectionTime = 0
						guardList[i].state = 5
				5:
					if(guardList[i].thiefInView):
						guardList[i].pursuitTime = 1.0
					if(!lockdown):
						guardList[i].state = 3
						guardList[i].target = reportPoint
					else:
						guardList[i].target = pursuitPoint
						if(guardList[i].pathCompleted && !guardList[i].thiefInView && guardList[i].position.distance_to(player.position) > 48):
							guardList[i].state = 1
							guardList[i].target = guardList[i].patrolTarget
							guardList[i].pathCompleted = false
		if(thiefPositionKnown && lockdown):
			pursuitPoint.position = lastKnownThiefPosition
