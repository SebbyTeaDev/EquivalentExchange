extends AcceptDialog
class_name ResultPopup

## Popup dialog for showing request completion results

@onready var result_display: RichTextLabel = $VBox/ResultDisplay

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)

func show_results(request: Request, quality_result: QualityScorer.QualityResult, rewards: Dictionary) -> void:
	var text = "[b]Request: %s[/b]\n\n" % request.title
	text += "[b]Quality Score: %.1f%% (%s)[/b]\n\n" % [
		quality_result.total_score * 100,
		QualityScorer._get_tier_name(quality_result.quality_tier)
	]
	text += "[b]Score Breakdown:[/b]\n"
	text += "  Accuracy: %.1f%%\n" % (quality_result.accuracy_score * 100)
	text += "  Format: %.1f%%\n" % (quality_result.format_score * 100)
	text += "  Completeness: %.1f%%\n\n" % (quality_result.completeness_score * 100)
	
	if quality_result.efficiency_bonus > 0:
		text += "Efficiency Bonus: +%.1f%%\n\n" % (quality_result.efficiency_bonus * 100)
	
	text += "[b]Rewards Earned:[/b]\n"
	text += "  Gold: +%d\n" % rewards.gold
	text += "  Experience: +%d\n" % rewards.experience
	text += "  Reputation: +%d\n\n" % rewards.reputation
	
	text += "[b]Feedback:[/b]\n"
	for feedback_line in quality_result.feedback:
		text += "  %s\n" % feedback_line
	
	result_display.text = text
	popup_centered()

func _on_visibility_changed() -> void:
	# Clear when closed
	if not visible:
		result_display.text = ""
