class_name RuleEvaluator
extends RefCounted

static func evaluate(chosen_condition: String, world_state: bool) -> float:
	var condition_result: bool
	match chosen_condition:
		"button.is_pressed == True":
			condition_result = (world_state == true)
		"button.is_pressed == False":
			condition_result = (world_state == false)
		"10 > 50":
			condition_result = false
		_:
			condition_result = false

	if condition_result:
		return 200.0   
	else:
		return 0   
