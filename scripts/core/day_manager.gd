extends RefCounted
class_name DayManager

## Manages the day cycle and daily operations

var current_day: int = 1
var is_day_active: bool = false

signal day_started(day: int)
signal day_ended(day: int)

## Start a new day
func start_day() -> void:
	if not is_day_active:
		is_day_active = true
		day_started.emit(current_day)

## End the current day
func end_day() -> void:
	if is_day_active:
		day_ended.emit(current_day)
		is_day_active = false

## Advance to next day
func advance_day() -> void:
	end_day()
	current_day += 1
	start_day()

## Get current day
func get_current_day() -> int:
	return current_day

## Check if day has started
func is_day_started() -> bool:
	return is_day_active

## Reset to day 1
func reset() -> void:
	current_day = 1
	is_day_active = false

