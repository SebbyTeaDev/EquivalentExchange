extends RefCounted
class_name FlowNode

## Represents a node in a flow (similar to N8N)
## Each node has an ID, type, position, and connections

var node_id: String
var type: String  # "extract", "filter", "sort", etc.
var position: Vector2
var parameters: Dictionary = {}
var name: String = ""
var connections: Dictionary = {}  # {"main": [[{"node": "node2", "type": "main", "index": 0}]]}

func _init(id: String = "", node_type: String = "", pos: Vector2 = Vector2.ZERO):
	node_id = id
	type = node_type
	position = pos
	connections = {}

func to_dict() -> Dictionary:
	return {
		"id": node_id,
		"type": type,
		"position": [position.x, position.y],
		"parameters": parameters,
		"name": name,
		"connections": connections
	}

static func from_dict(data: Dictionary) -> FlowNode:
	var node = FlowNode.new(
		data.get("id", ""),
		data.get("type", ""),
		Vector2(data.get("position", [0, 0])[0], data.get("position", [0, 0])[1])
	)
	node.parameters = data.get("parameters", {})
	node.name = data.get("name", "")
	node.connections = data.get("connections", {})
	return node

