extends RefCounted
class_name DataComparator

## Compares two data arrays and identifies differences

class ComparisonResult:
	var is_match: bool = false
	var accuracy_score: float = 0.0
	var format_score: float = 0.0
	var completeness_score: float = 0.0
	var differences: Array = []  # Array of difference descriptions
	var missing_columns: Array = []  # Array[String] - using Array for flexibility
	var extra_columns: Array = []  # Array[String] - using Array for flexibility
	var row_count_diff: int = 0
	var value_differences: int = 0

## Compare expected vs actual data
static func compare(expected: Array, actual: Array, required_columns: Array[String] = []) -> ComparisonResult:
	var result = ComparisonResult.new()
	
	if expected.is_empty() and actual.is_empty():
		result.is_match = true
		result.accuracy_score = 1.0
		result.format_score = 1.0
		result.completeness_score = 1.0
		return result
	
	# Compare structure
	var structure_result = _compare_structure(expected, actual, required_columns)
	# Convert to Array (not Array[String]) for flexibility
	result.missing_columns = structure_result.missing_columns.duplicate()
	result.extra_columns = structure_result.extra_columns.duplicate()
	
	# Compare row count
	result.row_count_diff = actual.size() - expected.size()
	
	# Compare values
	var value_result = _compare_values(expected, actual)
	result.value_differences = value_result.differences_count
	result.differences = value_result.differences
	
	# Calculate scores
	result.accuracy_score = _calculate_accuracy_score(structure_result, value_result, expected.size())
	result.format_score = _calculate_format_score(structure_result, expected, actual)
	result.completeness_score = _calculate_completeness_score(structure_result, expected, actual, required_columns)
	
	result.is_match = (result.accuracy_score >= 0.95 and result.format_score >= 0.95 and result.completeness_score >= 0.95)
	
	return result

## Compare data structure (columns)
static func _compare_structure(expected: Array, actual: Array, required_columns: Array[String]) -> Dictionary:
	var result = {
		"missing_columns": [],  # Regular Array, not Array[String]
		"extra_columns": [],  # Regular Array, not Array[String]
		"column_order_match": true
	}
	
	if expected.is_empty() or actual.is_empty():
		return result
	
	# Get columns from first row
	var expected_columns = expected[0].keys()
	var actual_columns = actual[0].keys()
	
	# Check for missing required columns
	if required_columns.size() > 0:
		for col in required_columns:
			if not actual_columns.has(col):
				result.missing_columns.append(col)
	else:
		# Use expected columns as required
		for col in expected_columns:
			if not actual_columns.has(col):
				result.missing_columns.append(col)
	
	# Check for extra columns (only if we have required columns specified)
	if required_columns.size() > 0:
		for col in actual_columns:
			if not required_columns.has(col):
				result.extra_columns.append(col)
	
	# Check column order (if required columns specified, check order)
	if required_columns.size() > 0:
		for i in range(min(required_columns.size(), actual_columns.size())):
			if actual_columns[i] != required_columns[i]:
				result.column_order_match = false
				break
	
	return result

## Compare data values
static func _compare_values(expected: Array, actual: Array) -> Dictionary:
	var result = {
		"differences_count": 0,
		"differences": []
	}
	
	if expected.is_empty() or actual.is_empty():
		return result
	
	# Compare row by row (up to minimum count)
	var min_rows = min(expected.size(), actual.size())
	
	for i in range(min_rows):
		var expected_row = expected[i]
		var actual_row = actual[i]
		
		# Compare each column
		for key in expected_row:
			if actual_row.has(key):
				var expected_val = expected_row[key]
				var actual_val = actual_row[key]
				
				# Handle different types
				if _values_differ(expected_val, actual_val):
					result.differences_count += 1
					result.differences.append("Row %d, column '%s': expected %s, got %s" % [i, key, str(expected_val), str(actual_val)])
	
	# Count missing/extra rows
	if expected.size() != actual.size():
		var diff = abs(expected.size() - actual.size())
		result.differences.append("%d %s row(s)" % [diff, "missing" if actual.size() < expected.size() else "extra"])
	
	return result

## Check if two values differ
static func _values_differ(expected: Variant, actual: Variant) -> bool:
	# Handle nulls
	if expected == null and actual == null:
		return false
	if expected == null or actual == null:
		return true
	
	# Handle numbers (allow small floating point differences)
	if expected is float or expected is int:
		if actual is float or actual is int:
			var diff = abs(float(expected) - float(actual))
			return diff > 0.01  # Small tolerance for floating point
		return true
	
	# Handle strings (case-sensitive for now)
	if expected is String and actual is String:
		return expected != actual
	
	# Default comparison
	return expected != actual

## Calculate accuracy score (40% weight)
static func _calculate_accuracy_score(structure: Dictionary, values: Dictionary, expected_row_count: int) -> float:
	var score = 1.0
	
	# Penalty for missing columns
	if structure.missing_columns.size() > 0:
		score -= 0.2 * (float(structure.missing_columns.size()) / max(1, structure.missing_columns.size() + 5))
	
	# Penalty for value differences
	if expected_row_count > 0:
		var value_accuracy = 1.0 - (float(values.differences_count) / float(expected_row_count * 5))  # Assume ~5 columns per row
		score = (score + value_accuracy) / 2.0
	
	# Penalty for row count differences
	if expected_row_count > 0:
		var row_diff_ratio = abs(values.get("row_count_diff", 0)) / float(expected_row_count)
		score -= row_diff_ratio * 0.3
	
	return clamp(score, 0.0, 1.0)

## Calculate format score (30% weight)
static func _calculate_format_score(structure: Dictionary, _expected: Array, _actual: Array) -> float:
	var score = 1.0
	
	# Penalty for wrong column order
	if not structure.get("column_order_match", true):
		score -= 0.2
	
	# Penalty for extra columns (smaller penalty)
	if structure.extra_columns.size() > 0:
		score -= 0.1 * min(1.0, float(structure.extra_columns.size()) / 3.0)
	
	return clamp(score, 0.0, 1.0)

## Calculate completeness score (30% weight)
static func _calculate_completeness_score(structure: Dictionary, _expected: Array, actual: Array, required_columns: Array[String]) -> float:
	var score = 1.0
	
	# Penalty for missing required columns
	if required_columns.size() > 0:
		var missing_ratio = float(structure.missing_columns.size()) / float(required_columns.size())
		score -= missing_ratio * 0.5
	
	# Check for null values in required fields
	if actual.size() > 0 and required_columns.size() > 0:
		var null_count = 0
		var total_required = actual.size() * required_columns.size()
		for row in actual:
			for col in required_columns:
				if row.has(col) and row[col] == null:
					null_count += 1
		if total_required > 0:
			var null_ratio = float(null_count) / float(total_required)
			score -= null_ratio * 0.3
	
	return clamp(score, 0.0, 1.0)
