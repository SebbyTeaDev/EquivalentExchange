extends RefCounted
class_name Rune

## Represents a transformation rune (function) in the ETL system

enum RuneType {
	EXTRACT,    # Extract data from source
	FILTER,     # Filter rows
	SORT,       # Sort data
	SELECT,     # Select columns
	AGGREGATE,  # Aggregate functions (SUM, COUNT, etc.)
	JOIN,       # Join tables
	TRANSFORM,  # Transform data
	LOAD        # Load to destination
}

enum AggregateFunction {
	SUM,
	COUNT,
	AVG,
	MIN,
	MAX,
	GROUP_BY
}

var rune_id: int
var rune_type: RuneType
var name: String
var description: String

# Parameters (type-dependent)
var parameters: Dictionary = {}

func _init(id: int, type: RuneType, rune_name: String, rune_description: String = ""):
	rune_id = id
	rune_type = type
	name = rune_name
	description = rune_description

## Create an Extract rune
static func create_extract(source_table: String) -> Rune:
	var rune = Rune.new(0, RuneType.EXTRACT, "Extract: %s" % source_table)
	rune.parameters = {"source_table": source_table}
	return rune

## Create a Filter rune
static func create_filter(column: String, operator: String, value: Variant) -> Rune:
	var rune = Rune.new(0, RuneType.FILTER, "Filter: %s %s %s" % [column, operator, str(value)])
	rune.parameters = {"column": column, "operator": operator, "value": value}
	return rune

## Create a Sort rune
static func create_sort(column: String, ascending: bool = true) -> Rune:
	var rune = Rune.new(0, RuneType.SORT, "Sort: %s %s" % [column, "ASC" if ascending else "DESC"])
	rune.parameters = {"column": column, "ascending": ascending}
	return rune

## Create a Select rune
static func create_select(columns: Array[String]) -> Rune:
	var rune = Rune.new(0, RuneType.SELECT, "Select: %s" % ", ".join(columns))
	rune.parameters = {"columns": columns}
	return rune

## Create an Aggregate rune
static func create_aggregate(function: AggregateFunction, column: String, group_by: Array[String] = []) -> Rune:
	var func_name = AggregateFunction.keys()[function]
	var rune = Rune.new(0, RuneType.AGGREGATE, "%s(%s)" % [func_name, column])
	rune.parameters = {"function": function, "column": column, "group_by": group_by}
	return rune

## Create a Join rune
static func create_join(left_table: String, right_table: String, join_column: String, join_type: String = "inner") -> Rune:
	var rune = Rune.new(0, RuneType.JOIN, "Join: %s + %s" % [left_table, right_table])
	rune.parameters = {"left_table": left_table, "right_table": right_table, "join_column": join_column, "join_type": join_type}
	return rune

## Create a Transform rune
static func create_transform(transform_function: Callable) -> Rune:
	var rune = Rune.new(0, RuneType.TRANSFORM, "Transform")
	rune.parameters = {"function": transform_function}
	return rune

## Create a Load rune
static func create_load(destination: String) -> Rune:
	var rune = Rune.new(0, RuneType.LOAD, "Load: %s" % destination)
	rune.parameters = {"destination": destination}
	return rune

## Get rune type as string
func get_type_string() -> String:
	return RuneType.keys()[rune_type]

