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
# Simulasikan while: mulai dari energy awal, kurangi tiap iterasi sampai
# kondisi berhenti (energy > batas) tidak lagi benar.
# Kembalikan JUMLAH iterasi yang terjadi (berapa langkah gear/tali bergerak).
static func evaluate_level6(energy_awal: int, batas: int, pengurangan: int) -> int:
	var energy := energy_awal
	var langkah := 0
	var max_iterasi := 100   # guard anti-infinite loop

	# ini menjalankan while yang sama seperti yang pemain susun di panel:
	# while energy > batas: energy -= pengurangan
	while energy > batas and langkah < max_iterasi:
		energy -= pengurangan
		langkah += 1

	return langkah   # controller pakai ini untuk gerakkan gear/tali sekian langkah
	
# LEVEL 7 — Function: terjemahkan tiap pilihan jadi kode aksi.
# Bukan menilai benar/salah — dunia yang menunjukkan akibatnya.
# Mengembalikan array kode aksi yang controller jalankan.

static func evaluate_level7(choices: Array) -> Array:
	var actions: Array = []
	match choices[0]:
		"danger = False": actions.append("disable_danger")
		"danger = True": actions.append("enable_danger")
		"danger = 100": actions.append("invalid")   # 100 is not a boolean
		_: actions.append("invalid")
	match choices[1]:
		"change.tile(\"snowman\")": actions.append("tile_snowman")
		"change.tile(\"platform \")": actions.append("tile_platform")
		"remove_platform()": actions.append("remove_platform")
		_: actions.append("invalid")
	return actions
	
# LEVEL 9 — Function with parameters: translate chosen values into movement.
static func evaluate_level9(value_1: int, value_2: int) -> Vector2i:
	# value_1 dan value_2 adalah nilai parameter yang dipilih pemain
	# controller yang menentukan mana horizontal/vertical sesuai urutan platform
	return Vector2i(value_1, value_2)
