extends RefCounted
class_name QualityScorer

## Calculates quality scores for request solutions

enum QualityTier {
	PERFECT,    # 100%
	EXCELLENT,  # 80-99%
	GOOD,       # 60-79%
	FAIR,       # 40-59%
	POOR,       # 20-39%
	FAILED      # 0-19%
}

class QualityResult:
	var total_score: float = 0.0
	var accuracy_score: float = 0.0
	var format_score: float = 0.0
	var completeness_score: float = 0.0
	var efficiency_bonus: float = 0.0
	var quality_tier: QualityTier = QualityTier.FAILED
	var feedback: Array[String] = []
	var comparison_result: DataComparator.ComparisonResult = null

## Score a solution against expected result
static func score_solution(expected: Array, actual: Array, request: Request, transformation_steps: int = 0) -> QualityResult:
	var result = QualityResult.new()
	
	# Compare data
	result.comparison_result = DataComparator.compare(expected, actual, request.required_columns)
	
	# Extract scores
	result.accuracy_score = result.comparison_result.accuracy_score
	result.format_score = result.comparison_result.format_score
	result.completeness_score = result.comparison_result.completeness_score
	
	# Calculate base score (weighted)
	result.total_score = (
		result.accuracy_score * 0.4 +
		result.format_score * 0.3 +
		result.completeness_score * 0.3
	)
	
	# Calculate efficiency bonus
	result.efficiency_bonus = _calculate_efficiency_bonus(transformation_steps, request)
	
	# Add efficiency bonus (capped at 100%)
	result.total_score = min(1.0, result.total_score + result.efficiency_bonus)
	
	# Determine quality tier
	result.quality_tier = _determine_quality_tier(result.total_score)
	
	# Generate feedback
	result.feedback = _generate_feedback(result, request)
	
	return result

## Calculate efficiency bonus (up to +10%)
static func _calculate_efficiency_bonus(steps: int, request: Request) -> float:
	if steps == 0:
		return 0.0
	
	# Estimate optimal steps (rough heuristic)
	var estimated_optimal = 2  # Extract + Load minimum
	if request.filter_conditions.size() > 0:
		estimated_optimal += 1
	if request.sort_requirements.size() > 0:
		estimated_optimal += 1
	if request.source_tables.size() > 1:
		estimated_optimal += request.source_tables.size() - 1
	
	# Bonus for using fewer steps than estimated
	if steps <= estimated_optimal:
		return 0.10  # Maximum bonus
	elif steps <= estimated_optimal + 2:
		return 0.05  # Half bonus
	else:
		return 0.0  # No bonus

## Determine quality tier from score
static func _determine_quality_tier(score: float) -> QualityTier:
	if score >= 1.0:
		return QualityTier.PERFECT
	elif score >= 0.8:
		return QualityTier.EXCELLENT
	elif score >= 0.6:
		return QualityTier.GOOD
	elif score >= 0.4:
		return QualityTier.FAIR
	elif score >= 0.2:
		return QualityTier.POOR
	else:
		return QualityTier.FAILED

## Generate feedback messages
static func _generate_feedback(result: QualityResult, _request: Request) -> Array[String]:
	var feedback: Array[String] = []
	
	# Overall score
	feedback.append("Quality Score: %.1f%% (%s)" % [result.total_score * 100, _get_tier_name(result.quality_tier)])
	
	# Score breakdown
	feedback.append("  Accuracy: %.1f%%" % (result.accuracy_score * 100))
	feedback.append("  Format: %.1f%%" % (result.format_score * 100))
	feedback.append("  Completeness: %.1f%%" % (result.completeness_score * 100))
	
	if result.efficiency_bonus > 0:
		feedback.append("  Efficiency Bonus: +%.1f%%" % (result.efficiency_bonus * 100))
	
	# Specific issues
	if result.comparison_result.missing_columns.size() > 0:
		feedback.append("Missing columns: %s" % ", ".join(result.comparison_result.missing_columns))
	
	if result.comparison_result.extra_columns.size() > 0:
		feedback.append("Extra columns (not required): %s" % ", ".join(result.comparison_result.extra_columns))
	
	if result.comparison_result.row_count_diff != 0:
		feedback.append("Row count difference: %d rows" % result.comparison_result.row_count_diff)
	
	if result.comparison_result.value_differences > 0:
		feedback.append("Value differences: %d issues found" % result.comparison_result.value_differences)
	
	# Positive feedback
	if result.quality_tier >= QualityTier.GOOD:
		feedback.append("Well done! Solution meets requirements.")
	elif result.quality_tier >= QualityTier.FAIR:
		feedback.append("Close, but some improvements needed.")
	else:
		feedback.append("Solution needs significant improvements.")
	
	return feedback

## Get tier name as string
static func _get_tier_name(tier: QualityTier) -> String:
	match tier:
		QualityTier.PERFECT:
			return "Perfect"
		QualityTier.EXCELLENT:
			return "Excellent"
		QualityTier.GOOD:
			return "Good"
		QualityTier.FAIR:
			return "Fair"
		QualityTier.POOR:
			return "Poor"
		QualityTier.FAILED:
			return "Failed"
		_:
			return "Unknown"

## Calculate rewards based on quality
static func calculate_rewards(base_gold: int, base_xp: int, base_reputation: int, quality_result: QualityResult) -> Dictionary:
	var multiplier = _get_reward_multiplier(quality_result.quality_tier)
	
	return {
		"gold": int(base_gold * multiplier),
		"experience": int(base_xp * multiplier),
		"reputation": int(base_reputation * multiplier),
		"quality_tier": quality_result.quality_tier
	}

## Get reward multiplier based on quality tier
static func _get_reward_multiplier(tier: QualityTier) -> float:
	match tier:
		QualityTier.PERFECT:
			return 1.5
		QualityTier.EXCELLENT:
			return 1.2
		QualityTier.GOOD:
			return 1.0
		QualityTier.FAIR:
			return 0.7
		QualityTier.POOR:
			return 0.4
		QualityTier.FAILED:
			return 0.0
		_:
			return 0.0
