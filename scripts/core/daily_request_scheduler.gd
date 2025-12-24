extends RefCounted
class_name DailyRequestScheduler

## Generates daily requests (main + side tasks)

var player_level: int = 1
var request_manager: RequestManager
var day_manager: DayManager

func _init(manager: RequestManager, day_mgr: DayManager):
	request_manager = manager
	day_manager = day_mgr

## Generate daily requests
func generate_daily_requests(db: Database) -> void:
	var day = day_manager.get_current_day()
	
	# Generate main requests (1-3)
	var main_count = randi_range(1, 3)
	for i in range(main_count):
		var request = RequestGenerator.generate_main_request(player_level, day, db)
		request_manager.add_request(request)
	
	# Generate side tasks (3-5)
	var side_count = randi_range(3, 5)
	var side_types = [
		Request.RequestType.SIDE_OPTIMIZATION,
		Request.RequestType.SIDE_MONEY,
		Request.RequestType.SIDE_SKILL,
		Request.RequestType.SIDE_EXPLORATION
	]
	
	for i in range(side_count):
		var side_type = side_types[randi() % side_types.size()]
		var request = RequestGenerator.generate_side_task(side_type, player_level, day, db)
		request_manager.add_request(request)

## Set player level
func set_player_level(level: int) -> void:
	player_level = level

## Get player level
func get_player_level() -> int:
	return player_level

