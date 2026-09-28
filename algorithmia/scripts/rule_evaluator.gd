class_name RuleEvaluator
extends RefCounted

# Lvl 1 (if/else)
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

# Lvl 2 (if and else have different actions only one can lead to the flag)
static func evaluate_level2(chosen_condition: String, world_state: bool) -> String:
	var condition_result: bool
	match chosen_condition:
		"lever.is_right == True":
			condition_result = (world_state == true)    # benar jika lever ke kanan
		"lever.is_right == False":
			condition_result = (world_state == false)   # benar jika lever ke kiri
		_:
			condition_result = false
	# if correct the left platform (correct one) will open
	if condition_result:
		return "kiri"
	else:
		return "kanan"

# Lvl 3 (teaching AND)
# 1. if levers state is same with condition
# 2. if the action is correct the platform will lead to the flag
static func evaluate_level3(actions: Array, state_a: bool, state_b: bool) -> bool:
	var condition_met := (state_a == true) and (state_b == false)
	var has_rotate := "platform.rotate(-180)" in actions
	var has_move := "platform.move_to(500)" in actions
	var actions_correct := has_rotate and has_move

	return condition_met and actions_correct

static func _eval_lever(condition: String, state_is_right: bool) -> bool:
	match condition:
		"lever_A.is_right", "lever_B.is_right":
			return state_is_right == true      # if lever right true 
		"lever_A.is_left", "lever_B.is_left":
			return state_is_right == false     # if lever left true
		_:
			return false

# Lvl 4 (loop)
static func evaluate_level4(times: int, notch_angle: float) -> float:
	# total rotasi = jumlah pengulangan × sudut per takik
	return times * notch_angle
	
# Lvl 5 — Loop: terjemahkan jumlah putaran jadi total rotasi.
# Dunia yang menentukan menang (platform di posisi bisa dilewati), bukan evaluator.
static func evaluate_level5(times: int) -> float:
	return times * 90.0   # tiap putaran 90 derajat
	
# Lvl 6 — While loop combined with energy variable
# Simulasikan while: mulai dari energi awal, kurangi tiap iterasi sampai
# kondisi berhenti (energi > batas) tidak lagi benar.
# Kembalikan JUMLAH iterasi yang terjadi (berapa langkah gear/tali bergerak).
static func evaluate_level6(energi_awal: int, batas: int, pengurangan: int) -> int:
	var energi := energi_awal
	var langkah := 0
	var max_iterasi := 100   # guard anti-infinite loop

	# ini menjalankan while yang sama seperti yang pemain susun di panel:
	# while energi > batas: energi -= pengurangan
	while energi > batas and langkah < max_iterasi:
		energi -= pengurangan
		langkah += 1

	return langkah   # controller pakai ini untuk gerakkan gear/tali sekian langkah
