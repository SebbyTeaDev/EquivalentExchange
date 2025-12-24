extends RefCounted
class_name Database

## In-memory database manager
## Handles multiple tables and basic query operations

var tables: Dictionary = {}  # table_name -> DatabaseTable

## Create a new table
func create_table(table_name: String) -> DatabaseTable:
	if tables.has(table_name):
		push_warning("Table '%s' already exists, returning existing table" % table_name)
		return tables[table_name]
	
	var table = DatabaseTable.new(table_name)
	tables[table_name] = table
	return table

## Get a table by name
func get_table(table_name: String) -> DatabaseTable:
	if tables.has(table_name):
		return tables[table_name]
	push_error("Table '%s' does not exist" % table_name)
	return null

## Check if a table exists
func has_table(table_name: String) -> bool:
	return tables.has(table_name)

## Get all table names
func get_table_names() -> Array:
	return tables.keys()

## Execute a simple query (SELECT with WHERE conditions)
## Returns array of matching rows
func query(table_name: String, conditions: Dictionary = {}) -> Array:
	var table = get_table(table_name)
	if table == null:
		return []
	
	return table.select_rows(conditions)

## Join two tables (simple inner join)
## Returns array of combined row dictionaries
func join(table1_name: String, table2_name: String, join_column: String) -> Array:
	var table1 = get_table(table1_name)
	var table2 = get_table(table2_name)
	
	if table1 == null or table2 == null:
		return []
	
	var results: Array = []
	var rows1 = table1.get_all_rows()
	var rows2 = table2.get_all_rows()
	
	for row1 in rows1:
		if not row1.has(join_column):
			continue
		
		for row2 in rows2:
			if row2.has(join_column) and row2[join_column] == row1[join_column]:
				# Combine rows
				var combined = row1.duplicate()
				# Add table2 columns with prefix to avoid conflicts
				for key in row2:
					if key != join_column:
						combined[table2_name + "_" + key] = row2[key]
					else:
						combined[key] = row2[key]
				results.append(combined)
	
	return results

## Get schema information for all tables
func get_schema() -> Dictionary:
	var schema: Dictionary = {}
	for table_name in tables:
		schema[table_name] = tables[table_name].get_schema()
	return schema

## Clear all tables
func clear_all() -> void:
	for table in tables.values():
		table.clear()

## Get database statistics
func get_stats() -> Dictionary:
	var stats: Dictionary = {
		"table_count": tables.size(),
		"tables": {}
	}
	
	for table_name in tables:
		var table = tables[table_name]
		stats["tables"][table_name] = {
			"row_count": table.get_row_count(),
			"column_count": table.columns.size()
		}
	
	return stats

