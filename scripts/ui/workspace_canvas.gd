extends Control
class_name WorkspaceCanvas

## Interactive workspace for placing and connecting runes with pan/zoom

signal chain_updated()
signal flow_updated()

@onready var connection_layer: Control = $ConnectionLayer
@onready var rune_container: Control = $RuneContainer

var placed_cards: Dictionary = {}  # node_id -> RuneCard
var selected_card: RuneCard = null
var connection_lines: Array[Line2D] = []
var transformation_chain: TransformationChain = null
var flow: Flow = null

# Pan/Zoom settings
var camera_offset: Vector2 = Vector2.ZERO
var zoom_level: float = 1.0
var is_panning: bool = false
var pan_start: Vector2 = Vector2.ZERO
var pan_button: int = MOUSE_BUTTON_MIDDLE  # Middle mouse for panning

# Grid settings
const GRID_SIZE = 40
const SNAP_DISTANCE = 20
const MIN_ZOOM: float = 0.5
const MAX_ZOOM: float = 2.0
const ZOOM_SPEED: float = 0.1

# Colors
const COLOR_CONNECTION = Color("#6B46C1")
const COLOR_CONNECTION_ACTIVE = Color("#F59E0B")
const COLOR_GRID = Color("#A0826D", 0.2)

func _ready() -> void:
	# Create connection layer if it doesn't exist
	if not connection_layer:
		connection_layer = Control.new()
		connection_layer.name = "ConnectionLayer"
		connection_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(connection_layer)
		move_child(connection_layer, 0)
	
	# Create rune container if it doesn't exist
	if not rune_container:
		rune_container = Control.new()
		rune_container.name = "RuneContainer"
		rune_container.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Let events pass through to cards
		add_child(rune_container)
	
	# Set up workspace - need to handle pan/zoom but allow card interactions
	mouse_filter = Control.MOUSE_FILTER_STOP  # Need to handle pan/zoom
	transformation_chain = TransformationChain.new()
	flow = Flow.new("flow_1", "Transformation Flow")
	
	# Enable drawing
	queue_redraw()

func set_transformation_chain(chain: TransformationChain) -> void:
	transformation_chain = chain
	_rebuild_from_chain()

func get_transformation_chain() -> TransformationChain:
	return transformation_chain

func add_rune_card(rune: Rune, card_position: Vector2) -> RuneCard:
	# Create flow node
	var node_id = "node_%d" % Time.get_ticks_msec()
	var node_type = _rune_type_to_string(rune.rune_type)
	var flow_node = FlowNode.new(node_id, node_type, card_position)
	flow_node.parameters = rune.parameters.duplicate()
	flow_node.name = rune.name
	flow.add_node(flow_node)
	
	# Load rune card scene
	var card_scene = load("res://scenes/ui/RuneCard.tscn")
	if not card_scene:
		push_error("Failed to load RuneCard scene")
		return null
	
	var card = card_scene.instantiate() as RuneCard
	if not card:
		return null
	
	# Set up card with node ID
	card.set_rune(rune)
	card.set_node_id(node_id)
	# Position in container space (without camera offset/zoom applied to position)
	card.position = _snap_to_grid(card_position)
	card.set_placed(true)
	
	# Make sure card can receive mouse events
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# Connect signals
	card.card_selected.connect(_on_card_selected)
	card.card_dragged.connect(_on_card_dragged)
	card.card_dropped.connect(_on_card_dropped)
	card.mouse_entered.connect(_on_card_mouse_entered)
	card.mouse_exited.connect(_on_card_mouse_exited)
	
	# Add to container with transform
	rune_container.add_child(card)
	placed_cards[node_id] = card
	
	# Connect delete signal
	card.tree_exiting.connect(func(): _on_card_deleted(card))
	
	# Update chain
	transformation_chain.add_rune(rune)
	
	# Update connections
	_update_connections()
	chain_updated.emit()
	flow_updated.emit()
	
	# Animate card appearance
	var tween = create_tween()
	card.scale = Vector2(0.5, 0.5)
	tween.tween_property(card, "scale", Vector2(1.0, 1.0), 0.2)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	
	_update_canvas_transform()
	
	return card

func _rune_type_to_string(rune_type: Rune.RuneType) -> String:
	match rune_type:
		Rune.RuneType.EXTRACT: return "extract"
		Rune.RuneType.FILTER: return "filter"
		Rune.RuneType.SORT: return "sort"
		Rune.RuneType.SELECT: return "select"
		Rune.RuneType.AGGREGATE: return "aggregate"
		Rune.RuneType.JOIN: return "join"
		Rune.RuneType.TRANSFORM: return "transform"
		Rune.RuneType.LOAD: return "load"
		_: return "unknown"

func _on_card_deleted(card: RuneCard) -> void:
	var node_id = card.get_node_id() if card.has_method("get_node_id") else ""
	if node_id != "" and placed_cards.has(node_id):
		placed_cards.erase(node_id)
		flow.remove_node(node_id)
		
		# Rebuild chain from remaining cards
		_rebuild_chain_from_cards()
		_update_connections()
		chain_updated.emit()
		flow_updated.emit()

func remove_rune_card(card: RuneCard) -> void:
	if card in placed_cards:
		# Animate removal
		var tween = create_tween()
		tween.tween_property(card, "scale", Vector2(0.0, 0.0), 0.15)
		tween.tween_property(card, "modulate:a", 0.0, 0.15)
		tween.tween_callback(card.queue_free)
		
		placed_cards.erase(card)
		
		# Rebuild chain from remaining cards
		_rebuild_chain_from_cards()
		_update_connections()
		chain_updated.emit()

func _rebuild_from_chain() -> void:
	# Clear existing cards
	for node_id in placed_cards:
		placed_cards[node_id].queue_free()
	placed_cards.clear()
	_clear_connections()
	flow = Flow.new("flow_1", "Transformation Flow")
	
	# Rebuild from chain
	if not transformation_chain:
		return
	
	var runes = transformation_chain.get_runes()
	var start_pos = Vector2(50, 100)
	var spacing = Vector2(200, 0)
	
	for i in range(runes.size()):
		var rune = runes[i]
		var pos = start_pos + spacing * i
		add_rune_card(rune, pos)

func _rebuild_chain_from_cards() -> void:
	transformation_chain.clear()
	
	# Sort cards by x position (left to right)
	var sorted_cards: Array[RuneCard] = []
	for node_id in placed_cards:
		sorted_cards.append(placed_cards[node_id])
	sorted_cards.sort_custom(func(a, b): return a.position.x < b.position.x)
	
	# Add runes in order and update connections
	var prev_node_id: String = ""
	for card in sorted_cards:
		if card.rune:
			transformation_chain.add_rune(card.rune)
			
			# Update flow connections
			var node_id = card.get_node_id() if card.has_method("get_node_id") else ""
			if node_id != "" and prev_node_id != "":
				flow.connect_nodes(prev_node_id, node_id)
			prev_node_id = node_id

func _update_connections() -> void:
	_clear_connections()
	
	# Draw connections based on flow structure
	for node_id in placed_cards:
		var card = placed_cards[node_id]
		var flow_node = flow.get_node(node_id)
		
		if not flow_node:
			# Fallback: draw connections based on position (left to right)
			continue
		
		# Get card center in container space
		var from_pos = card.position + card.size / 2
		
		# Draw connections based on flow structure
		if flow_node.connections.has("main"):
			for output_array in flow_node.connections.main:
				for conn in output_array:
					var to_node_id = conn.get("node", "")
					if placed_cards.has(to_node_id):
						var to_card = placed_cards[to_node_id]
						var to_pos = to_card.position + to_card.size / 2
						
						# Create connection line
						var line = Line2D.new()
						line.add_point(from_pos)
						line.add_point(to_pos)
						line.width = 3.0
						line.default_color = COLOR_CONNECTION if selected_card != card else COLOR_CONNECTION_ACTIVE
						line.z_index = -1
						
						connection_layer.add_child(line)
						connection_lines.append(line)
		else:
			# Fallback: connect to next card by position (for backwards compatibility)
			var sorted_cards: Array[RuneCard] = []
			for nid in placed_cards:
				sorted_cards.append(placed_cards[nid])
			sorted_cards.sort_custom(func(a, b): return a.position.x < b.position.x)
			
			var card_index = sorted_cards.find(card)
			if card_index >= 0 and card_index < sorted_cards.size() - 1:
				var to_card = sorted_cards[card_index + 1]
				var to_pos = to_card.position + to_card.size / 2
				
				var line = Line2D.new()
				line.add_point(from_pos)
				line.add_point(to_pos)
				line.width = 3.0
				line.default_color = COLOR_CONNECTION
				line.z_index = -1
				
				connection_layer.add_child(line)
				connection_lines.append(line)

func _clear_connections() -> void:
	for line in connection_lines:
		line.queue_free()
	connection_lines.clear()

func _snap_to_grid(pos: Vector2) -> Vector2:
	return Vector2(
		round(pos.x / GRID_SIZE) * GRID_SIZE,
		round(pos.y / GRID_SIZE) * GRID_SIZE
	)

func _on_card_selected(card: RuneCard) -> void:
	# Deselect previous
	if selected_card and selected_card != card:
		selected_card.set_selected(false)
	
	selected_card = card
	_update_connections()

func _on_card_dragged(_card: RuneCard, _card_position: Vector2) -> void:
	# Update connections while dragging
	_update_connections()
	queue_redraw()  # Redraw grid snap hint

func _on_card_dropped(card: RuneCard, card_position: Vector2) -> void:
	# Snap to grid
	if card:
		var node_id = card.get_node_id() if card.has_method("get_node_id") else ""
		card.position = _snap_to_grid(card_position)
		
		# Update flow node position
		if node_id != "":
			var flow_node = flow.get_node(node_id)
			if flow_node:
				flow_node.position = card.position
	
	# Update chain order
	_rebuild_chain_from_cards()
	_update_connections()
	chain_updated.emit()
	flow_updated.emit()

func _on_card_mouse_entered() -> void:
	# Highlight connections on hover
	_update_connections()

func _on_card_mouse_exited() -> void:
	_update_connections()
	queue_redraw()

func _draw() -> void:
	# Draw grid with pan/zoom
	if Engine.is_editor_hint():
		return
	
	var grid_color = COLOR_GRID
	var viewport_size = size
	var scaled_grid = GRID_SIZE * zoom_level
	
	# Calculate grid start position accounting for pan
	var grid_start_x = fmod(-camera_offset.x, scaled_grid)
	var grid_start_y = fmod(-camera_offset.y, scaled_grid)
	
	# Draw vertical lines
	for x in range(int(grid_start_x), int(viewport_size.x), int(scaled_grid)):
		draw_line(Vector2(x, 0), Vector2(x, viewport_size.y), grid_color, 1.0)
	
	# Draw horizontal lines
	for y in range(int(grid_start_y), int(viewport_size.y), int(scaled_grid)):
		draw_line(Vector2(0, y), Vector2(viewport_size.x, y), grid_color, 1.0)

func _gui_input(event: InputEvent) -> void:
	# Don't handle pan if a card is being dragged
	if event is InputEventMouseButton:
		if event.button_index == pan_button:
			if event.pressed:
				# Check if clicking on a card
				var clicked_card = _get_card_at_position(event.position)
				if not clicked_card:
					is_panning = true
					pan_start = event.position
			else:
				is_panning = false
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			# Zoom in
			_zoom_at_position(event.position, 1.0 + ZOOM_SPEED)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			# Zoom out
			_zoom_at_position(event.position, 1.0 - ZOOM_SPEED)
	
	# Handle panning
	elif event is InputEventMouseMotion and is_panning:
		var delta = event.position - pan_start
		camera_offset += delta
		pan_start = event.position
		_update_canvas_transform()
		queue_redraw()

func _get_card_at_position(pos: Vector2) -> RuneCard:
	# Convert screen position to container space
	var container_pos = (pos - camera_offset) / zoom_level
	for node_id in placed_cards:
		var card = placed_cards[node_id]
		var card_rect = Rect2(card.position, card.size)
		if card_rect.has_point(container_pos):
			return card
	return null

func _zoom_at_position(zoom_point: Vector2, zoom_factor: float) -> void:
	var old_zoom = zoom_level
	zoom_level = clamp(zoom_level * zoom_factor, MIN_ZOOM, MAX_ZOOM)
	
	# Adjust camera offset to zoom towards mouse position
	var mouse_world_pos = (zoom_point - camera_offset) / old_zoom
	camera_offset = zoom_point - mouse_world_pos * zoom_level
	
	_update_canvas_transform()
	queue_redraw()

func _update_canvas_transform() -> void:
	# Apply pan and zoom to rune container
	if rune_container:
		rune_container.position = camera_offset
		rune_container.scale = Vector2(zoom_level, zoom_level)
	
	# Update connection layer
	if connection_layer:
		connection_layer.position = camera_offset
		connection_layer.scale = Vector2(zoom_level, zoom_level)
	
	# Update connections
	_update_connections()

func clear_workspace() -> void:
	for node_id in placed_cards:
		placed_cards[node_id].queue_free()
	placed_cards.clear()
	_clear_connections()
	transformation_chain.clear()
	flow = Flow.new("flow_1", "Transformation Flow")
	chain_updated.emit()
	flow_updated.emit()

## Save flow to JSON
func save_flow() -> String:
	return flow.to_json()

## Load flow from JSON
func load_flow(json_string: String) -> void:
	clear_workspace()
	flow = Flow.from_json(json_string)
	
	if not flow:
		return
	
	# Rebuild cards from flow nodes without creating new flow nodes
	for flow_node in flow.nodes:
		var rune = _flow_node_to_rune(flow_node)
		if rune:
			# Load rune card scene
			var card_scene = load("res://scenes/ui/RuneCard.tscn")
			if not card_scene:
				continue
			
			var card = card_scene.instantiate() as RuneCard
			if not card:
				continue
			
			# Set up card with node ID
			card.set_rune(rune)
			card.set_node_id(flow_node.node_id)
			card.position = _snap_to_grid(flow_node.position - camera_offset) / zoom_level
			card.set_placed(true)
			
			# Connect signals
			card.card_selected.connect(_on_card_selected)
			card.card_dragged.connect(_on_card_dragged)
			card.card_dropped.connect(_on_card_dropped)
			card.mouse_entered.connect(_on_card_mouse_entered)
			card.mouse_exited.connect(_on_card_mouse_exited)
			
			# Add to container
			rune_container.add_child(card)
			placed_cards[flow_node.node_id] = card
			
			# Connect delete signal
			card.tree_exiting.connect(func(): _on_card_deleted(card))
			
			# Update chain
			transformation_chain.add_rune(rune)
			
			# Animate card appearance
			var tween = create_tween()
			card.scale = Vector2(0.5, 0.5)
			tween.tween_property(card, "scale", Vector2(1.0, 1.0), 0.2)
			tween.set_ease(Tween.EASE_OUT)
			tween.set_trans(Tween.TRANS_BACK)
	
	# Update connections and transform
	_update_canvas_transform()

func _flow_node_to_rune(node: FlowNode) -> Rune:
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
