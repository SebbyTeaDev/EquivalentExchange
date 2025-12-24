extends RefCounted
class_name RequestSolver

## Solves requests by building and executing ETL transformations

var etl_engine: ETLEngine
var db: Database

func _init(engine: ETLEngine, database: Database):
	etl_engine = engine
	db = database

## Solve a request programmatically
func solve_request(request: Request) -> Array:
	var chain = TransformationChain.new()
	
	# Build transformation chain based on request requirements
	# 1. Extract from source tables
	if request.source_tables.size() > 0:
		var extract_rune = Rune.create_extract(request.source_tables[0])
		chain.add_rune(extract_rune)
		
		# Handle joins if multiple source tables
		if request.source_tables.size() > 1:
			# For now, handle simple case where we join on ingredient_id
			# In full implementation, would need to detect join columns
			for i in range(1, request.source_tables.size()):
				var join_rune = Rune.create_join(request.source_tables[0], request.source_tables[i], "ingredient_id")
				chain.add_rune(join_rune)
	
	# 2. Apply filters
	for column in request.filter_conditions:
		var value = request.filter_conditions[column]
		var filter_rune = Rune.create_filter(column, "==", value)
		chain.add_rune(filter_rune)
	
	# 3. Apply sorting
	if request.sort_requirements.size() > 0:
		var sort_col = request.sort_requirements.get("column", "")
		var ascending = request.sort_requirements.get("ascending", true)
		if sort_col != "":
			var sort_rune = Rune.create_sort(sort_col, ascending)
			chain.add_rune(sort_rune)
	
	# 4. Select columns
	if request.required_columns.size() > 0:
		var select_rune = Rune.create_select(request.required_columns)
		chain.add_rune(select_rune)
	
	# 5. Load (mark completion)
	var load_rune = Rune.create_load("result")
	chain.add_rune(load_rune)
	
	# Execute chain
	return etl_engine.execute_chain(chain)

## Generate expected result for a request (for comparison)
func generate_expected_result(request: Request) -> Array:
	# This executes the "correct" solution to get expected result
	return solve_request(request)

