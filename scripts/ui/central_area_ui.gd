extends Control
class_name CentralAreaUI

## Central area UI - hub for navigation and request overview

@onready var day_label: Label = $VBox/DayInfo/DayLabel
@onready var requests_panel: Panel = $VBox/RequestsPanel
@onready var requests_list: RichTextLabel = $VBox/RequestsPanel/RequestsList
@onready var nav_to_library_button: Button = $VBox/Navigation/ToLibraryButton
@onready var nav_to_corner_button: Button = $VBox/Navigation/ToCornerButton
@onready var advance_day_button: Button = $VBox/Navigation/AdvanceDayButton

var game_controller: Node = null

func _ready() -> void:
	await get_tree().process_frame
	if nav_to_library_button:
		nav_to_library_button.pressed.connect(_on_nav_to_library)
	if nav_to_corner_button:
		nav_to_corner_button.pressed.connect(_on_nav_to_corner)
	if advance_day_button:
		advance_day_button.pressed.connect(_on_advance_day)

func set_game_controller(controller: Node) -> void:
	game_controller = controller
	_refresh_display()

func _refresh_display() -> void:
	if game_controller:
		game_controller.call_deferred("update_central_area_ui", self)

func update_day(day: int) -> void:
	day_label.text = "Day %d" % day

func update_requests(requests: Array) -> void:
	var text = "[b]Active Requests[/b]\n\n"
	
	if requests.is_empty():
		text += "No active requests. Click 'Advance Day' to get new requests."
		requests_list.text = text
		return
	
	var main_requests = []
	var side_requests = []
	
	for request in requests:
		if request.request_type == Request.RequestType.MAIN:
			main_requests.append(request)
		else:
			side_requests.append(request)
	
	if main_requests.size() > 0:
		text += "[b][color=yellow]Main Requests (%d):[/color][/b]\n" % main_requests.size()
		for req in main_requests:
			text += "  • [b]%s[/b] - %s\n" % [req.title, req.requester]
			var desc = req.description
			if desc.length() > 50:
				desc = desc.substr(0, 50) + "..."
			text += "    [i]%s[/i]\n" % desc
		text += "\n"
	
	if side_requests.size() > 0:
		text += "[b][color=cyan]Side Tasks (%d):[/color][/b]\n" % side_requests.size()
		for req in side_requests:
			text += "  • [b]%s[/b] - %s\n" % [req.title, req.requester]
	
	text += "\n[i]Click 'Go to Alchemy Corner' to work on a request[/i]"
	
	requests_list.text = text

func _on_nav_to_library() -> void:
	if game_controller:
		game_controller.navigate_to_library_nook()

func _on_nav_to_corner() -> void:
	if game_controller:
		game_controller.navigate_to_alchemy_corner()

func _on_advance_day() -> void:
	if game_controller:
		game_controller.advance_day()

