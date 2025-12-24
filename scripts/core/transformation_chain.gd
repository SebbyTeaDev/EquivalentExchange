extends RefCounted
class_name TransformationChain

## Represents a chain of runes for ETL transformation

var runes: Array[Rune] = []
var step_count: int = 0

func _init():
	pass

## Add a rune to the chain
func add_rune(rune: Rune) -> void:
	runes.append(rune)
	step_count += 1

## Get all runes
func get_runes() -> Array[Rune]:
	return runes.duplicate()

## Get step count
func get_step_count() -> int:
	return step_count

## Clear the chain
func clear() -> void:
	runes.clear()
	step_count = 0

## Validate chain structure
func validate() -> Dictionary:
	var errors: Array[String] = []
	var warnings: Array[String] = []
	
	if runes.is_empty():
		errors.append("Chain is empty")
		return {"valid": false, "errors": errors, "warnings": warnings}
	
	# Check that chain starts with Extract
	if runes[0].rune_type != Rune.RuneType.EXTRACT:
		errors.append("Chain must start with an Extract rune")
	
	# Check that chain ends with Load (optional for now)
	var last_rune = runes[runes.size() - 1]
	if last_rune.rune_type != Rune.RuneType.LOAD:
		warnings.append("Chain should end with a Load rune")
	
	# Check for logical flow
	for i in range(runes.size() - 1):
		var current = runes[i]
		var next = runes[i + 1]
		
		# Extract should be followed by transform operations
		if current.rune_type == Rune.RuneType.EXTRACT:
			if next.rune_type == Rune.RuneType.LOAD:
				warnings.append("Extract directly to Load (no transformation)")
		
		# Load should be last
		if current.rune_type == Rune.RuneType.LOAD:
			errors.append("Load rune should be the last rune in chain")
	
	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"warnings": warnings
	}

## Get chain description
func get_description() -> String:
	var desc = "Transformation Chain (%d steps):\n" % step_count
	for i in range(runes.size()):
		desc += "  %d. %s\n" % [i + 1, runes[i].name]
	return desc

