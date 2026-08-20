class_name MathEngine
extends RefCounted

enum DifficultyTier {
	ADD_SUB = 0,
	MULT_DIV = 1,
	ORDER_OF_OPS = 2,
	ALGEBRA = 3
}

const TIER_NAMES = {
	DifficultyTier.ADD_SUB: "Addition & Subtraction",
	DifficultyTier.MULT_DIV: "Multiplication & Division",
	DifficultyTier.ORDER_OF_OPS: "Order of Operations",
	DifficultyTier.ALGEBRA: "Arcane Algebra"
}

## Generates a math problem dictionary based on tier
static func generate_problem(tier: int = DifficultyTier.ADD_SUB) -> Dictionary:
	tier = clampi(tier, 0, 3)
	match tier:
		DifficultyTier.ADD_SUB:
			return _gen_add_sub()
		DifficultyTier.MULT_DIV:
			return _gen_mult_div()
		DifficultyTier.ORDER_OF_OPS:
			return _gen_order_of_ops()
		DifficultyTier.ALGEBRA:
			return _gen_algebra()
		_:
			return _gen_add_sub()

static func _gen_add_sub() -> Dictionary:
	var is_addition = (randi() % 2 == 0)
	var question: String = ""
	var answer: int = 0
	
	if is_addition:
		var a = randi_range(5, 25)
		var b = randi_range(3, 20)
		answer = a + b
		question = "%d + %d = ?" % [a, b]
	else:
		var a = randi_range(10, 40)
		var b = randi_range(3, a - 1)
		answer = a - b
		question = "%d - %d = ?" % [a, b]
		
	var choices = _generate_distractors(answer, 3, 1, 10)
	var correct_idx = choices.find(answer)
	
	return {
		"tier": DifficultyTier.ADD_SUB,
		"tier_name": TIER_NAMES[DifficultyTier.ADD_SUB],
		"question": question,
		"answer": answer,
		"choices": choices,
		"correct_index": correct_idx,
		"time_limit": 10.0
	}

static func _gen_mult_div() -> Dictionary:
	var is_mult = (randi() % 2 == 0)
	var question: String = ""
	var answer: int = 0
	
	if is_mult:
		var a = randi_range(2, 8)
		var b = randi_range(2, 8)
		answer = a * b
		question = "%d × %d = ?" % [a, b]
	else:
		var b = randi_range(2, 8)
		var answer_val = randi_range(2, 8)
		var a = b * answer_val
		answer = answer_val
		question = "%d ÷ %d = ?" % [a, b]
		
	var choices = _generate_distractors(answer, 3, 1, 8)
	var correct_idx = choices.find(answer)
	
	return {
		"tier": DifficultyTier.MULT_DIV,
		"tier_name": TIER_NAMES[DifficultyTier.MULT_DIV],
		"question": question,
		"answer": answer,
		"choices": choices,
		"correct_index": correct_idx,
		"time_limit": 12.0
	}

static func _gen_order_of_ops() -> Dictionary:
	var op_type = randi() % 3
	var question: String = ""
	var answer: int = 0
	
	match op_type:
		0:
			# a + b * c
			var a = randi_range(4, 20)
			var b = randi_range(2, 7)
			var c = randi_range(2, 6)
			answer = a + (b * c)
			question = "%d + %d × %d = ?" % [a, b, c]
		1:
			# a * b - c
			var a = randi_range(3, 8)
			var b = randi_range(3, 7)
			var c = randi_range(2, a * b - 2)
			answer = (a * b) - c
			question = "%d × %d - %d = ?" % [a, b, c]
		2:
			# (a - b) * c
			var b = randi_range(2, 6)
			var diff = randi_range(3, 9)
			var a = b + diff
			var c = randi_range(3, 6)
			answer = (a - b) * c
			question = "(%d - %d) × %d = ?" % [a, b, c]
			
	var choices = _generate_distractors(answer, 3, 1, 20)
	var correct_idx = choices.find(answer)
	
	return {
		"tier": DifficultyTier.ORDER_OF_OPS,
		"tier_name": TIER_NAMES[DifficultyTier.ORDER_OF_OPS],
		"question": question,
		"answer": answer,
		"choices": choices,
		"correct_index": correct_idx,
		"time_limit": 14.0
	}

static func _gen_algebra() -> Dictionary:
	var algebra_type = randi() % 3
	var question: String = ""
	var answer: int = 0
	
	match algebra_type:
		0:
			# a*x + b = c -> x = (c - b) / a
			var a = randi_range(2, 6)
			var x = randi_range(2, 10)
			var b = randi_range(2, 15)
			var c = (a * x) + b
			answer = x
			question = "%dx + %d = %d   (Solve for x)" % [a, b, c]
		1:
			# a*x - b = c -> x = (c + b) / a
			var a = randi_range(2, 6)
			var x = randi_range(3, 10)
			var b = randi_range(2, 12)
			var c = (a * x) - b
			answer = x
			question = "%dx - %d = %d   (Solve for x)" % [a, b, c]
		2:
			# x / a + b = c -> x = (c - b) * a
			var a = randi_range(2, 5)
			var x_div = randi_range(2, 8)
			var x = a * x_div
			var b = randi_range(2, 10)
			var c = x_div + b
			answer = x
			question = "x ÷ %d + %d = %d   (Solve for x)" % [a, b, c]
			
	var choices = _generate_distractors(answer, 3, 1, 8)
	var correct_idx = choices.find(answer)
	
	return {
		"tier": DifficultyTier.ALGEBRA,
		"tier_name": TIER_NAMES[DifficultyTier.ALGEBRA],
		"question": question,
		"answer": answer,
		"choices": choices,
		"correct_index": correct_idx,
		"time_limit": 16.0
	}

## Creates a set of 4 shuffled choices including the correct answer and plausible distractors
static func _generate_distractors(correct: int, count: int, min_offset: int, max_offset: int) -> Array:
	var choices: Array = [correct]
	var attempts = 0
	
	var offsets = [-1, 1, -2, 2, -10, 10, -5, 5, -3, 3, -4, 4]
	offsets.shuffle()
	
	for offset in offsets:
		if choices.size() >= count + 1:
			break
		var cand = correct + offset
		if cand > 0 and not choices.has(cand):
			choices.append(cand)
			
	while choices.size() < count + 1 and attempts < 40:
		attempts += 1
		var delta = randi_range(min_offset, max_offset)
		if randi() % 2 == 0:
			delta = -delta
		var cand = correct + delta
		if cand > 0 and not choices.has(cand):
			choices.append(cand)
			
	# Fallback if still needed
	var extra = 1
	while choices.size() < count + 1:
		if not choices.has(correct + extra):
			choices.append(correct + extra)
		elif not choices.has(maxi(1, correct - extra)):
			choices.append(maxi(1, correct - extra))
		extra += 1
		
	choices.shuffle()
	return choices

## Evaluates combat damage and crit effects based on answer correctness, response time, and streak
static func evaluate_combat_outcome(base_damage: int, is_correct: bool, time_spent: float, time_limit: float, current_streak: int) -> Dictionary:
	if not is_correct:
		return {
			"is_correct": false,
			"damage": maxi(1, int(round(base_damage * 0.4))), # Glancing blow
			"multiplier": 0.4,
			"is_crit": false,
			"crit_title": "GLANCING HIT",
			"element": "normal",
			"new_streak": 0,
			"bonus_text": "Wrong calculation! Glancing blow.",
			"counter_damage": maxi(3, int(base_damage * 0.3)) # Penalty counter damage taken
		}
		
	var new_streak = current_streak + 1
	var time_ratio = clampf(time_spent / maxf(time_limit, 1.0), 0.0, 1.0)
	var speed_bonus = 0.0
	var speed_label = ""
	
	if time_ratio <= 0.35:
		speed_bonus = 0.4 # Swift calculation bonus!
		speed_label = "⚡ LIGHTNING SPEED! (+40%)"
	elif time_ratio <= 0.65:
		speed_bonus = 0.2
		speed_label = "✨ QUICK SOLVE! (+20%)"
		
	var streak_multiplier = 1.4 # Base correct bonus (+40%)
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
