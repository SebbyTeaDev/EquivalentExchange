extends Node
class_name RoomManager

## Manages the 3D alchemy room and view navigation

enum RoomView {
	CENTRAL_AREA,
	LIBRARY_NOOK,
	ALCHEMY_CORNER
}

var current_view: RoomView = RoomView.CENTRAL_AREA
var camera: Camera2D = null

signal view_changed(new_view: RoomView)

func _ready() -> void:
	# Find camera
	camera = get_node_or_null("../Camera2D")
	if not camera:
		push_warning("RoomManager: Camera2D not found")

## Change to a different room view
func change_view(new_view: RoomView) -> void:
	if current_view != new_view:
		current_view = new_view
		view_changed.emit(new_view)
		_update_view()

## Update the current view
func _update_view() -> void:
	# Show/hide appropriate UI panels based on view
	match current_view:
		RoomView.CENTRAL_AREA:
			_show_central_area()
		RoomView.LIBRARY_NOOK:
			_show_library_nook()
		RoomView.ALCHEMY_CORNER:
			_show_alchemy_corner()

## Show central area view
func _show_central_area() -> void:
	# Hide specialized views, show central area
	var library_nook = get_node_or_null("../CanvasLayer/LibraryNookUI")
	var alchemy_corner = get_node_or_null("../CanvasLayer/AlchemyCornerUI")
	var central_area = get_node_or_null("../CanvasLayer/CentralAreaUI")
	
	if library_nook:
		library_nook.visible = false
	if alchemy_corner:
		alchemy_corner.visible = false
	if central_area:
		central_area.visible = true

## Show library nook view
func _show_library_nook() -> void:
	var library_nook = get_node_or_null("../CanvasLayer/LibraryNookUI")
	var alchemy_corner = get_node_or_null("../CanvasLayer/AlchemyCornerUI")
	var central_area = get_node_or_null("../CanvasLayer/CentralAreaUI")
	
	if library_nook:
		library_nook.visible = true
	if alchemy_corner:
		alchemy_corner.visible = false
	if central_area:
		central_area.visible = false

## Show alchemy corner view
func _show_alchemy_corner() -> void:
	var library_nook = get_node_or_null("../CanvasLayer/LibraryNookUI")
	var alchemy_corner = get_node_or_null("../CanvasLayer/AlchemyCornerUI")
	var central_area = get_node_or_null("../CanvasLayer/CentralAreaUI")
	
	if library_nook:
		library_nook.visible = false
	if alchemy_corner:
		alchemy_corner.visible = true
	if central_area:
		central_area.visible = false

## Get current view
func get_current_view() -> RoomView:
	return current_view

