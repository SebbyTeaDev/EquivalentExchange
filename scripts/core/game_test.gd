extends Node

## Complete game test integrating all systems

var db: Database
var request_manager: RequestManager
var day_manager: DayManager
var daily_scheduler: DailyRequestScheduler
var etl_engine: ETLEngine
var request_solver: RequestSolver
var request_evaluator: RequestEvaluator

var ui: Control = null

func _ready() -> void:
	print("=== Initializing Game Test ===")
	
	# Initialize database
	db = Database.new()
	SampleDataGenerator.generate_sample_database(db)
	print("Database initialized")
	
	# Initialize managers
	request_manager = RequestManager.new()
	day_manager = DayManager.new()
	daily_scheduler = DailyRequestScheduler.new(request_manager, day_manager)
	etl_engine = ETLEngine.new(db)
	request_solver = RequestSolver.new(etl_engine, db)
	request_evaluator = RequestEvaluator.new(request_solver)
	
	# Connect day manager signals
	day_manager.day_started.connect(_on_day_started)
	day_manager.day_ended.connect(_on_day_ended)
	
	# Find UI (it's under CanvasLayer)
	ui = get_node_or_null("CanvasLayer/GameTestUI")
	if ui:
		print("UI found: %s" % ui.name)
		if ui.has_method("set_game_test"):
			ui.set_game_test(self)
		else:
			print("UI doesn't have set_game_test method")
	else:
		print("UI not found! Looking for CanvasLayer/GameTestUI")
	
	# Start first day (this will trigger _on_day_started which generates requests)
	day_manager.start_day()
	
	print("Game test initialized successfully")

func _on_day_started(day: int) -> void:
	print("Day %d started" % day)
	generate_daily_requests()
	if ui:
		update_ui(ui)

func _on_day_ended(day: int) -> void:
	print("Day %d ended" % day)
	# Check for expired requests
	request_manager.check_expired_requests(day)

func generate_daily_requests() -> void:
	daily_scheduler.generate_daily_requests(db)
	var stats = request_manager.get_stats()
	print("Generated %d main requests and %d side tasks" % [stats.main_active, stats.side_active])

func solve_random_request() -> void:
	var active = request_manager.get_active_requests()
	if active.is_empty():
		print("No active requests to solve")
		return
	
	var request = active[randi() % active.size()]
	solve_request(request)

func solve_request(request: Request) -> void:
	print("\n=== Solving Request: %s ===" % request.title)
	
	var result_text = "[b]Request: %s[/b]\n\n" % request.title
	
	# Start request
	if not request_manager.start_request(request.request_id):
		result_text += "[color=red]Error: Could not start request[/color]"
		if ui:
			ui.update_results(result_text)
		return
	
	# Solve it
	var solution: Array = []
	var error_occurred = false
	var error_message = ""
	
	# Wrap in error handling
	var solve_result = _safe_solve_request(request)
	if solve_result.has("error"):
		error_occurred = true
		error_message = solve_result.error
		solution = []
	else:
		solution = solve_result.solution
	
	if error_occurred:
		result_text += "[color=red]Error solving request: %s[/color]" % error_message
		print("Error: %s" % error_message)
		if ui:
			ui.update_results(result_text)
		return
	
	print("Solution generated: %d rows" % solution.size())
	
	# Submit solution
	request_manager.submit_request(request.request_id, solution)
	
	# Evaluate solution
	var quality_result: QualityScorer.QualityResult = null
	var eval_result = _safe_evaluate_solution(request, solution)
	if eval_result.has("error"):
		result_text += "[color=red]Error evaluating solution: %s[/color]" % eval_result.error
		print("Error: %s" % eval_result.error)
		if ui:
			ui.update_results(result_text)
		return
	else:
		quality_result = eval_result.quality_result
	
	# Calculate rewards
	var rewards = request_evaluator.calculate_rewards(request, quality_result)
	
	# Complete request
	request_manager.complete_request(request.request_id, quality_result.total_score)
	
	# Display results
	result_text += "[b]Quality Score: %.1f%% (%s)[/b]\n\n" % [
		quality_result.total_score * 100,
		QualityScorer._get_tier_name(quality_result.quality_tier)
	]
	result_text += "[b]Score Breakdown:[/b]\n"
	result_text += "  Accuracy: %.1f%%\n" % (quality_result.accuracy_score * 100)
	result_text += "  Format: %.1f%%\n" % (quality_result.format_score * 100)
	result_text += "  Completeness: %.1f%%\n\n" % (quality_result.completeness_score * 100)
	result_text += "[b]Rewards:[/b]\n"
	result_text += "  Gold: %d\n" % rewards.gold
	result_text += "  Experience: %d\n" % rewards.experience
	result_text += "  Reputation: %d\n\n" % rewards.reputation
	result_text += "[b]Feedback:[/b]\n"
	for feedback_line in quality_result.feedback:
		result_text += "  %s\n" % feedback_line
	
	print(result_text)
	
	if ui:
		ui.update_results(result_text)
		update_ui(ui)

## Safely solve a request with error handling
func _safe_solve_request(request: Request) -> Dictionary:
	var result: Dictionary = {}
	
	# Try to solve with error handling
	var solution: Array = []
	
	# Wrap in try-catch equivalent (check for null/errors)
	if request == null:
		result["error"] = "Request is null"
		return result
	
	if request.source_tables.is_empty():
		result["error"] = "Request has no source tables"
		return result
	
	# Try to solve
	solution = request_solver.solve_request(request)
	
	if solution == null:
		result["error"] = "Solution is null"
		return result
	
	result["solution"] = solution
	return result

## Safely evaluate a solution with error handling
func _safe_evaluate_solution(request: Request, solution: Array) -> Dictionary:
	var result: Dictionary = {}
	
	# Try to evaluate
	var quality_result = request_evaluator.evaluate_solution(request, solution, 4)
	if quality_result:
		result["quality_result"] = quality_result
	else:
		result["error"] = "Failed to evaluate solution"
	
	return result

func advance_day() -> void:
	day_manager.advance_day()

func update_ui(ui_control: Control) -> void:
	if not ui_control:
		return
	
	ui_control.update_day(day_manager.get_current_day())
	ui_control.update_requests(request_manager.get_active_requests())
	
	# Show first request details
	var active = request_manager.get_active_requests()
	if active.size() > 0:
		ui_control.update_request_details(active[0])
	else:
		ui_control.update_request_details(null)

