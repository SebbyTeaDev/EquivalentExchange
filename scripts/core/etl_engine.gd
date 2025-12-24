extends RefCounted
class_name ETLEngine

## Executes ETL transformation chains

var db: Database

func _init(database: Database):
	db = database

## Execute a transformation chain
func execute_chain(chain: TransformationChain) -> Array:
	# Validate chain
	var validation = chain.validate()
	if not validation.valid:
		push_error("Invalid transformation chain: %s" % str(validation.errors))
		return []
	
	var current_data: Array = []
	
	# Execute each rune in sequence
	for rune in chain.get_runes():
		match rune.rune_type:
			Rune.RuneType.EXTRACT:
				current_data = _execute_extract(rune)
			Rune.RuneType.FILTER:
				current_data = _execute_filter(current_data, rune)
			Rune.RuneType.SORT:
				current_data = _execute_sort(current_data, rune)
			Rune.RuneType.SELECT:
				current_data = _execute_select(current_data, rune)
			Rune.RuneType.AGGREGATE:
				current_data = _execute_aggregate(current_data, rune)
			Rune.RuneType.JOIN:
				current_data = _execute_join(current_data, rune)
			Rune.RuneType.TRANSFORM:
				current_data = _execute_transform(current_data, rune)
			Rune.RuneType.LOAD:
				# Load doesn't modify data, just marks completion
				pass
	
	return current_data

## Execute Extract rune
func _execute_extract(rune: Rune) -> Array:
	var source_table = rune.parameters.get("source_table", "")
	if source_table == "":
		push_error("Extract rune missing source_table parameter")
		return []
	
	return db.query(source_table, {})

## Execute Filter rune
func _execute_filter(data: Array, rune: Rune) -> Array:
	var column = rune.parameters.get("column", "")
	var operator = rune.parameters.get("operator", "==")
	var value = rune.parameters.get("value", null)
	
	if column == "":
		return data
	
	var filtered: Array = []
	for row in data:
		if not row.has(column):
			continue
		
		var row_value = row[column]
		var matches = false
		
		match operator:
			"==", "=":
				matches = row_value == value
			"!=", "<>":
				matches = row_value != value
			">":
				matches = _compare_values(row_value, value) > 0
			">=":
				matches = _compare_values(row_value, value) >= 0
			"<":
				matches = _compare_values(row_value, value) < 0
			"<=":
				matches = _compare_values(row_value, value) <= 0
			_:
				matches = row_value == value
		
		if matches:
			filtered.append(row)
	
	return filtered

## Execute Sort rune
func _execute_sort(data: Array, rune: Rune) -> Array:
	var column = rune.parameters.get("column", "")
	var ascending = rune.parameters.get("ascending", true)
	
	if column == "":
		return data
	
	var sorted = data.duplicate()
	sorted.sort_custom(func(a, b): return _sort_compare(a, b, column, ascending))
	return sorted

## Sort comparison function
func _sort_compare(a: Dictionary, b: Dictionary, column: String, ascending: bool) -> bool:
	if not a.has(column) or not b.has(column):
		return false
	
	var a_val = a[column]
	var b_val = b[column]
	var comparison = _compare_values(a_val, b_val)
	
	if ascending:
		return comparison < 0
	else:
		return comparison > 0

## Execute Select rune
func _execute_select(data: Array, rune: Rune) -> Array:
	var columns = rune.parameters.get("columns", [])
	if columns.is_empty():
		return data
	
	var selected: Array = []
	for row in data:
		var new_row: Dictionary = {}
		for col in columns:
			if row.has(col):
				new_row[col] = row[col]
		selected.append(new_row)
	
	return selected

## Execute Aggregate rune
func _execute_aggregate(data: Array, rune: Rune) -> Array:
	var function = rune.parameters.get("function", Rune.AggregateFunction.COUNT)
	var column = rune.parameters.get("column", "")
	var _group_by = rune.parameters.get("group_by", [])
	
	# Simplified aggregation - for full implementation would need grouping
	match function:
		Rune.AggregateFunction.COUNT:
			return [{"count": data.size()}]
		Rune.AggregateFunction.SUM:
			if column != "":
				var sum = 0.0
				for row in data:
					if row.has(column):
						var val = row[column]
						if val is float or val is int:
							sum += float(val)
				return [{"sum_%s" % column: sum}]
		Rune.AggregateFunction.AVG:
			if column != "":
				var sum = 0.0
				var count = 0
				for row in data:
					if row.has(column):
						var val = row[column]
						if val is float or val is int:
							sum += float(val)
							count += 1
				return [{"avg_%s" % column: sum / count if count > 0 else 0.0}]
	
	return data

## Execute Join rune (simplified - handles basic joins)
func _execute_join(data: Array, rune: Rune) -> Array:
	var right_table_name = rune.parameters.get("right_table", "")
	var join_column = rune.parameters.get("join_column", "")
	
	if right_table_name == "" or join_column == "":
		return data
	
	# Get right table data
	var right_data = db.query(right_table_name, {})
	
	# Perform join
	var joined: Array = []
	for left_row in data:
		if not left_row.has(join_column):
			continue
		
		var join_value = left_row[join_column]
		for right_row in right_data:
			if right_row.has(join_column) and right_row[join_column] == join_value:
				# Combine rows
				var combined = left_row.duplicate()
				# Add right table columns with prefix to avoid conflicts
				for key in right_row:
					if key != join_column:
						combined[right_table_name + "_" + key] = right_row[key]
				joined.append(combined)
				break
	
	return joined if joined.size() > 0 else data

## Execute Transform rune
func _execute_transform(data: Array, rune: Rune) -> Array:
	var transform_func = rune.parameters.get("function", null)
	if transform_func == null or not transform_func is Callable:
		return data
	
	var transformed: Array = []
	for row in data:
		var result = transform_func.call(row)
		if result is Dictionary:
			transformed.append(result)
		else:
			transformed.append(row)
	
	return transformed

## Compare two values for sorting/filtering
func _compare_values(a: Variant, b: Variant) -> int:
	if a == null and b == null:
		return 0
	if a == null:
		return -1
	if b == null:
		return 1
	
	if a is float or a is int:
		if b is float or b is int:
			var diff = float(a) - float(b)
			if diff < 0:
				return -1
			elif diff > 0:
				return 1
			else:
				return 0
	
	if a is String and b is String:
		if a < b:
			return -1
		elif a > b:
			return 1
		else:
			return 0
	
	return 0
