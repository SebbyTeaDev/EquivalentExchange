extends RefCounted
class_name Flow

## Represents a complete flow (similar to N8N workflow)
## Contains nodes and their connections

var flow_id: String
var name: String = ""
var nodes: Array[FlowNode] = []
var metadata: Dictionary = {}

func _init(id: String = "", flow_name: String = ""):
	flow_id = id
	name = flow_name
	nodes = []
	metadata = {}

## Add a node to the flow
func add_node(node: FlowNode) -> void:
	nodes.append(node)

## Get node by ID
func get_node(node_id: String) -> FlowNode:
	for node in nodes:
		if node.node_id == node_id:
			return node
	return null

## Remove node by ID
func remove_node(node_id: String) -> void:
	var node = get_node(node_id)
	if node:
		nodes.erase(node)
		# Remove connections to this node
		for n in nodes:
			for output_type in n.connections:
				var outputs = n.connections[output_type]
				for output_array in outputs:
					output_array = output_array.filter(func(conn): return conn.get("node", "") != node_id)

## Connect two nodes
func connect_nodes(from_id: String, to_id: String, output_type: String = "main", output_index: int = 0, input_index: int = 0) -> void:
	var from_node = get_node(from_id)
	var to_node = get_node(to_id)
	
	if not from_node or not to_node:
		return
	
	if not from_node.connections.has(output_type):
		from_node.connections[output_type] = []
	
	# Ensure we have enough output arrays
	while from_node.connections[output_type].size() <= output_index:
		from_node.connections[output_type].append([])
	
	# Add connection
	var connection = {
		"node": to_id,
		"type": "main",
		"index": input_index
	}
	from_node.connections[output_type][output_index].append(connection)

## Convert to JSON (N8N-like format)
func to_json() -> String:
	var flow_data = {
		"name": name,
		"nodes": [],
		"connections": {}
	}
	
	# Add all nodes
	for node in nodes:
		flow_data.nodes.append(node.to_dict())
	
	# Build connections object
	for node in nodes:
		if not node.connections.is_empty():
			flow_data.connections[node.node_id] = node.connections
	
	return JSON.stringify(flow_data)

## Load from JSON
static func from_json(json_string: String) -> Flow:
	var json = JSON.new()
	var error = json.parse(json_string)
	if error != OK:
		push_error("Failed to parse flow JSON: %s" % json.get_error_message())
		return null
	
	var data = json.data
	var flow = Flow.new(data.get("id", ""), data.get("name", ""))
	
	# Load nodes
	if data.has("nodes"):
		for node_data in data.nodes:
			var node = FlowNode.from_dict(node_data)
			flow.add_node(node)
	
	# Connections are already in node data, so they're loaded automatically
	
	return flow

## Convert flow to transformation chain (for execution)
func to_transformation_chain() -> TransformationChain:
	var chain = TransformationChain.new()
	
	# Find start nodes (nodes with no incoming connections)
	var start_nodes: Array[FlowNode] = []
	for node in nodes:
		var has_incoming = false
		for other_node in nodes:
			if other_node.connections.has("main"):
				for output_array in other_node.connections.main:
					for conn in output_array:
						if conn.get("node", "") == node.node_id:
							has_incoming = true
							break
		if not has_incoming:
			start_nodes.append(node)
	
	# Build chain by following connections (simple linear traversal for now)
	# In full implementation, would handle branching/merging
	if start_nodes.size() > 0:
		var current_node = start_nodes[0]
		var visited: Array[String] = []
		
		while current_node and not current_node.node_id in visited:
			visited.append(current_node.node_id)
			
			# Convert node to rune
			var rune = _node_to_rune(current_node)
			if rune:
				chain.add_rune(rune)
			
			# Find next node
			var next_node: FlowNode = null
			if current_node.connections.has("main") and current_node.connections.main.size() > 0:
				var first_output = current_node.connections.main[0]
				if first_output.size() > 0:
					var next_id = first_output[0].get("node", "")
					next_node = get_node(next_id)
			
			current_node = next_node
	
	return chain

## Convert a flow node to a rune
func _node_to_rune(node: FlowNode) -> Rune:
	match node.type:
		"extract":
			return Rune.create_extract(node.parameters.get("source_table", ""))
		"filter":
			return Rune.create_filter(
				node.parameters.get("column", ""),
				node.parameters.get("operator", "=="),
				node.parameters.get("value", "")
			)
		"sort":
			return Rune.create_sort(
				node.parameters.get("column", ""),
				node.parameters.get("ascending", true)
			)
		"select":
			return Rune.create_select(node.parameters.get("columns", []))
		"join":
			return Rune.create_join(
				node.parameters.get("left_table", ""),
				node.parameters.get("right_table", ""),
				node.parameters.get("join_column", ""),
				node.parameters.get("join_type", "inner")
			)
		"load":
			return Rune.create_load(node.parameters.get("destination", "result"))
		_:
			return null

