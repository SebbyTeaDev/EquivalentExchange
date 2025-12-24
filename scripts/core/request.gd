extends RefCounted
class_name Request

## Represents an alchemy request with requirements and expected results

enum RequestType {
	MAIN,           # Primary story/progression request
	SIDE_OPTIMIZATION,  # Optimization puzzle
	SIDE_MONEY,     # Money-making task
	SIDE_SKILL,     # Skill challenge
	SIDE_EXPLORATION # Exploration task
}

enum RequestState {
	NEW,
	IN_PROGRESS,
	SUBMITTED,
	COMPLETED,
	EXPIRED
}

var request_id: int
var request_type: RequestType
var state: RequestState = RequestState.NEW

# Request details
var title: String
var description: String
var requester: String  # Who is making the request
var difficulty: float

# Requirements
var required_columns: Array[String] = []  # Columns that must be in result
var optional_columns: Array[String] = []  # Optional columns (bonus if included)
var filter_conditions: Dictionary = {}  # Filter requirements
var sort_requirements: Dictionary = {}  # Sort column and direction
var expected_row_count: int = -1  # -1 means any count is acceptable
var expected_row_count_range: Vector2i = Vector2i(-1, -1)  # Min, Max range

# Expected result (for comparison)
var expected_result: Array = []  # Array of dictionaries (rows)

# Rewards
var base_gold: int = 0
var base_experience: int = 0
var base_reputation: int = 0

# Timing
var created_day: int = 0
var expires_day: int = -1  # -1 means no expiration
var time_limit_seconds: float = -1.0  # -1 means no time limit

# Metadata
var source_tables: Array[String] = []  # Tables needed for this request
var required_arts: Array = []  # Alchemy arts needed (optional)

func _init(id: int, type: RequestType, req_title: String, req_description: String):
	request_id = id
	request_type = type
	title = req_title
	description = req_description

## Set filter conditions
func set_filter(column: String, value: Variant) -> void:
	filter_conditions[column] = value

## Set sort requirements
func set_sort(column: String, ascending: bool = true) -> void:
	sort_requirements = {"column": column, "ascending": ascending}

## Set expected result for comparison
func set_expected_result(result: Array) -> void:
	expected_result = result

## Check if request is expired
func is_expired(current_day: int) -> bool:
	if expires_day == -1:
		return false
	return current_day > expires_day

## Get request type as string
func get_type_string() -> String:
	match request_type:
		RequestType.MAIN:
			return "Main"
		RequestType.SIDE_OPTIMIZATION:
			return "Side: Optimization"
		RequestType.SIDE_MONEY:
			return "Side: Money"
		RequestType.SIDE_SKILL:
			return "Side: Skill"
		RequestType.SIDE_EXPLORATION:
			return "Side: Exploration"
		_:
			return "Unknown"

## Get state as string
func get_state_string() -> String:
	match state:
		RequestState.NEW:
			return "New"
		RequestState.IN_PROGRESS:
			return "In Progress"
		RequestState.SUBMITTED:
			return "Submitted"
		RequestState.COMPLETED:
			return "Completed"
		RequestState.EXPIRED:
			return "Expired"
		_:
			return "Unknown"

## Get full request text for display
func get_full_text() -> String:
	var text = "[%s] %s\n" % [get_type_string(), title]
	text += "From: %s\n" % requester
	text += "\n%s\n" % description
	if required_columns.size() > 0:
		text += "\nRequired columns: %s\n" % ", ".join(required_columns)
	if filter_conditions.size() > 0:
		text += "Filters: %s\n" % str(filter_conditions)
	if sort_requirements.size() > 0:
		text += "Sort by: %s (%s)\n" % [sort_requirements.get("column", ""), "ASC" if sort_requirements.get("ascending", true) else "DESC"]
	return text

