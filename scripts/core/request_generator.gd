extends RefCounted
class_name RequestGenerator

## Generates alchemy requests based on player level and progression

static var request_counter: int = 0

## Generate a main request
static func generate_main_request(player_level: int, day: int, db: Database) -> Request:
	request_counter += 1
	var request = Request.new(request_counter, Request.RequestType.MAIN, "", "")
	
	# Select request template based on level
	var templates = _get_main_request_templates()
	var template = templates[randi() % templates.size()]
	
	request.title = template.title
	request.description = template.description
	request.requester = template.requester
	request.difficulty = GameConfig.calculate_difficulty(player_level, GameConfig.AlchemyArt.BASIC_SYNTHESIS)
	request.created_day = day
	request.expires_day = day + 1  # Expires next day
	
	# Set requirements based on template
	var req_cols: Array[String] = []
	for col in template.required_columns:
		req_cols.append(str(col))
	request.required_columns = req_cols
	
	var src_tables: Array[String] = []
	for tbl in template.source_tables:
		src_tables.append(str(tbl))
	request.source_tables = src_tables
	
	# Set filters if template has them
	if template.has("filters"):
		for key in template.filters:
			request.set_filter(key, template.filters[key])
	
	# Set sort if template has it
	if template.has("sort_column"):
		request.set_sort(template.sort_column, template.get("sort_ascending", true))
	
	# Set rewards based on difficulty
	request.base_gold = int(50 * request.difficulty)
	request.base_experience = int(100 * request.difficulty)
	request.base_reputation = int(10 * request.difficulty)
	
	# Generate expected result
	request.set_expected_result(_generate_expected_result(request, db))
	
	return request

## Generate a side task
static func generate_side_task(type: Request.RequestType, player_level: int, day: int, db: Database) -> Request:
	request_counter += 1
	var request = Request.new(request_counter, type, "", "")
	
	match type:
		Request.RequestType.SIDE_OPTIMIZATION:
			_generate_optimization_task(request, player_level, day, db)
		Request.RequestType.SIDE_MONEY:
			_generate_money_task(request, player_level, day, db)
		Request.RequestType.SIDE_SKILL:
			_generate_skill_task(request, player_level, day, db)
		Request.RequestType.SIDE_EXPLORATION:
			_generate_exploration_task(request, player_level, day, db)
	
	return request

## Get main request templates
static func _get_main_request_templates() -> Array:
	return [
		{
			"title": "Town Inventory Report",
			"description": "The town council needs a report on all ingredients currently in stock. Show the ingredient name, quantity, and location.",
			"requester": "Town Council",
			"required_columns": ["name", "quantity", "location"],
			"source_tables": ["inventory", "ingredients"],
			"filters": {},
			"sort_column": "name",
			"sort_ascending": true
		},
		{
			"title": "Common Ingredients List",
			"description": "The village baker needs a list of all common ingredients, sorted by cost from cheapest to most expensive.",
			"requester": "Village Baker",
			"required_columns": ["name", "base_cost"],
			"source_tables": ["ingredients"],
			"filters": {"rarity": "Common"},
			"sort_column": "base_cost",
			"sort_ascending": true
		},
		{
			"title": "Recent Transactions",
			"description": "The merchant guild requires a list of all transactions from the last week, showing transaction type, date, and total cost.",
			"requester": "Merchant Guild",
			"required_columns": ["transaction_type", "transaction_date", "total_cost"],
			"source_tables": ["transactions"],
			"filters": {},
			"sort_column": "transaction_date",
			"sort_ascending": false
		},
		{
			"title": "Expensive Ingredients",
			"description": "Find all ingredients that cost more than 50 gold pieces, showing name, cost, and rarity.",
			"requester": "Royal Alchemist",
			"required_columns": ["name", "base_cost", "rarity"],
			"source_tables": ["ingredients"],
			"filters": {},
			"sort_column": "base_cost",
			"sort_ascending": false
		}
	]

## Generate expected result for a request
static func _generate_expected_result(_request: Request, _db: Database) -> Array:
	# This is a simplified version - in full implementation, would execute the query
	# For now, return empty array - will be populated by request solver
	return []

## Generate optimization task
static func _generate_optimization_task(request: Request, level: int, day: int, _db: Database) -> void:
	request.title = "Optimization Challenge"
	request.description = "Find the most efficient way to combine ingredients and inventory tables. Minimize transformation steps."
	request.requester = "Efficiency Master"
	request.required_columns = ["name", "quantity"]
	request.source_tables = ["ingredients", "inventory"]
	request.difficulty = level * 0.5
	request.created_day = day
	request.expires_day = day + 3  # More time for optimization
	request.base_gold = 30
	request.base_experience = 50

## Generate money-making task
static func _generate_money_task(request: Request, level: int, day: int, _db: Database) -> void:
	request.title = "Quick Data Analysis"
	request.description = "A merchant needs quick analysis of common ingredients. Show name and cost only."
	request.requester = "Merchant"
	request.required_columns = ["name", "base_cost"]
	request.source_tables = ["ingredients"]
	request.set_filter("rarity", "Common")
	request.difficulty = level * 0.3
	request.created_day = day
	request.expires_day = day + 1
	request.base_gold = 50 + (level * 10)
	request.base_experience = 25

## Generate skill task
static func _generate_skill_task(request: Request, _level: int, day: int, _db: Database) -> void:
	request.title = "Practice: Basic Filtering"
	request.description = "Practice filtering ingredients by category. Show all herbs with their names and costs."
	request.requester = "Alchemy Tutor"
	request.required_columns = ["name", "base_cost"]
	request.source_tables = ["ingredients"]
	request.set_filter("category", "Herb")
	request.difficulty = 1.0
	request.created_day = day
	request.expires_day = day + 7  # Tutorials don't expire quickly
	request.base_gold = 10
	request.base_experience = 75

## Generate exploration task
static func _generate_exploration_task(request: Request, level: int, day: int, _db: Database) -> void:
	request.title = "Discover Rare Ingredients"
	request.description = "Explore the database and find all rare ingredients. Show their names and discovery locations."
	request.requester = "Explorer's Guild"
	request.required_columns = ["name", "source_location"]
	request.source_tables = ["ingredients"]
	request.set_filter("rarity", "Rare")
	request.difficulty = level * 0.4
	request.created_day = day
	request.expires_day = day + 5
	request.base_gold = 20
	request.base_experience = 60
