extends RefCounted
class_name DatabaseTable

## Represents a database table with rows and columns
## Stores data in-memory as an array of dictionaries

var table_name: String
var columns: Dictionary = {}  # column_name -> ColumnInfo
var rows: Array = []  # Array of Dictionary (row data)
var primary_key: String = ""

## Column information structure
class ColumnInfo:
	var name: String
	var type: String  # "INTEGER", "VARCHAR", "DECIMAL", "DATE", "TEXT", "BOOLEAN"
	var max_length: int = -1  # For VARCHAR, -1 means unlimited
	var nullable: bool = true
	var default_value: Variant = null
	
	func _init(col_name: String, col_type: String, nullable_val: bool = true, max_len: int = -1, default: Variant = null):
		name = col_name
		type = col_type
		nullable = nullable_val
		max_length = max_len
		default_value = default

func _init(name: String):
	table_name = name

## Add a column to the table schema
func add_column(name: String, type: String, nullable: bool = true, max_length: int = -1, default_value: Variant = null) -> void:
	columns[name] = ColumnInfo.new(name, type, nullable, max_length, default_value)

## Set the primary key column
func set_primary_key(column_name: String) -> void:
	if columns.has(column_name):
		primary_key = column_name
	else:
		push_error("Cannot set primary key: column '%s' does not exist" % column_name)

## Insert a new row
func insert_row(data: Dictionary) -> Dictionary:
	var row: Dictionary = {}
	
	# Validate and set each column
	for column_name in columns:
		var col_info: ColumnInfo = columns[column_name]
		
		if data.has(column_name):
			# Validate type and value
			if _validate_value(data[column_name], col_info):
				row[column_name] = data[column_name]
			else:
				push_error("Invalid value for column '%s': %s" % [column_name, data[column_name]])
				return {}
		elif not col_info.nullable and col_info.default_value == null:
			push_error("Required column '%s' is missing and has no default value" % column_name)
			return {}
		else:
			# Use default value or null
			row[column_name] = col_info.default_value if col_info.default_value != null else null
	
	# Check primary key uniqueness
	if primary_key != "" and primary_key in row:
		for existing_row in rows:
			if existing_row[primary_key] == row[primary_key]:
				push_error("Primary key violation: %s = %s already exists" % [primary_key, row[primary_key]])
				return {}
	
	rows.append(row)
	return row

## Validate a value against column type
func _validate_value(value, col_info: ColumnInfo) -> bool:
	if value == null:
		return col_info.nullable
	
	match col_info.type:
		"INTEGER":
			return value is int
		"DECIMAL", "FLOAT":
			return value is float or value is int
		"VARCHAR", "TEXT":
			if not (value is String):
				return false
			if col_info.max_length > 0:
				return value.length() <= col_info.max_length
			return true
		"DATE":
			return value is String  # Simple string dates for now
		"BOOLEAN":
			return value is bool
		_:
			return true  # Unknown type, allow it

## Select rows matching conditions
## conditions: Dictionary of column_name -> value (exact match) or callable for complex conditions
func select_rows(conditions: Dictionary = {}) -> Array:
	if conditions.is_empty():
		return rows.duplicate()
	
	var results: Array = []
	for row in rows:
		var matches: bool = true
		for column_name in conditions:
			if not row.has(column_name):
				matches = false
				break
			
			var condition_value = conditions[column_name]
			if condition_value is Callable:
				# Custom condition function
				if not condition_value.call(row):
					matches = false
					break
			else:
				# Exact match
				if row[column_name] != condition_value:
					matches = false
					break
		
		if matches:
			results.append(row.duplicate())
	
	return results

## Get all rows
func get_all_rows() -> Array:
	return rows.duplicate()

## Get row count
func get_row_count() -> int:
	return rows.size()

## Get schema information
func get_schema() -> Dictionary:
	var schema: Dictionary = {
		"table_name": table_name,
		"columns": {},
		"primary_key": primary_key,
		"row_count": rows.size()
	}
	
	for col_name in columns:
		var col_info: ColumnInfo = columns[col_name]
		schema["columns"][col_name] = {
			"type": col_info.type,
			"nullable": col_info.nullable,
			"max_length": col_info.max_length,
			"default": col_info.default_value
		}
	
	return schema

## Clear all rows
func clear() -> void:
	rows.clear()

## Get a row by primary key
func get_row_by_id(id_value) -> Dictionary:
	if primary_key == "":
		return {}
	
	for row in rows:
		if row.has(primary_key) and row[primary_key] == id_value:
			return row.duplicate()
	
	return {}
