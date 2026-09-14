class_name Rule
extends RefCounted

enum Condition { SENSOR_RED, SENSOR_BLUE }
enum Action { ACTIVATE, DEACTIVATE }

var condition: Condition
var then_action: Action
var else_action: Action

func to_pseudocode() -> String:
	var cond_text := "sensor == %s" % Condition.keys()[condition]
	return "if %s:\n    %s\nelse:\n    %s" % [
		cond_text,
		Action.keys()[then_action].to_lower(),
		Action.keys()[else_action].to_lower(),
	]
