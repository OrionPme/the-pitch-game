extends Node
## DecisionEngine — Central decision, consequence, condition & custom-response evaluator.
## Deterministic rules only. No AI model is claimed or invoked.

signal decision_recorded(entry: Dictionary)


func check_condition(condition: Dictionary) -> bool:
	if condition.is_empty():
		return true

	if condition.has("flag"):
		if not bool(GameState.get_flag(str(condition["flag"]), false)):
			return false

	if condition.has("not_flag"):
		if bool(GameState.get_flag(str(condition["not_flag"]), false)):
			return false

	if condition.has("mode"):
		if GameState.participation_mode != str(condition["mode"]):
			return false

	if condition.has("has_teammate"):
		if not GameState.recruited_team.has(str(condition["has_teammate"])):
			return false

	if condition.has("stat_gte"):
		var reqs: Dictionary = condition["stat_gte"]
		for stat_name in reqs.keys():
			if int(GameState.stats.get(stat_name, 0)) < int(reqs[stat_name]):
				return false

	if condition.has("stat_lte"):
		var reqs: Dictionary = condition["stat_lte"]
		for stat_name in reqs.keys():
			if int(GameState.stats.get(stat_name, 0)) > int(reqs[stat_name]):
				return false

	if condition.has("trust_gte"):
		var treqs: Dictionary = condition["trust_gte"]
		for cid in treqs.keys():
			if int(GameState.team_trust.get(cid, 0)) < int(treqs[cid]):
				return false

	return true


func apply_choice(
	context_id: String,
	prompt_text: String,
	choice: Dictionary,
	speaker: String = "",
	custom_text: String = ""
) -> Dictionary:
	var effects: Dictionary = choice.get("effects", {})
	var trust_effects: Dictionary = choice.get("trust", {})
	var set_flags: Dictionary = choice.get("set_flags", {})
	var applied_deltas: Dictionary = {}

	for stat_name in effects.keys():
		var delta := int(effects[stat_name])
		GameState.apply_stat_delta(str(stat_name), delta)
		applied_deltas[str(stat_name)] = delta

	for cid in trust_effects.keys():
		var tdelta := int(trust_effects[cid])
		GameState.apply_trust_delta(str(cid), tdelta)

	for flag_name in set_flags.keys():
		GameState.set_flag(str(flag_name), set_flags[flag_name])

	var entry := {
		"id": "%s_%d" % [context_id, GameState.decision_history.size() + 1],
		"timestamp": Time.get_time_string_from_system(false),
		"context": context_id,
		"speaker": speaker,
		"prompt": prompt_text,
		"choice_label": str(choice.get("label", "Decision")),
		"summary": str(choice.get("consequence_summary", "")),
		"stat_deltas": applied_deltas,
		"trust_deltas": trust_effects.duplicate(true),
		"flags": set_flags.duplicate(true),
		"is_custom": not custom_text.strip_edges().is_empty(),
		"custom_text": custom_text.strip_edges()
	}

	GameState.decision_history.append(entry)
	GameState.state_changed.emit()
	decision_recorded.emit(entry)
	return entry


## Deterministic evaluation of a player's custom written answer.
## Clearly reports the exact heuristic criteria and prototype limitation.
func evaluate_custom_answer(question_id: String, question_text: String, answer_text: String, rubrics: Dictionary) -> Dictionary:
	var cleaned := answer_text.strip_edges()
	var lower := cleaned.to_lower()
	var word_count := _count_words(cleaned)

	var matched_keywords: Array[String] = []
	var missing_areas: Array[String] = []

	var evidence_terms: Array = rubrics.get("evidence", ["data", "survey", "pilot", "study", "metric", "measure", "test", "research", "number", "percent", "%", "track", "audit", "baseline"])
	var cost_terms: Array = rubrics.get("feasibility", ["cost", "budget", "phase", "pilot", "month", "week", "route", "staff", "schedule", "existing", "integrate", "maintenance", "ward", "zone", "feasible", "low-cost"])
	var user_terms: Array = rubrics.get("users", ["resident", "household", "worker", "collector", "municipality", "city", "citizen", "community", "segregat", "bin", "pickup", "ward"])
	var tradeoff_terms: Array = rubrics.get("honesty", ["limit", "risk", "challenge", "however", "assumption", "trade-off", "tradeoff", "start small", "validate", "depend", "constraint", "realistic"])

	var has_evidence := _contains_any(lower, evidence_terms)
	var has_feasibility := _contains_any(lower, cost_terms)
	var has_users := _contains_any(lower, user_terms)
	var has_tradeoff := _contains_any(lower, tradeoff_terms)

	if has_evidence:
		matched_keywords.append("Evidence / measurement")
	else:
		missing_areas.append("Evidence or measurable proof")

	if has_feasibility:
		matched_keywords.append("Operational feasibility / phasing")
	else:
		missing_areas.append("Implementation or cost reality")

	if has_users:
		matched_keywords.append("Stakeholder / urban context")
	else:
		missing_areas.append("Specific urban stakeholder focus")

	if has_tradeoff:
		matched_keywords.append("Honest limits / risk awareness")
	else:
		missing_areas.append("Acknowledged risks or assumptions")

	var score := 0
	if word_count >= 12 and word_count <= 90:
		score += 2
	elif word_count >= 6:
		score += 1

	if has_evidence:
		score += 2
	if has_feasibility:
		score += 2
	if has_users:
		score += 1
	if has_tradeoff:
		score += 2

	# Deterministic bonus/penalty capped fairly (custom answers never auto-ace).
	var quality_tier := "Thin"
	var judge_conf_delta := -4
	var perf_delta := -2
	var evidence_delta := 0
	var clarity_delta := 0

	if word_count < 6:
		quality_tier = "Too Brief"
		judge_conf_delta = -6
		perf_delta = -5
		clarity_delta = -3
	elif score >= 7:
		quality_tier = "Strong & Structured"
		judge_conf_delta = 7
		perf_delta = 7
		evidence_delta = 4
		clarity_delta = 3
	elif score >= 4:
		quality_tier = "Reasonable"
		judge_conf_delta = 2
		perf_delta = 3
		clarity_delta = 1
	else:
		quality_tier = "Vague / Unsupported"
		judge_conf_delta = -4
		perf_delta = -2

	var matched_text := "None detected"
	if not matched_keywords.is_empty():
		matched_text = ", ".join(matched_keywords)
	var missing_text := "None"
	if not missing_areas.is_empty():
		missing_text = ", ".join(missing_areas)

	var feedback := "Deterministic rule check (%d words) — Tier: %s. Detected: %s. Missing: %s. (Prototype note: evaluated by transparent keyword & structure rules, not an AI model.)" % [
		word_count,
		quality_tier,
		matched_text,
		missing_text
	]

	var custom_record := {
		"question_id": question_id,
		"question": question_text,
		"answer": cleaned,
		"word_count": word_count,
		"score_out_of_9": score,
		"tier": quality_tier,
		"detected": matched_keywords,
		"missing": missing_areas,
		"feedback": feedback
	}
	GameState.custom_answers.append(custom_record)

	var choice_dict := {
		"label": "Custom response (%s)" % quality_tier,
		"consequence_summary": feedback,
		"effects": {
			"judge_confidence": judge_conf_delta,
			"competition_performance": perf_delta,
			"evidence_quality": evidence_delta,
			"idea_clarity": clarity_delta
		},
		"set_flags": {
			"used_custom_answer": true
		}
	}

	var reaction := ""
	if quality_tier == "Strong & Structured":
		reaction = "That was unusually specific for an unscripted answer. You covered real constraints instead of dodging them."
	elif quality_tier == "Reasonable":
		reaction = "Fair point, though you left a few operational details open. We can work with that as a starting hypothesis."
	elif quality_tier == "Too Brief":
		reaction = "That's too brief to convince a panel. Next time, anchor your answer in evidence, cost, or a clear pilot step."
	else:
		reaction = "I heard the ambition, but not the proof. Without concrete numbers or trade-offs, a city panel will push back hard."

	return {
		"choice": choice_dict,
		"reaction": reaction,
		"record": custom_record
	}


func format_deltas(deltas: Dictionary) -> String:
	var parts: Array[String] = []
	for key in deltas.keys():
		var val := int(deltas[key])
		if val == 0:
			continue
		var label := str(GameState.STAT_LABELS.get(key, key.capitalize()))
		var sign_str := "+" if val > 0 else ""
		parts.append("%s %s%d" % [label, sign_str, val])
	return "  •  ".join(parts)


func _count_words(text: String) -> int:
	var raw_words := text.split(" ", false)
	var count := 0
	for w in raw_words:
		if w.strip_edges().length() > 0:
			count += 1
	return count


func _contains_any(lower_text: String, terms: Array) -> bool:
	for term in terms:
		if lower_text.find(str(term).to_lower()) != -1:
			return true
	return false
