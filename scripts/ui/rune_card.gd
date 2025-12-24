extends Control
class_name RuneCard

## Visual representation of a rune that can be placed in the workspace

signal card_selected(card: RuneCard)
signal card_dragged(card: RuneCard, position: Vector2)
signal card_dropped(card: RuneCard, position: Vector2)

@onready var card_panel: Panel = $CardPanel
@onready var icon_label: Label = $CardPanel/VBox/IconLabel
@onready var name_label: Label = $CardPanel/VBox/NameLabel
@onready var description_label: Label = $CardPanel/VBox/DescriptionLabel
@onready var glow_effect: ColorRect = $GlowEffect

var rune: Rune = null
var node_id: String = ""
var is_dragging: bool = false
var is_selected: bool = false
var is_placed: bool = false
var drag_offset: Vector2 = Vector2.ZERO

# Color palette from design docs
const COLOR_MYSTIC_PURPLE = Color("#6B46C1")
const COLOR_ALCHEMIC_GOLD = Color("#F59E0B")
const COLOR_ESSENCE_BLUE = Color("#3B82F6")
const COLOR_POTION_GREEN = Color("#10B981")
const COLOR_SUCCESS_GREEN = Color("#22C55E")
const COLOR_ERROR_RED = Color("#EF4444")
const COLOR_WARNING_YELLOW = Color("#EAB308")
const COLOR_DEEP_BROWN = Color("#3D2817")
const COLOR_CREAM = Color("#E8D5B7")
const COLOR_BACKGROUND_DARK = Color("#1F2937")
const COLOR_SCHOLAR_BLUE = Color("#1E40AF")
const COLOR_NOBLE_RED = Color("#DC2626")
const COLOR_MERCHANT_GREEN = Color("#059669")
const COLOR_WARM_BROWN = Color("#6B4423")
const COLOR_TAN = Color("#A0826D")

func _ready() -> void:
	# Set up card appearance
	if card_panel:
		card_panel.add_theme_stylebox_override("panel", _create_card_stylebox())
	
	# Set up glow effect with rune-specific color
	var colors = _get_rune_colors()
	if glow_effect:
		glow_effect.color = Color(colors.accent.r, colors.accent.g, colors.accent.b, 0.0)
		glow_effect.visible = false
	
	# Make card interactive
	mouse_filter = Control.MOUSE_FILTER_STOP
	
	# Set initial state
	_update_appearance()
	
	# If rune is already set, update content
	if rune:
		call_deferred("_update_card_content")

func set_rune(new_rune: Rune) -> void:
	rune = new_rune
	if rune:
		# Update content immediately if nodes are ready, otherwise defer
		if is_inside_tree():
			_update_card_content()
		else:
			call_deferred("_update_card_content")
	_update_appearance()

func _create_card_stylebox() -> StyleBoxFlat:
	# Get style based on rune type
	var colors = _get_rune_colors()
	
	var style = StyleBoxFlat.new()
	style.bg_color = colors.background
	style.border_color = colors.border
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	style.shadow_color = Color(0, 0, 0, 0.4)
	style.shadow_size = 6
	style.shadow_offset = Vector2(3, 3)
	return style

func _get_rune_colors() -> Dictionary:
	if not rune:
		return {"background": COLOR_DEEP_BROWN, "border": COLOR_CREAM, "accent": COLOR_MYSTIC_PURPLE}
	
	match rune.rune_type:
		Rune.RuneType.EXTRACT:
			# Blue theme for data extraction
			return {
				"background": Color(COLOR_ESSENCE_BLUE.r * 0.2, COLOR_ESSENCE_BLUE.g * 0.2, COLOR_ESSENCE_BLUE.b * 0.2, 1.0),
				"border": COLOR_ESSENCE_BLUE,
				"accent": COLOR_ESSENCE_BLUE
			}
		Rune.RuneType.FILTER:
			# Purple theme for filtering
			return {
				"background": Color(COLOR_MYSTIC_PURPLE.r * 0.2, COLOR_MYSTIC_PURPLE.g * 0.2, COLOR_MYSTIC_PURPLE.b * 0.2, 1.0),
				"border": COLOR_MYSTIC_PURPLE,
				"accent": COLOR_MYSTIC_PURPLE
			}
		Rune.RuneType.SORT:
			# Gold theme for sorting
			return {
				"background": Color(COLOR_ALCHEMIC_GOLD.r * 0.2, COLOR_ALCHEMIC_GOLD.g * 0.2, COLOR_ALCHEMIC_GOLD.b * 0.2, 1.0),
				"border": COLOR_ALCHEMIC_GOLD,
				"accent": COLOR_ALCHEMIC_GOLD
			}
		Rune.RuneType.SELECT:
			# Green theme for selection
			return {
				"background": Color(COLOR_POTION_GREEN.r * 0.2, COLOR_POTION_GREEN.g * 0.2, COLOR_POTION_GREEN.b * 0.2, 1.0),
				"border": COLOR_POTION_GREEN,
				"accent": COLOR_POTION_GREEN
			}
		Rune.RuneType.AGGREGATE:
			# Red theme for aggregation
			return {
				"background": Color(COLOR_NOBLE_RED.r * 0.2, COLOR_NOBLE_RED.g * 0.2, COLOR_NOBLE_RED.b * 0.2, 1.0),
				"border": COLOR_NOBLE_RED,
				"accent": COLOR_NOBLE_RED
			}
		Rune.RuneType.JOIN:
			# Scholar blue for joining
			return {
				"background": Color(COLOR_SCHOLAR_BLUE.r * 0.2, COLOR_SCHOLAR_BLUE.g * 0.2, COLOR_SCHOLAR_BLUE.b * 0.2, 1.0),
				"border": COLOR_SCHOLAR_BLUE,
				"accent": COLOR_SCHOLAR_BLUE
			}
		Rune.RuneType.TRANSFORM:
			# Yellow theme for transformation
			return {
				"background": Color(COLOR_WARNING_YELLOW.r * 0.2, COLOR_WARNING_YELLOW.g * 0.2, COLOR_WARNING_YELLOW.b * 0.2, 1.0),
				"border": COLOR_WARNING_YELLOW,
				"accent": COLOR_WARNING_YELLOW
			}
		Rune.RuneType.LOAD:
			# Success green for loading
			return {
				"background": Color(COLOR_SUCCESS_GREEN.r * 0.2, COLOR_SUCCESS_GREEN.g * 0.2, COLOR_SUCCESS_GREEN.b * 0.2, 1.0),
				"border": COLOR_SUCCESS_GREEN,
				"accent": COLOR_SUCCESS_GREEN
			}
		_:
			# Default brown theme
			return {
				"background": COLOR_DEEP_BROWN,
				"border": COLOR_CREAM,
				"accent": COLOR_MYSTIC_PURPLE
			}

func _update_card_content() -> void:
	if not rune:
		return
	
	# Set icon (using emoji/symbols for now)
	if icon_label:
		match rune.rune_type:
			Rune.RuneType.EXTRACT:
				icon_label.text = "📥"
			Rune.RuneType.FILTER:
				icon_label.text = "🔍"
			Rune.RuneType.SORT:
				icon_label.text = "⇅"
			Rune.RuneType.SELECT:
				icon_label.text = "✓"
			Rune.RuneType.AGGREGATE:
				icon_label.text = "Σ"
			Rune.RuneType.JOIN:
				icon_label.text = "🔗"
			Rune.RuneType.TRANSFORM:
				icon_label.text = "⚡"
			Rune.RuneType.LOAD:
				icon_label.text = "💾"
			_:
				icon_label.text = "✨"
	
	# Set name with wrapping
	if name_label:
		name_label.text = rune.name
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	# Set description with wrapping
	if description_label:
		var desc = _get_rune_description(self.rune)
		description_label.text = desc
		description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description_label.clip_contents = true
	
	# Update appearance to apply new colors
	_update_appearance()

func _get_rune_description(rune_data: Rune) -> String:
	match rune_data.rune_type:
		Rune.RuneType.EXTRACT:
			return "Extract data from: %s" % rune_data.parameters.get("source_table", rune_data.parameters.get("table_name", "table"))
		Rune.RuneType.FILTER:
			var col = rune_data.parameters.get("column", "")
			var op = rune_data.parameters.get("operator", "")
			var val = rune_data.parameters.get("value", "")
			return "Filter: %s %s %s" % [col, op, str(val)]
		Rune.RuneType.SORT:
			var col = rune_data.parameters.get("column", "")
			var asc = rune_data.parameters.get("ascending", true)
			return "Sort by: %s (%s)" % [col, "↑" if asc else "↓"]
		Rune.RuneType.SELECT:
			var cols = rune_data.parameters.get("columns", [])
			return "Select: %d columns" % cols.size()
		Rune.RuneType.JOIN:
			return "Join tables"
		Rune.RuneType.LOAD:
			return "Load result"
		_:
			return rune_data.name

func _update_appearance() -> void:
	if not card_panel:
		return
	
	# Recreate stylebox with updated colors
	var style = _create_card_stylebox()
	card_panel.add_theme_stylebox_override("panel", style)
	
	var stylebox = style as StyleBoxFlat
	if not stylebox:
		return
	
	var colors = _get_rune_colors()
	
	# Update colors based on state
	if is_selected:
		stylebox.border_color = COLOR_ALCHEMIC_GOLD
		stylebox.border_width_left = 4
		stylebox.border_width_top = 4
		stylebox.border_width_right = 4
		stylebox.border_width_bottom = 4
		stylebox.shadow_size = 8
	elif is_placed:
		stylebox.border_color = colors.border
		stylebox.border_width_left = 3
		stylebox.border_width_top = 3
		stylebox.border_width_right = 3
		stylebox.border_width_bottom = 3
	else:
		stylebox.border_color = colors.border
		stylebox.border_width_left = 2
		stylebox.border_width_top = 2
		stylebox.border_width_right = 2
		stylebox.border_width_bottom = 2
	
	# Update glow with rune-specific color
	if glow_effect:
		var glow_color = colors.accent
		glow_effect.color = Color(glow_color.r, glow_color.g, glow_color.b, glow_effect.color.a)
		
		if is_selected or is_dragging:
			glow_effect.visible = true
			var tween = create_tween()
			tween.tween_property(glow_effect, "color:a", 0.6, 0.2)
		else:
			var tween = create_tween()
			tween.tween_property(glow_effect, "color:a", 0.0, 0.2)
			tween.tween_callback(func(): glow_effect.visible = false)
	
	# Update label colors to match theme
	if name_label:
		name_label.add_theme_color_override("font_color", colors.border)
	if description_label:
		description_label.add_theme_color_override("font_color", colors.border.lightened(0.3))

func set_selected(selected: bool) -> void:
	is_selected = selected
	_update_appearance()
	if selected:
		card_selected.emit(self)

func set_placed(placed: bool) -> void:
	is_placed = placed
	_update_appearance()

func set_node_id(id: String) -> void:
	node_id = id

func get_node_id() -> String:
	return node_id

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_start_drag(event.position)
			else:
				if is_dragging:
					_end_drag(event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			# Right-click to delete
			_request_delete()
	elif event is InputEventMouseMotion:
		if is_dragging:
			_update_drag(event.position)
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_DELETE and is_selected:
			_request_delete()

func _request_delete() -> void:
	# Emit signal for parent to handle deletion
	queue_free()

func _start_drag(mouse_pos: Vector2) -> void:
	is_dragging = true
	drag_offset = mouse_pos
	z_index = 100  # Bring to front
	card_dragged.emit(self, position)
	_update_appearance()

func _update_drag(_mouse_pos: Vector2) -> void:
	if is_dragging:
		# Calculate new position relative to parent
		var parent = get_parent()
		if parent:
			var local_mouse = parent.get_local_mouse_position()
			var new_pos = local_mouse - drag_offset
			position = new_pos
			card_dragged.emit(self, new_pos)

func _end_drag(_mouse_pos: Vector2) -> void:
	if is_dragging:
		is_dragging = false
		z_index = 0
		card_dropped.emit(self, position)
		_update_appearance()

func _on_mouse_entered() -> void:
	if not is_dragging:
		# Hover effect
		var tween = create_tween()
		tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)
		if glow_effect:
			glow_effect.visible = true
			var glow_tween = create_tween()
			glow_tween.tween_property(glow_effect, "color:a", 0.3, 0.1)

func _on_mouse_exited() -> void:
	if not is_dragging and not is_selected:
		# Return to normal
		var tween = create_tween()
		tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)
		if glow_effect:
			var glow_tween = create_tween()
			glow_tween.tween_property(glow_effect, "color:a", 0.0, 0.1)
			glow_tween.tween_callback(func(): glow_effect.visible = false)
