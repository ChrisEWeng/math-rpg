class_name CombatEvaluator
extends RefCounted

static func evaluate_combat_outcome(base_damage: int, is_correct: bool, time_spent: float, time_limit: float, current_streak: int) -> Dictionary:
	if not is_correct:
		return {
			"is_correct": false,
			"damage": maxi(1, int(round(base_damage * 0.4))),
			"multiplier": 0.4,
			"is_crit": false,
			"crit_title": "GLANCING HIT",
			"element": "normal",
			"new_streak": 0,
			"bonus_text": "Wrong calculation! Glancing blow.",
			"counter_damage": maxi(3, int(base_damage * 0.3))
		}
		
	var new_streak = current_streak + 1
	var time_ratio = clampf(time_spent / maxf(time_limit, 1.0), 0.0, 1.0)
	var speed_bonus = 0.0
	var speed_label = ""
	
	if time_ratio <= 0.35:
		speed_bonus = 0.4
		speed_label = "⚡ LIGHTNING SPEED! (+40%)"
	elif time_ratio <= 0.65:
		speed_bonus = 0.2
		speed_label = "✨ QUICK SOLVE! (+20%)"
		
	var streak_multiplier = 1.4
	var element = "arcane"
	var crit_title = "CRITICAL HIT!"
	
	if new_streak == 2:
		streak_multiplier = 2.0
		element = "fire"
		crit_title = "🔥 FLAME STRIKE! (2.0x)"
	elif new_streak >= 3:
		streak_multiplier = 2.8 + minf((new_streak - 3) * 0.3, 1.2)
		element = "lightning"
		crit_title = "⚡ DIVINE THUNDER! (%0.1fx)" % streak_multiplier
		
	var total_multiplier = streak_multiplier + speed_bonus
	var total_damage = int(round(base_damage * total_multiplier))
	
	return {
		"is_correct": true,
		"damage": total_damage,
		"multiplier": total_multiplier,
		"is_crit": true,
		"crit_title": crit_title,
		"element": element,
		"new_streak": new_streak,
		"speed_label": speed_label,
		"bonus_text": "%s Math solved in %0.1fs! Dealt %d damage!" % [crit_title, time_spent, total_damage],
		"counter_damage": 0
	}
