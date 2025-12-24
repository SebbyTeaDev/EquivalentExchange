extends Node
class_name GameController

## Main game controller - replaces game_test with proper game structure

var db: Database
var request_manager: RequestManager
var day_manager: DayManager
var daily_scheduler: DailyRequestScheduler
var etl_engine: ETLEngine
var request_solver: RequestSolver
var request_evaluator: RequestEvaluator
var room_manager: RoomManager

# UI references
var central_area_ui: Control = null
var library_nook_ui: Control = null
var alchemy_corner_ui: Control = null
var result_popup: AcceptDialog = null

# Current state
var selected_request: Request = null
var player_gold: int = 0
var player_experience: int = 0
var player_level: int = 1

func _ready() -> void:
	print("=== Initializing Game ===")
	
	# Initialize database
	db = Database.new()
	SampleDataGenerator.generate_sample_database(db)
	print("Database initialized")
	
	# Initialize managers
	request_manager = RequestManager.new()
	day_manager = DayManager.new()
	daily_scheduler = DailyRequestScheduler.new(request_manager, day_manager)
	daily_scheduler.set_player_level(player_level)
	etl_engine = ETLEngine.new(db)
	request_solver = RequestSolver.new(etl_engine, db)
	request_evaluator = RequestEvaluator.new(request_solver)
	
	# Create room manager
	room_manager = RoomManager.new()
	room_manager.name = "RoomManager"
	add_child(room_manager)
	room_manager.view_changed.connect(_on_view_changed)
	
	# Find UI elements
	central_area_ui = get_node_or_null("CanvasLayer/CentralAreaUI")
	library_nook_ui = get_node_or_null("CanvasLayer/LibraryNookUI")
	alchemy_corner_ui = get_node_or_null("CanvasLayer/AlchemyCornerUI")
	result_popup = get_node_or_null("CanvasLayer/ResultPopup")
	
	# Setup UI
	if central_area_ui and central_area_ui.has_method("set_game_controller"):
		central_area_ui.set_game_controller(self)
	
	if library_nook_ui and library_nook_ui.has_method("set_game_controller"):
		library_nook_ui.set_game_controller(self, db)
	
	if alchemy_corner_ui and alchemy_corner_ui.has_method("set_game_controller"):
		alchemy_corner_ui.set_game_controller(self, etl_engine)
	
	# Connect day manager signals
	day_manager.day_started.connect(_on_day_started)
	day_manager.day_ended.connect(_on_day_ended)
	
	# Start first day
	day_manager.start_day()
	
	print("Game initialized successfully")

func _on_day_started(day: int) -> void:
	print("Day %d started" % day)
	generate_daily_requests()
	update_all_ui()

func _on_day_ended(day: int) -> void:
	print("Day %d ended" % day)
	request_manager.check_expired_requests(day)

func _on_view_changed(_new_view: RoomManager.RoomView) -> void:
	update_all_ui()

func generate_daily_requests() -> void:
	daily_scheduler.generate_daily_requests(db)
	var stats = request_manager.get_stats()
	print("Generated %d main requests and %d side tasks" % [stats.main_active, stats.side_active])

## Navigation functions
func navigate_to_central_area() -> void:
	if room_manager:
		room_manager.change_view(RoomManager.RoomView.CENTRAL_AREA)

func navigate_to_library_nook() -> void:
	if room_manager:
		room_manager.change_view(RoomManager.RoomView.LIBRARY_NOOK)

func navigate_to_alchemy_corner() -> void:
	if room_manager:
		room_manager.change_view(RoomManager.RoomView.ALCHEMY_CORNER)
	# If we have a selected request, set it in the corner
	# Otherwise, use first available request
	if not selected_request:
		var active = request_manager.get_active_requests()
		if active.size() > 0:
			selected_request = active[0]
	
	if selected_request and alchemy_corner_ui:
		alchemy_corner_ui.set_request(selected_request)

## Select a request to work on
func select_request(request: Request) -> void:
	selected_request = request
	# Navigate to alchemy corner to work on it
	navigate_to_alchemy_corner()
	
	# Update alchemy corner with the request
	if alchemy_corner_ui:
		alchemy_corner_ui.set_request(request)

## Submit a solution for the selected request
func submit_solution(request: Request, solution_data: Array, transformation_steps: int) -> void:
	if not request:
		return
	
	print("\n=== Submitting Solution: %s ===" % request.title)
	
	# Start request if not already
	if request.state == Request.RequestState.NEW:
		request_manager.start_request(request.request_id)
	
	# Submit solution
	request_manager.submit_request(request.request_id, solution_data)
	
	# Evaluate solution
	var quality_result = request_evaluator.evaluate_solution(request, solution_data, transformation_steps)
	
	# Calculate rewards
	var rewards = request_evaluator.calculate_rewards(request, quality_result)
	
	# Apply rewards
	player_gold += rewards.gold
	player_experience += rewards.experience
	
	# Check for level up
	var new_level = _calculate_level_from_experience(player_experience)
	if new_level > player_level:
		player_level = new_level
		daily_scheduler.set_player_level(player_level)
		print("Level up! Now level %d" % player_level)
	
	# Complete request
	request_manager.complete_request(request.request_id, quality_result.total_score)
	
	# Show results
	_show_solution_results(request, quality_result, rewards)
	
	# Update UI
	update_all_ui()
	
	# Navigate back to central area
	navigate_to_central_area()

## Show solution results
func _show_solution_results(request: Request, quality_result: QualityScorer.QualityResult, rewards: Dictionary) -> void:
	var result_text = "[b]Request Completed: %s[/b]\n\n" % request.title
	result_text += "[b]Quality Score: %.1f%% (%s)[/b]\n\n" % [
		quality_result.total_score * 100,
		QualityScorer._get_tier_name(quality_result.quality_tier)
	]
	result_text += "[b]Rewards Earned:[/b]\n"
	result_text += "  Gold: +%d (Total: %d)\n" % [rewards.gold, player_gold]
	result_text += "  Experience: +%d (Total: %d)\n" % [rewards.experience, player_experience]
	result_text += "  Reputation: +%d\n\n" % rewards.reputation
	result_text += "[b]Feedback:[/b]\n"
	for feedback_line in quality_result.feedback:
		result_text += "  %s\n" % feedback_line
	
	print(result_text)
	
	# Show in popup if available
	if result_popup and result_popup.has_method("show_results"):
		result_popup.show_results(request, quality_result, rewards)

## Calculate level from experience
func _calculate_level_from_experience(experience: int) -> int:
	# Simple formula: level = sqrt(experience / 100) + 1
	return int(sqrt(float(experience) / 100.0)) + 1

## Update all UI elements
func update_all_ui() -> void:
	update_central_area_ui(central_area_ui)
	if library_nook_ui and library_nook_ui.visible:
		# Library nook updates itself when visible
		pass
	if alchemy_corner_ui and alchemy_corner_ui.visible:
		# Alchemy corner updates itself
		pass

## Update central area UI
func update_central_area_ui(ui: Control) -> void:
	if not ui or not ui.has_method("update_day"):
		return
	
	ui.update_day(day_manager.get_current_day())
	ui.update_requests(request_manager.get_active_requests())

## Advance to next day
func advance_day() -> void:
	day_manager.advance_day()
