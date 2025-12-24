extends Control
class_name LibraryNookUI

## Library Nook UI - View schemas, documentation, and table structures

@onready var back_button: Button = $VBox/Header/BackButton
@onready var tables_list: ItemList = $VBox/Content/TablesList
@onready var schema_display: RichTextLabel = $VBox/Content/RightPanel/SchemaDisplay
@onready var table_info: RichTextLabel = $VBox/Content/RightPanel/TableInfo

var game_controller: Node = null
var db: Database = null

func _ready() -> void:
	await get_tree().process_frame
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	if tables_list:
		tables_list.item_selected.connect(_on_table_selected)
	visible = false

func set_game_controller(controller: Node, database: Database) -> void:
	game_controller = controller
	db = database
	_load_tables()

func _load_tables() -> void:
	if not db:
		return
	
	tables_list.clear()
	var table_names = db.get_table_names()
	for table_name in table_names:
		tables_list.add_item(table_name)
	
	# Select first table if available
	if table_names.size() > 0:
		tables_list.select(0)
		_on_table_selected(0)

func _on_table_selected(index: int) -> void:
	if not db or not tables_list or not table_info or not schema_display:
		return
	
	var table_name = tables_list.get_item_text(index)
	var table = db.get_table(table_name)
	if not table:
		return
	
	# Display schema information
	var schema = table.get_schema()
	var info_text = "[b]Table: %s[/b]\n\n" % table_name
	info_text += "Rows: %d\n" % schema.row_count
	info_text += "Primary Key: %s\n\n" % schema.primary_key
	info_text += "[b]Columns:[/b]\n"
	
	for col_name in schema.columns:
		var col_info = schema.columns[col_name]
		info_text += "  • %s: %s" % [col_name, col_info.type]
		if not col_info.nullable:
			info_text += " (required)"
		info_text += "\n"
	
	table_info.text = info_text
	
	# Show sample data
	var sample_rows = table.get_all_rows().slice(0, 5)  # First 5 rows
	var sample_text = "[b]Sample Data (first 5 rows):[/b]\n\n"
	if sample_rows.is_empty():
		sample_text += "No data"
	else:
		for i in range(sample_rows.size()):
			var row = sample_rows[i]
			sample_text += "Row %d:\n" % (i + 1)
			for key in row.keys():
				sample_text += "  %s: %s\n" % [key, str(row[key])]
			sample_text += "\n"
	
	schema_display.text = sample_text

func _on_back_pressed() -> void:
	if game_controller:
		game_controller.navigate_to_central_area()
