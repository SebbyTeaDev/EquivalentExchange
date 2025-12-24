extends RefCounted
class_name RequestManager

## Manages request lifecycle, states, and collection

var active_requests: Array[Request] = []
var completed_requests: Array[Request] = []
var expired_requests: Array[Request] = []

## Add a new request
func add_request(request: Request) -> void:
	request.state = Request.RequestState.NEW
	active_requests.append(request)

## Get request by ID
func get_request(request_id: int) -> Request:
	for request in active_requests:
		if request.request_id == request_id:
			return request
	for request in completed_requests:
		if request.request_id == request_id:
			return request
	return null

## Start working on a request
func start_request(request_id: int) -> bool:
	var request = get_request(request_id)
	if request and request.state == Request.RequestState.NEW:
		request.state = Request.RequestState.IN_PROGRESS
		return true
	return false

## Submit a solution for a request
func submit_request(request_id: int, solution_data: Array) -> bool:
	var request = get_request(request_id)
	if request and request.state == Request.RequestState.IN_PROGRESS:
		request.state = Request.RequestState.SUBMITTED
		# Store solution data for evaluation
		request.set("submitted_solution", solution_data)
		return true
	return false

## Mark request as completed
func complete_request(request_id: int, quality_score: float) -> void:
	var request = get_request(request_id)
	if request:
		request.state = Request.RequestState.COMPLETED
		# Store quality score
		request.set("quality_score", quality_score)
		active_requests.erase(request)
		completed_requests.append(request)

## Check and expire old requests
func check_expired_requests(current_day: int) -> void:
	var to_expire: Array[Request] = []
	for request in active_requests:
		if request.is_expired(current_day):
			to_expire.append(request)
	
	for request in to_expire:
		request.state = Request.RequestState.EXPIRED
		active_requests.erase(request)
		expired_requests.append(request)

## Get all active requests
func get_active_requests() -> Array[Request]:
	return active_requests.duplicate()

## Get main requests
func get_main_requests() -> Array[Request]:
	var main: Array[Request] = []
	for request in active_requests:
		if request.request_type == Request.RequestType.MAIN:
			main.append(request)
	return main

## Get side tasks
func get_side_tasks() -> Array[Request]:
	var side: Array[Request] = []
	for request in active_requests:
		if request.request_type != Request.RequestType.MAIN:
			side.append(request)
	return side

## Get requests by state
func get_requests_by_state(state: Request.RequestState) -> Array[Request]:
	var results: Array[Request] = []
	for request in active_requests:
		if request.state == state:
			results.append(request)
	return results

## Clear all requests (for testing/reset)
func clear_all() -> void:
	active_requests.clear()
	completed_requests.clear()
	expired_requests.clear()

## Get statistics
func get_stats() -> Dictionary:
	return {
		"active": active_requests.size(),
		"completed": completed_requests.size(),
		"expired": expired_requests.size(),
		"main_active": get_main_requests().size(),
		"side_active": get_side_tasks().size()
	}
