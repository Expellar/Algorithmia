extends Control

@onready var tree: Tree = $MainVBox/HBoxContainer/LeftPanel/ConceptTree
@onready var entry_title: Label = $MainVBox/HBoxContainer/PanelContainer/RightPanel/EntryTitle
@onready var entry_content: RichTextLabel = $MainVBox/HBoxContainer/PanelContainer/RightPanel/EntryContent
@onready var back_button: Button = $MainVBox/BackButton

const ENTRIES := {
	1: {
		"concept": "If-Else",
		"title": "Level 1 — Pengenalan If-Else",
		"content": "[b]If-else[/b] adalah cara program membuat keputusan.\n\nProgram memeriksa sebuah [b]kondisi[/b]. Jika kondisi benar (True), blok if dijalankan. Jika salah (False), blok else yang dijalankan.\n\n[code]if kondisi:\n    lakukan_ini()\nelse:\n    lakukan_itu()[/code]\n\nDi level ini, kondisi menentukan apakah platform turun menjadi jembatan. Komputer menjalankan perintah persis seperti yang kamu tulis — jika kondisimu keliru, platform bergerak ke tempat yang salah.",
	},
	2: {
		"concept": "If-Else",
		"title": "Level 2 — Membaca Keadaan",
		"content": "Kondisi tidak selalu bernilai tetap. Dapat bergantung pada [b]keadaan[/b] di dunia.\n\nLever punya dua kondisi: [code]lever.is_active[/code] bernilai [b]True[/b] saat lever menyala (berwarna hijau), dan [code]lever.is_off[/code] bernilai [b]True[/b] saat lever mati (berwarna merah).\n\nKamu harus membaca keadaan lever lebih dulu, baru memilih kondisi yang cocok. Cabang else di sini bukan sekadar 'gagal' — ia menghasilkan akibat nyata yang berbeda.",
	},
	3: {
		"concept": "If-Else",
		"title": "Level 3 — Kondisi Majemuk (and)",
		"content": "Kadang satu kondisi tidak cukup. Dengan [code]and[/code], kamu menggabungkan [b]dua kondisi[/b].\n\n[code]if A and B:[/code]\n\nBlok ini hanya dijalankan jika [b]A benar DAN B benar[/b]. Jika salah satu saja salah, seluruh kondisi menjadi salah.\n\nAda juga [code]or[/code], yang benar jika [b]salah satu[/b] kondisi benar. Di level ini kamu mengatur dua lever agar keduanya memenuhi kondisi.",
	},
	4: {
		"concept": "Loop",
		"title": "Level 4 — Pengenalan Loop (for)",
		"content": "[b]Loop[/b] mengulang perintah tanpa harus menulisnya berkali-kali.\n\n[code]for i in range(N):\n    lakukan_sesuatu()[/code]\n\n[code]range(N)[/code] mengulang blok sebanyak [b]N[/b] kali. Jadi [code]range(3)[/code] menjalankan perintah 3 kali.\n\nDi level ini, gear berputar satu langkah tiap pengulangan. Isi jumlah yang tepat — terlalu sedikit atau terlalu banyak sama-sama gagal.",
	},
	5: {
		"concept": "Loop",
		"title": "Level 5 — Ketepatan Loop",
		"content": "Loop berguna, tapi jumlah yang tepat itu penting.\n\nTiap pengulangan menghasilkan perubahan tetap (misalnya gear berputar 90 derajat). Hasil akhir = jumlah pengulangan × perubahan per langkah.\n\nHati-hati: sebagian posisi [b]terlihat[/b] benar tetapi sebenarnya tidak bisa dilewati. Pikirkan hasil akhirnya, bukan hanya yang terlihat.",
	},
	6: {
		"concept": "Loop",
		"title": "Level 6 — Loop dengan Kondisi (while)",
		"content": "Berbeda dari [code]for[/code] yang mengulang sejumlah tertentu, [code]while[/code] mengulang [b]selama[/b] kondisinya masih benar.\n\n[code]while energi > 0:\n    gear.putar()\n    energi = energi - 1[/code]\n\nLoop berhenti saat kondisi tidak lagi benar. [b]Peringatan[/b]: jika kondisi tidak pernah tercapai, loop berjalan selamanya (infinite loop). Pastikan ada yang mengubah kondisi di dalam loop.",
	},
	7: {
		"concept": "Function",
		"title": "Level 7 — Pengenalan Function",
		"content": "[b]Function[/b] adalah sekumpulan perintah yang diberi satu nama.\n\nKamu membuatnya dengan [code]def[/code]:\n\n[code]def nama_function():\n    perintah_1()\n    perintah_2()[/code]\n\nUntuk menjalankannya, kamu [b]memanggil[/b] namanya: [code]nama_function()[/code].\n\nFunction berguna agar kamu tidak menulis perintah yang sama berulang kali — cukup tulis sekali, panggil kapan saja.",
	},
	8: {
		"concept": "Function",
		"title": "Level 8 — Memanggil Function & Urutan",
		"content": "Satu function bisa [b]memanggil function lain[/b] di dalamnya.\n\n[code]def activate():\n    raise_gate()\n    lock()[/code]\n\nYang penting: [b]urutan[/b] pemanggilan menentukan hasil. Menjalankan [code]raise_gate()[/code] lalu [code]lock()[/code] berbeda hasilnya dari sebaliknya.\n\nKomputer menjalankan perintah dari atas ke bawah, satu per satu. Urutan yang salah bisa membuat seluruh proses gagal.",
	},
	9: {
		"concept": "Function",
		"title": "Level 9 — Parameter",
		"content": "[b]Parameter[/b] membuat function fleksibel — satu function bisa memberi hasil berbeda tergantung nilai yang diberikan.\n\n[code]def move(distance):\n    platform.x = platform.x + distance[/code]\n\nKata [code]distance[/code] di dalam kurung adalah parameter. Saat kamu memanggil [code]move(100)[/code], angka 100 masuk sebagai [code]distance[/code].\n\nNilai [b]positif[/b] bergerak ke kanan/bawah, [b]negatif[/b] ke kiri/atas. Satu function, banyak kemungkinan hasil.",
	},
	10: {
		"concept": "Combined",
		"title": "Level 10 — Menggabungkan Semua Konsep",
		"content": "Dalam pemrograman sungguhan, [b]if-else[/b], [b]loop[/b], dan [b]function[/b] jarang berdiri sendiri. Kekuatan sebenarnya muncul saat ketiganya digabungkan.\n\n[b]Loop yang berisi keputusan[/b]\nKamu bisa mengulang sesuatu sambil membuat keputusan di tiap putaran. Di stage pertama, dua platform bergerak selama kedua lever aktif, dan tiap putaran memeriksa apakah platform sudah mencapai batas:\n[code]while lever_A and lever_B:\n    if platform.at_limit:\n        platform.reverse()\n    else:\n        platform.move()[/code]\nLoop membungkus if-else — mengulang terus, sambil memutuskan arah tiap kali.\n\n[b]Function yang menerima nilai[/b]\nDengan [b]parameter[/b], satu function bisa memberi hasil berbeda. Di stage kedua, gear diputar lewat function yang menerima sudut:\n[code]def rotate(angle):\n    gear.angle = gear.angle + angle\n\nrotate(90)[/code]\nFunction yang sama bisa memutar berapa pun, tergantung nilai yang diberikan.\n\n[b]Kondisi majemuk: and vs or[/b]\nKetika satu kondisi tidak cukup, gabungkan dengan [code]and[/code] atau [code]or[/code]. Di stage ketiga, ada tiga lever bertimer, dan loop berjalan selama masih ada yang mati:\n[code]while lever_1.is_off or lever_2.is_off or lever_3.is_off:[/code]\n[code]or[/code] bernilai benar jika [b]salah satu[/b] bagian benar, jadi loop berhenti hanya saat [b]semua[/b] lever menyala. Bandingkan dengan [code]and[/code] yang menuntut [b]semua[/b] bagian benar sekaligus. Memilih operator yang tepat menentukan kapan loop berhenti.\n\n[b]Mengapa ini penting[/b]\nHampir semua program nyata adalah gabungan konsep-konsep ini: loop yang membuat keputusan, function yang fleksibel, dan kondisi yang digabungkan. Memahami cara mereka berpadu adalah fondasi untuk menulis program sungguhan.",
	},
}
# concept structure to levels
const CONCEPT_STRUCTURE := [
	{"concept": "If-Else", "levels": [1, 2, 3]},
	{"concept": "Loop", "levels": [4, 5, 6]},
	{"concept": "Function", "levels": [7, 8, 9]},
	{"concept": "Combined", "levels": [10]},
]

func _ready() -> void:
	back_button.pressed.connect(_on_back)
	_build_tree()
	tree.item_selected.connect(_on_item_selected)
	# placeholder
	entry_title.text = "Pilih level di kiri"
	entry_content.text = ""
	print("[Enc] tree: ", tree, " | title: ", entry_title)
	print("[Enc] tree item count setelah build: ", tree.get_root())

func _build_tree() -> void:
	tree.clear()
	var root := tree.create_item() 
	tree.hide_root = true
	for concept_data in CONCEPT_STRUCTURE:
		var concept_item := tree.create_item(root)
		concept_item.set_text(0, concept_data["concept"])
		concept_item.set_selectable(0, false)
		for level_num in concept_data["levels"]:
			var level_item := tree.create_item(concept_item)
			# locked if note cleared
			if UserConfig.is_cleared(level_num):
				level_item.set_text(0, "Level %d" % level_num)
			else:
				level_item.set_text(0, "Level %d  Locked" % level_num)
			level_item.set_metadata(0, level_num)

func _on_item_selected() -> void:
	SfxManager.play("button_clicked")
	var item := tree.get_selected()
	var level_num = item.get_metadata(0)
	if level_num == null:
		return   # haeder concept

	if UserConfig.is_cleared(level_num):
		# show description
		var entry = ENTRIES.get(level_num, {})
		entry_title.text = entry.get("title", "")
		entry_content.text = entry.get("content", "")
	else:
		# locked
		entry_title.text = "???"
		entry_content.text = "Selesaikan [b]Level %d[/b] untuk membuka penjelasan ini." % level_num

func _on_back() -> void:
	SfxManager.play("button_clicked")
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
