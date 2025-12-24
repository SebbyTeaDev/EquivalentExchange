extends Control

## Main UI controller for game test

@onready var day_label: Label = $VBox/DayInfo/DayLabel
@onready var requests_list: RichTextLabel = $VBox/RequestsPanel/RequestsList
@onready var request_details: RichTextLabel = $VBox/DetailsPanel/RequestDetails
@onready var results_display: RichTextLabel = $VBox/ResultsPanel/ResultsDisplay
@onready var solve_button: Button = $VBox/Controls/SolveButton
@onready var advance_day_button: Button = $VBox/Controls/AdvanceDayButton

var game_test: Node = null

func _ready() -> void:
	# Wait for nodes to be ready
	await get_tree().process_frame
	if solve_button:
		solve_button.pressed.connect(_on_solve_pressed)
	if advance_day_button:
		advance_day_button.pressed.connect(_on_advance_day_pressed)

func set_game_test(test_node: Node) -> void:
	game_test = test_node
	_refresh_display()

func _refresh_display() -> void:
	if game_test == null:
		return
	
	game_test.call_deferred("update_ui", self)

func update_day(day: int) -> void:
	day_label.text = "Day %d" % day

func update_requests(requests: Array) -> void:
	var text = "[b]Active Requests:[/b]\n\n"
	
	var main_requests = []
	var side_requests = []
	
	for request in requests:
		if request.request_type == Request.RequestType.MAIN:
			main_requests.append(request)
		else:
			side_requests.append(request)
	
	if main_requests.size() > 0:
		text += "[b]Main Requests:[/b]\n"
		for req in main_requests:
			text += "  • [%s] %s (%s)\n" % [req.get_state_string(), req.title, req.requester]
		text += "\n"
	
	if side_requests.size() > 0:
		text += "[b]Side Tasks:[/b]\n"
		for req in side_requests:
			text += "  • [%s] %s (%s)\n" % [req.get_state_string(), req.title, req.requester]
	
	requests_list.text = text

func update_request_details(request: Request) -> void:
	if request == null:
		request_details.text = "No request selected"
		return
	
	request_details.text = request.get_full_text()

func update_results(result_text: String) -> void:
	results_display.text = result_text

func _on_solve_pressed() -> void:
	if game_test:
		game_test.solve_random_request()

func _on_advance_day_pressed() -> void:
	if game_test:
		game_test.advance_day()

