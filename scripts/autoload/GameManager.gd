extends Node

## Core game state manager singleton
## Handles scene transitions, game state, and provides access to core systems

enum GameState {
	MENU,
	PLAYING,
	PAUSED,
	GAME_OVER
}

var current_state: GameState = GameState.MENU
var current_scene: Node = null

signal state_changed(new_state: GameState)
signal scene_changed(new_scene_path: String)

func _ready() -> void:
	# Initialize current scene tracking
	call_deferred("_on_scene_changed")

## Change the game state
func change_state(new_state: GameState) -> void:
	if current_state != new_state:
		current_state = new_state
		state_changed.emit(new_state)
		_handle_state_change(new_state)

## Handle state-specific logic
func _handle_state_change(state: GameState) -> void:
	match state:
		GameState.PAUSED:
			get_tree().paused = true
		GameState.PLAYING:
			get_tree().paused = false
		_:
			get_tree().paused = false

## Change to a new scene
func change_scene(scene_path: String) -> void:
	if ResourceLoader.exists(scene_path):
		var error = get_tree().change_scene_to_file(scene_path)
		if error != OK:
			push_error("Failed to change scene to: " + scene_path)
		else:
			# Scene change will happen on next frame, track it then
			call_deferred("_on_scene_changed")
	else:
		push_error("Scene path does not exist: " + scene_path)

## Called when the current scene changes
func _on_scene_changed() -> void:
	current_scene = get_tree().current_scene
	if current_scene:
		scene_changed.emit(current_scene.scene_file_path)

## Get the current game state as a string
func get_state_string() -> String:
	return GameState.keys()[current_state]

## Placeholder for future progression tracking
## This will track alchemy arts progression, unlocks, etc.
var progression_data: Dictionary = {}

func save_progression() -> void:
	# TODO: Implement save system
	pass

func load_progression() -> void:
	# TODO: Implement load system
	pass
