extends Node
## JudgingEngine — Configurable criteria-weighted competition evaluator.
## Handles BOTH shortlisting and final pitch outcomes transparently.

const DEFAULT_WEIGHTS := {
	"problem_understanding": 0.15,
	"innovation": 0.15,
	"feasibility": 0.15,
	"evidence_research": 0.20,
	"impact": 0.10,
	"presentation": 0.10,
	"response_quality": 0.15
}

const CRITERION_LABELS := {
	"problem_understanding": "Problem Understanding",
	"innovation": "Innovation",
	"feasibility": "Feasibility",
	"evidence_research": "Evidence & Research",
	"impact": "Impact",
	"presentation": "Presentation",
	"response_quality": "Response Quality"
}


func compute_criteria_scores() -> Dictionary:
	var s := GameState.stats
	var clarity := float(s.get("idea_clarity", 45))
	var evidence := float(s.get("evidence_quality", 40))
	var creativity := float(s.get("creativity", 50))
	var prep := float(s.get("preparation_quality", 40))
	var coord := float(s.get("team_coordination", 50))
	var trust := float(s.get("team_trust", 55))
	var judge_conf := float(s.get("judge_confidence", 50))
	var perf := float(s.get("competition_performance", 45))

	# Honest modifiers from real story decisions
	var problem_bonus := 6.0 if bool(GameState.get_flag("field_visited", false)) else 0.0
	var feasibility_penalty := -6.0 if bool(GameState.get_flag("overpromised_scope", false)) else 0.0
	var feasibility_bonus := 6.0 if bool(GameState.get_flag("chose_pilot_scope", false)) else 0.0
	var evidence_bonus := 5.0 if bool(GameState.get_flag("cited_baseline_data", false)) else 0.0

	var team_factor := 0.0
	if GameState.participation_mode == "team":
		team_factor = (coord * 0.12) + (trust * 0.08) - 10.0
	else:
		# Solo founders gain clarity agility, but carry heavier execution load.
		team_factor = -3.0 + (4.0 if prep >= 60.0 else 0.0)

	return {
		"problem_understanding": clampi(int(round(clarity * 0.72 + evidence * 0.28 + problem_bonus)), 0, 100),
		"innovation": clampi(int(round(creativity * 0.80 + clarity * 0.20)), 0, 100),
		"feasibility": clampi(int(round(prep * 0.55 + coord * 0.25 + evidence * 0.20 + feasibility_bonus + feasibility_penalty)), 0, 100),
		"evidence_research": clampi(int(round(evidence * 0.88 + clarity * 0.12 + evidence_bonus)), 0, 100),
		"impact": clampi(int(round(clarity * 0.45 + creativity * 0.30 + evidence * 0.25 + team_factor * 0.5)), 0, 100),
		"presentation": clampi(int(round(prep * 0.55 + perf * 0.35 + coord * 0.10)), 0, 100),
		"response_quality": clampi(int(round(judge_conf * 0.58 + perf * 0.42)), 0, 100)
	}


func evaluate_shortlist(competition: Dictionary) -> Dictionary:
	var weights: Dictionary = competition.get("shortlist_weights", competition.get("weights", DEFAULT_WEIGHTS))
	var threshold: int = int(competition.get("shortlist_threshold", 50))
	var scores := compute_criteria_scores()

	var weighted_total := 0.0
	var weight_sum := 0.0
	for k in weights.keys():
		var w := float(weights[k])
		weighted_total += float(scores.get(k, 50)) * w
		weight_sum += w

	var final_score := int(round(weighted_total / maxf(weight_sum, 0.001)))
	# Additional hard-rule check: missing core application fields lowers eligibility.
	var completeness_penalty := 0
	if GameState.idea_problem_statement.strip_edges().length() < 20:
		completeness_penalty += 8
	if GameState.idea_solution_summary.strip_edges().length() < 20:
		completeness_penalty += 8
	final_score = clampi(final_score - completeness_penalty, 0, 100)

	var passed := final_score >= threshold

	# Build transparent judge notes reflecting each judge's personality.
	var notes: Array[Dictionary] = []
	var ev_score: int = int(scores["evidence_research"])
	var inv_score: int = int(scores["innovation"])
	var feas_score: int = int(scores["feasibility"])

	notes.append({
		"judge": "Dr. Meera Nair",
		"role": "Supportive Mentor",
		"verdict": "Advocate" if int(scores["problem_understanding"]) >= 50 else "Needs Clarity",
		"comment": _mentor_shortlist_comment(int(scores["problem_understanding"]), int(scores["impact"]))
	})
	notes.append({
		"judge": "Arjun Deshmukh",
		"role": "Strict Technical Evaluator",
		"verdict": "Pass" if feas_score >= 48 else "Concern",
		"comment": _tech_shortlist_comment(feas_score, ev_score)
	})
	notes.append({
		"judge": "Sonia Kulkarni",
		"role": "Sceptical Investor",
		"verdict": "Curious" if (ev_score >= 48 and inv_score >= 50) else "Sceptical",
		"comment": _investor_shortlist_comment(ev_score, inv_score)
	})

	var result := {
		"competition_id": str(competition.get("id", "future_cities_2026")),
		"competition_name": str(competition.get("name", "Future Cities Innovation Challenge")),
		"score": final_score,
		"threshold": threshold,
		"passed": passed,
		"completeness_penalty": completeness_penalty,
		"criteria_scores": scores,
		"weights": weights.duplicate(true),
		"judge_notes": notes,
		"reason": _build_shortlist_reason(passed, final_score, threshold, scores, completeness_penalty)
	}
	GameState.shortlist_evaluated = true
	GameState.is_shortlisted = passed
	GameState.shortlist_result = result
	GameState.state_changed.emit()
	return result


func evaluate_final(competition: Dictionary) -> Dictionary:
	var weights: Dictionary = competition.get("weights", DEFAULT_WEIGHTS)
	var scores := compute_criteria_scores()

	var weighted_total := 0.0
	var weight_sum := 0.0
	for k in weights.keys():
		var w := float(weights[k])
		weighted_total += float(scores.get(k, 50)) * w
		weight_sum += w

	var final_score := int(round(weighted_total / maxf(weight_sum, 0.001)))

	# Determine ending tier (multiple meaningful outcomes)
	var ending_id := "pivot_recommended"
	var ending_title := "Back to the Drawing Board"
	var ending_subtitle := "Not every pitch wins the room — the honest ones still teach you what matters."
	var ending_accent := "#e0746b"

	if not GameState.is_shortlisted:
		ending_id = "shortlist_rejected"
		ending_title = "Missed the Shortlist"
		ending_subtitle = "Your application showed potential, but didn't clear the review threshold this cycle."
		ending_accent = "#e0746b"
	elif final_score >= 76:
		ending_id = "grand_winner"
		ending_title = "First Place — Pilot Grant Awarded"
		ending_subtitle = "The panel backed a phased municipal pilot and invited your team to negotiate terms."
		ending_accent = "#55c98f"
	elif final_score >= 64:
		ending_id = "runner_up"
		ending_title = "Runner-Up — Incubation Fast-Track"
		ending_subtitle = "Strong execution and clear trade-offs earned a city lab mentorship slot."
		ending_accent = "#eab365"
	elif final_score >= 52:
		ending_id = "honourable_mention"
		ending_title = "Honourable Mention — Evidence Needed"
		ending_subtitle = "Judges liked the direction, but want stronger field validation before committing funding."
		ending_accent = "#7c6cf0"
	else:
		ending_id = "pivot_recommended"
		ending_title = "Not Selected — Pivot Recommended"
		ending_subtitle = "The idea stayed too fragile under scrutiny. Your strongest move is narrowing the scope and returning."
		ending_accent = "#e0746b"

	var strongest := _find_extreme_criterion(scores, true)
	var weakest := _find_extreme_criterion(scores, false)

	var result := {
		"competition_id": str(competition.get("id", "future_cities_2026")),
		"competition_name": str(competition.get("name", "Future Cities Innovation Challenge")),
		"score": final_score,
		"ending_id": ending_id,
		"ending_title": ending_title,
		"ending_subtitle": ending_subtitle,
		"ending_accent": ending_accent,
		"criteria_scores": scores,
		"weights": weights.duplicate(true),
		"strongest_criterion": strongest,
		"weakest_criterion": weakest,
		"reflection_points": _build_reflection_points(scores, ending_id)
	}

	GameState.final_result = result
	GameState.pitch_completed = true
	GameState.completed_outcomes.append({
		"competition_name": result["competition_name"],
		"ending_id": ending_id,
		"ending_title": ending_title,
		"score": final_score,
		"mode": GameState.participation_mode,
		"idea_title": GameState.idea_title
	})
	GameState.state_changed.emit()
	return result


func _mentor_shortlist_comment(problem: int, impact: int) -> String:
	if problem >= 60 and impact >= 55:
		return "You clearly care about the real people handling waste every morning. That grounded empathy stands out."
	if problem >= 48:
		return "The urban problem is real and worth tackling. Sharpen who benefits first so the panel sees immediate value."
	return "Right now the problem feels a little abstract. Grounding it in a specific neighbourhood or workflow would help hugely."


func _tech_shortlist_comment(feas: int, ev: int) -> String:
	if feas >= 58 and ev >= 52:
		return "The technical scope is disciplined. You are not promising magic — you are proposing a testable system."
	if feas >= 46:
		return "Workable on paper, though I will be probing integration with existing municipal collection routines."
	return "Too many moving parts for the evidence provided. A narrower technical footprint would be much more credible."


func _investor_shortlist_comment(ev: int, inv: int) -> String:
	if ev >= 56 and inv >= 56:
		return "Differentiated angle with enough proof to justify twenty minutes of hard questions on stage."
	if inv >= 58:
		return "Creative concept — maybe too creative if the numbers don't hold up. Expect tough questions on adoption."
	return "I see similar pitch decks every month. Bring hard evidence or a sharper reason a municipality pays for this."


func _build_shortlist_reason(passed: bool, score: int, threshold: int, scores: Dictionary, penalty: int) -> String:
	var strongest := _find_extreme_criterion(scores, true)
	var weakest := _find_extreme_criterion(scores, false)
	if passed:
		return "Scored %d/100 (cutoff: %d). Standout strength: %s. Area judges will challenge next: %s." % [
			score, threshold, strongest, weakest
		]
	var extra := ""
	if penalty > 0:
		extra = " (-%d penalty for brief submission text.)" % penalty
	return "Scored %d/100 (cutoff: %d).%s Weakest area: %s. You can revise your application or review your decisions." % [
		score, threshold, extra, weakest
	]


func _find_extreme_criterion(scores: Dictionary, highest: bool) -> String:
	var best_key := "problem_understanding"
	var best_val := int(scores.get(best_key, 50))
	for k in scores.keys():
		var v := int(scores[k])
		if (highest and v > best_val) or (not highest and v < best_val):
			best_val = v
			best_key = str(k)
	return "%s (%d)" % [str(CRITERION_LABELS.get(best_key, best_key)), best_val]


func _build_reflection_points(scores: Dictionary, ending_id: String) -> Array[String]:
	var notes: Array[String] = []
	if bool(GameState.get_flag("ignored_disagreement", false)):
		notes.append("Pushing past your teammate's objection saved time briefly, but lowered trust and coordination during prep.")
	elif bool(GameState.get_flag("compromised_disagreement", false)):
		notes.append("Finding a realistic compromise kept the team aligned under pressure.")

	if bool(GameState.get_flag("overpromised_scope", false)):
		notes.append("Overpromising city-wide scale hurt feasibility when technical scrutiny increased.")
	if bool(GameState.get_flag("chose_pilot_scope", false)):
		notes.append("Framing the idea as a bounded pilot gave the judges a realistic first step.")
	if bool(GameState.get_flag("used_custom_answer", false)):
		notes.append("You stepped off-script with a custom response. Remember: specificity and honest limits beat slogans.")
	if GameState.participation_mode == "solo":
		notes.append("Competing solo gave you total control over direction, while putting all research and rehearsal weight on you.")
	if int(scores.get("evidence_research", 0)) < 50:
		notes.append("Evidence was your biggest vulnerability. Even small field observations shift judge confidence.")
	if ending_id == "grand_winner":
		notes.append("You balanced ambition, proof, and team trust well enough to earn a pilot commitment.")
	if notes.is_empty():
		notes.append("Review your decision history to see which trade-offs shaped the panel's confidence.")
	return notes
