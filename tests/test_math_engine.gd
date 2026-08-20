extends SceneTree

const MathEngineClass = preload("res://scripts/math_engine.gd")

func _init() -> void:
	print("--- TESTING MATH ENGINE ---")
	
	for tier in [MathEngineClass.DifficultyTier.ADD_SUB, MathEngineClass.DifficultyTier.MULT_DIV, MathEngineClass.DifficultyTier.ORDER_OF_OPS, MathEngineClass.DifficultyTier.ALGEBRA]:
		var name_str = MathEngineClass.TIER_NAMES[tier]
		print("\nTesting Tier: %s" % name_str)
		
		for i in range(5):
			var prob = MathEngineClass.generate_problem(tier)
			print("  [Q%d] %s => Ans: %d | Choices: %s | CorrectIdx: %d" % [i+1, prob["question"], prob["answer"], str(prob["choices"]), prob["correct_index"]])
			assert(prob["choices"].size() == 4, "Choices must have exactly 4 items")
			assert(prob["choices"][prob["correct_index"]] == prob["answer"], "Correct index must match answer")
			
			# Check unique choices
			var unique_choices = {}
			for c in prob["choices"]:
				unique_choices[c] = true
			assert(unique_choices.size() == 4, "All 4 choices must be unique")
			
	print("\nTesting Combat Outcome Evaluation...")
	var normal_res = MathEngineClass.evaluate_combat_outcome(20, true, 2.0, 10.0, 0)
	print("  Normal Correct: Damage=%d, Mult=%.2f, Title=%s" % [normal_res["damage"], normal_res["multiplier"], normal_res["crit_title"]])
	assert(normal_res["damage"] > 20, "Correct answer must deal increased damage")
	
	var flame_res = MathEngineClass.evaluate_combat_outcome(20, true, 1.5, 10.0, 1)
	print("  Streak 2 (Fire): Damage=%d, Mult=%.2f, Title=%s" % [flame_res["damage"], flame_res["multiplier"], flame_res["crit_title"]])
	assert(flame_res["multiplier"] >= 2.0, "Streak 2 must have at least 2.0x multiplier")
	
	var thunder_res = MathEngineClass.evaluate_combat_outcome(20, true, 1.0, 10.0, 2)
	print("  Streak 3 (Thunder): Damage=%d, Mult=%.2f, Title=%s" % [thunder_res["damage"], thunder_res["multiplier"], thunder_res["crit_title"]])
	assert(thunder_res["multiplier"] >= 2.8, "Streak 3 must have at least 2.8x multiplier")
	
	var wrong_res = MathEngineClass.evaluate_combat_outcome(20, false, 5.0, 10.0, 2)
	print("  Wrong Answer: Damage=%d, Counter=%d, NewStreak=%d" % [wrong_res["damage"], wrong_res["counter_damage"], wrong_res["new_streak"]])
	assert(wrong_res["damage"] < 20, "Wrong answer should result in glancing blow")
	assert(wrong_res["new_streak"] == 0, "Wrong answer must reset streak")
	
	print("\nALL MATH ENGINE TESTS PASSED SUCCESSFULLY!")
	quit(0)
