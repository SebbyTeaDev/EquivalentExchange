extends RefCounted
class_name RequestEvaluator

## Evaluates submitted request solutions

var quality_scorer: QualityScorer
var request_solver: RequestSolver

func _init(solver: RequestSolver):
	request_solver = solver

## Evaluate a submitted solution
func evaluate_solution(request: Request, submitted_data: Array, transformation_steps: int = 0) -> QualityScorer.QualityResult:
	# Generate expected result
	var expected_result = request_solver.generate_expected_result(request)
	
	# If request doesn't have expected result set, set it now
	if request.expected_result.is_empty():
		request.set_expected_result(expected_result)
	
	# Score the solution
	return QualityScorer.score_solution(expected_result, submitted_data, request, transformation_steps)

## Calculate rewards for a completed request
func calculate_rewards(request: Request, quality_result: QualityScorer.QualityResult) -> Dictionary:
	return QualityScorer.calculate_rewards(
		request.base_gold,
		request.base_experience,
		request.base_reputation,
		quality_result
	)

