extends Control
class_name AlchemyCornerUI

## Alchemy Corner UI - Build transformation flows with runes

@onready var menu_toggle: Button = $VBox/Header/MenuToggle
@onready var back_button: Button = $VBox/Header/BackButton
@onready var content_split: HSplitContainer = $VBox/Content
@onready var workspace: WorkspaceCanvas = $VBox/Content/Workspace
@onready var sidebar: VBoxContainer = $VBox/Content/Sidebar
@onready var sidebar_toggle: Button = $VBox/Content/Workspace/SidebarToggle
@onready var collapse_button: Button = $VBox/Content/Sidebar/SidebarHeader/CollapseButton
@onready var rune_palette: ItemList = $VBox/Content/Sidebar/RunePalette
@onready var preview_panel: RichTextLabel = $VBox/Content/Sidebar/PreviewPanel
@onready var execute_button: Button = $VBox/Footer/ExecuteButton
@onready var clear_button: Button = $VBox/Footer/ClearButton
@onready var save_button: Button = $VBox/Footer/SaveButton
@onready var load_button: Button = $VBox/Footer/LoadButton

var game_controller: Node = null
var current_chain: TransformationChain = null
var etl_engine: ETLEngine = null
var selected_request: Request = null
var available_runes: Array[Rune] = []
var sidebar_collapsed: bool = false
var sidebar_width_when_visible: int = 300

func _ready() -> void:
	await get_tree().process_frame
	if menu_toggle:
		menu_toggle.pressed.connect(_toggle_sidebar)
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	if execute_button:
		execute_button.pressed.connect(_on_execute_pressed)
	if clear_button:
		clear_button.pressed.connect(_on_clear_pressed)
	if save_button:
		save_button.pressed.connect(_on_save_pressed)
	if load_button:
		load_button.pressed.connect(_on_load_pressed)
	if workspace:
		workspace.flow_updated.connect(_on_flow_updated)
	if rune_palette:
		rune_palette.item_selected.connect(_on_rune_selected)
	if workspace:
		workspace.chain_updated.connect(_on_chain_updated)
	if sidebar_toggle:
		sidebar_toggle.pressed.connect(_toggle_sidebar)
		sidebar_toggle.mouse_filter = Control.MOUSE_FILTER_STOP  # Make sure it's clickable
	if collapse_button:
		collapse_button.pressed.connect(_toggle_sidebar)
	visible = false
	
	# Initialize rune palette
	_load_rune_palette()
	
	# Set up workspace background
	_setup_workspace_style()
	
	# Initialize sidebar state
	call_deferred("_update_sidebar_visibility")

func set_game_controller(controller: Node, engine: ETLEngine) -> void:
	game_controller = controller
	etl_engine = engine
	current_chain = TransformationChain.new()
	if workspace:
		workspace.set_transformation_chain(current_chain)

func set_request(request: Request) -> void:
	selected_request = request
	if request:
		_build_solution_for_request()
		_update_preview()
	else:
		current_chain.clear()
		_update_preview()

func _setup_workspace_style() -> void:
	if not workspace:
		return
	
	# Set workspace background color (warm brown from design docs)
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#A0826D", 0.3)  # Semi-transparent to show grid
	style.border_color = Color("#6B4423")
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	workspace.add_theme_stylebox_override("panel", style)

func _load_rune_palette() -> void:
	if not rune_palette:
		return
	rune_palette.clear()
	available_runes.clear()
	
	# Create available runes
	var extract_rune = Rune.create_extract("ingredients")
	var filter_rune = Rune.create_filter("rarity", "==", "Common")
	var sort_rune = Rune.create_sort("name", true)
	var select_rune = Rune.create_select(["name", "cost"])
	var join_rune = Rune.create_join("ingredients", "inventory", "id", "ingredient_id")
	
	available_runes = [extract_rune, filter_rune, sort_rune, select_rune, join_rune]
	
	# Add to palette
	rune_palette.add_item("📥 Extract - Get data from table")
	rune_palette.add_item("🔍 Filter - Filter rows by condition")
	rune_palette.add_item("⇅ Sort - Sort data")
	rune_palette.add_item("✓ Select - Choose columns")
	rune_palette.add_item("🔗 Join - Combine tables")

func _build_solution_for_request() -> void:
	if not selected_request:
		return
	
	# Auto-build the solution based on request and place visually
	current_chain.clear()
	if workspace:
		workspace.clear_workspace()
	
	var runes_to_place: Array[Rune] = []
	
	if selected_request.source_tables.size() > 0:
		var extract_rune = Rune.create_extract(selected_request.source_tables[0])
		runes_to_place.append(extract_rune)
	
	# Add filters
	for column in selected_request.filter_conditions:
		var value = selected_request.filter_conditions[column]
		var filter_rune = Rune.create_filter(column, "==", value)
		runes_to_place.append(filter_rune)
	
	# Add sort
	if selected_request.sort_requirements.size() > 0:
		var sort_col = selected_request.sort_requirements.get("column", "")
		var ascending = selected_request.sort_requirements.get("ascending", true)
		if sort_col != "":
			var sort_rune = Rune.create_sort(sort_col, ascending)
			runes_to_place.append(sort_rune)
	
	# Add select
	if selected_request.required_columns.size() > 0:
		var select_rune = Rune.create_select(selected_request.required_columns)
		runes_to_place.append(select_rune)
	
	# Add load
	var load_rune = Rune.create_load("result")
	runes_to_place.append(load_rune)
	
	# Place runes visually
	var start_pos = Vector2(50, 100)
	var spacing = Vector2(200, 0)
	
	for i in range(runes_to_place.size()):
		var rune = runes_to_place[i]
		var pos = start_pos + spacing * i
		if workspace:
			workspace.add_rune_card(rune, pos)
		current_chain.add_rune(rune)
	
	_update_preview()

func _update_preview() -> void:
	if not preview_panel:
		return
	if not current_chain:
		preview_panel.text = "No transformation chain"
		return
	
	var preview_text = "[b]Transformation Chain:[/b]\n\n"
	var runes = current_chain.get_runes()
	for i in range(runes.size()):
		preview_text += "%d. %s\n" % [i + 1, runes[i].name]
	
	preview_text += "\n[b]Steps:[/b] %d\n" % current_chain.get_step_count()
	
	# Validate
	var validation = current_chain.validate()
	if validation.valid:
		preview_text += "[color=green]✓ Valid[/color]"
	else:
		preview_text += "[color=red]✗ Invalid:[/color]\n"
		for error in validation.errors:
			preview_text += "  • %s\n" % error
	
	preview_panel.text = preview_text

func _on_rune_selected(index: int) -> void:
	# Add selected rune to workspace
	if index < 0 or index >= available_runes.size():
		return
	
	var rune = available_runes[index]
	if not workspace or not rune:
		return
	
	# Create a copy of the rune for placement
	var new_rune = _duplicate_rune(rune)
	
	# Place at mouse position or center of workspace
	var place_pos = workspace.get_local_mouse_position()
	if place_pos == Vector2.ZERO:
		place_pos = workspace.size / 2
	
	workspace.add_rune_card(new_rune, place_pos)
	_update_preview()

func _duplicate_rune(rune: Rune) -> Rune:
	# Create a new rune with same type and parameters
	match rune.rune_type:
		Rune.RuneType.EXTRACT:
			return Rune.create_extract(rune.parameters.get("source_table", rune.parameters.get("table_name", "")))
		Rune.RuneType.FILTER:
			return Rune.create_filter(
				rune.parameters.get("column", ""),
				rune.parameters.get("operator", "=="),
				rune.parameters.get("value", "")
			)
		Rune.RuneType.SORT:
			return Rune.create_sort(
				rune.parameters.get("column", ""),
				rune.parameters.get("ascending", true)
			)
		Rune.RuneType.SELECT:
			return Rune.create_select(rune.parameters.get("columns", []))
		Rune.RuneType.AGGREGATE:
			return Rune.create_aggregate(
				rune.parameters.get("function", Rune.AggregateFunction.COUNT),
				rune.parameters.get("column", ""),
				rune.parameters.get("group_by", [])
			)
		Rune.RuneType.JOIN:
			return Rune.create_join(
				rune.parameters.get("left_table", ""),
				rune.parameters.get("right_table", ""),
				rune.parameters.get("join_column", rune.parameters.get("left_key", "")),
				rune.parameters.get("join_type", "inner")
			)
		Rune.RuneType.TRANSFORM:
			# Transform runes need a callable, which we can't duplicate easily
			# Return a basic transform rune
			return Rune.create_transform(rune.parameters.get("function", func(x): return x))
		Rune.RuneType.LOAD:
			return Rune.create_load(rune.parameters.get("destination", "result"))
		_:
			# Fallback: create a basic extract rune
			return Rune.create_extract("ingredients")

func _on_execute_pressed() -> void:
	if not selected_request or not current_chain or not etl_engine:
		return
	
	# Execute the transformation
	var result = etl_engine.execute_chain(current_chain)
	
	# Submit solution
	if game_controller:
		game_controller.submit_solution(selected_request, result, current_chain.get_step_count())

func _on_chain_updated() -> void:
	# Update chain from workspace
	if workspace:
		current_chain = workspace.get_transformation_chain()
	_update_preview()

func _on_clear_pressed() -> void:
	current_chain.clear()
	if workspace:
		workspace.clear_workspace()
	_update_preview()

func _toggle_sidebar() -> void:
	sidebar_collapsed = not sidebar_collapsed
	_update_sidebar_visibility()

func _update_sidebar_visibility() -> void:
	if not sidebar or not content_split:
		return
	
	# Use a tween for smooth animation
	var tween = create_tween()
	tween.set_parallel(true)
	
	if sidebar_collapsed:
		# Hide sidebar
		sidebar.visible = false
		sidebar.custom_minimum_size.x = 0
		# Animate split to full width
		if content_split.size.x > 0:
			tween.tween_property(content_split, "split_offset", content_split.size.x, 0.2)
		# Update menu toggle button
		if menu_toggle:
			menu_toggle.text = "☰"
			menu_toggle.tooltip_text = "Show Sidebar"
		# Hide toggle button on workspace (not needed anymore)
		if sidebar_toggle:
			sidebar_toggle.visible = false
	else:
		# Show sidebar
		sidebar.visible = true
		sidebar.custom_minimum_size.x = sidebar_width_when_visible
		# Animate split to show sidebar
		if content_split.size.x > 0:
			var target_offset = content_split.size.x - sidebar_width_when_visible
			tween.tween_property(content_split, "split_offset", target_offset, 0.2)
		# Update menu toggle button
		if menu_toggle:
			menu_toggle.text = "☰"
			menu_toggle.tooltip_text = "Hide Sidebar"
		# Hide toggle button on workspace
		if sidebar_toggle:
			sidebar_toggle.visible = false
		# Update collapse button text
		if collapse_button:
			collapse_button.text = "▶"
			collapse_button.tooltip_text = "Collapse Sidebar"

func _on_save_pressed() -> void:
	if not workspace:
		return
	
	var flow_json = workspace.save_flow()
	var file_path = "user://flow_%s.json" % Time.get_datetime_string_from_system().replace(":", "-")
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_string(flow_json)
		file.close()
		print("Flow saved to: %s" % file_path)
	else:
		push_error("Failed to save flow")

func _on_load_pressed() -> void:
	if not workspace:
		return
	
	# Simple file picker - in full implementation would use FileDialog
	var file_path = "user://flow_%s.json" % Time.get_datetime_string_from_system().replace(":", "-")
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file:
		var flow_json = file.get_as_text()
		file.close()
		workspace.load_flow(flow_json)
		_update_preview()
		print("Flow loaded from: %s" % file_path)
	else:
		push_error("Failed to load flow - file not found")

func _on_flow_updated() -> void:
	# Update transformation chain from flow
	if workspace and workspace.flow:
		current_chain = workspace.flow.to_transformation_chain()
	_update_preview()

func _on_back_pressed() -> void:
	if game_controller:
		game_controller.navigate_to_central_area()
