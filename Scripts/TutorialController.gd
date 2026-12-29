extends Node2D
const UI = preload("res://Scripts/AdventureUI.gd")
var step: int = 0
var lesson: CanvasLayer
var objective: Label
var double_jumped: bool = false
var practice_done: bool = false
var enemy_done: bool = false
var water_done: bool = false
var finishing: bool = false
var retry_position := Vector2.ZERO
@onready var player = $Player

func _ready():
	var hud = CanvasLayer.new()
	hud.layer = 3
	add_child(hud)
	var box = UI.panel(Color("15362cdb"),14)
	box.position = Vector2(18,14)
	box.size = Vector2(350,76)
	hud.add_child(box)
	var column = VBoxContainer.new()
	box.add_child(column)
	column.add_child(UI.label("Eğitim Bölümü",18,UI.CREAM))
	objective = UI.label("Pofuduk ile tanış",15,UI.MUTED)
	column.add_child(objective)
	var pause = UI.button("Ⅱ",pause_game,false,35)
	pause.position = Vector2(1080,580)
	pause.size = Vector2(54,40)
	hud.add_child(pause)
	call_deferred("show_lesson","Kış gelmeden…","Pofuduk'un havuç toplamasına yardım et. A / D ile yürü; önce sağdaki havuca ilerle.","Başla")

func is_lesson_open() -> bool:
	return is_instance_valid(lesson)

func _physics_process(_delta):
	if is_lesson_open() or player.respawning or finishing:
		return
	var x: float = player.position.x
	if step == 0 and x >= 432:
		step = 1
		checkpoint(432)
		objective.text = "Dikenin üzerinden atla"
		show_lesson("Dikkat, diken!","Boşluk tuşuyla zıpla ve dikenin üzerinden geç. Dokunursan bu alıştırmanın başına dönersin.")
	elif step == 1 and x >= 800:
		step = 2
		checkpoint(816)
		objective.text = "İlk düşmanın üzerinden geç"
		show_lesson("Önce üzerinden atla","Bu düşmana yandan dokunma. Boşluk ile üzerinden atlayıp diğer tarafa geç.")
	elif step == 2 and x >= 1250:
		step = 3
		checkpoint(1296)
		objective.text = "Çift zıplayıp üstteki havucu al"
		show_lesson("Bir zıplama daha!","Havadayken Boşluk'a bir kez daha basabilirsin. Çift zıplayıp yüksek platformdaki havucu al.")
	elif step == 3:
		if player.jumps_used == 2:
			double_jumped = true
		if double_jumped and not is_instance_valid(get_node_or_null("Coins/PracticeCarrot")):
			practice_done = true
			step = 4
			checkpoint(1904)
			objective.text = "Düşmanın üstüne iki kez bas · 0/2"
			show_lesson("İki vuruşta yenilir","Şimdi düşmanın gövdesinin üstüne iki kez in. Her vuruşta yukarı sekersin; ikinci inişinde düşman yok olur.")
		elif x > 1824:
			retry_position = Vector2(1296,444)
			show_lesson("Havucu unutma","Çift zıplamayı dene ve yüksek platformdaki havucu al. Sonra devam edebilirsin.","Tekrar dene")
	elif step == 4:
		var enemy = get_node_or_null("PracticeEnemy")
		if not is_instance_valid(enemy) or enemy.defeated:
			enemy_done = true
			objective.text = "Harika! Suya doğru ilerle"
			if x >= 2432:
				step = 5
				checkpoint(2480)
				objective.text = "Suya düşmeden karşıya geç"
				show_lesson("Son alıştırma: su","Su ve ateş tehlikelidir. Suya düşmeden taşın üzerinden geç; gerekirse çift zıpla.")
		else:
			objective.text = "Düşmanın üstüne iki kez bas · %d/2" % enemy.stomp_count
			if x > 2400:
				retry_position = Vector2(1904,444)
				show_lesson("Birlikte deneyelim","Bu düşmanı yenerek devam et. Gövdesinin herhangi bir yerinin üstüne toplam iki kez in.","Tekrar dene")
	elif step == 5 and x > 2944:
		water_done = true
		step = 6
		checkpoint(3024)
		objective.text = "Hazırsın! Sağdaki yuvaya ulaş"

func checkpoint(x: float):
	$Level/SpawnPoint.position = Vector2(x,444)

func confirm_finish(_body):
	if finishing or is_lesson_open() or not (practice_done and enemy_done and water_done):
		return
	finishing = true
	show_lesson("Hazırsın!","Artık Pofuduk ile kış hazırlığına başlayabilirsin. Orman bölümü açıldı.","Tamam")

func show_lesson(title: String, text: String, button_text: String = "Devam"):
	if is_lesson_open():
		return
	lesson = CanvasLayer.new()
	lesson.name = "TutorialLesson"
	lesson.layer = 30
	lesson.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(lesson)
	var root = Control.new()
	lesson.add_child(root)
	var stage = UI.stage(root,AdventureFlow.BACKGROUNDS[0])
	# Keep the playfield visible behind the short instruction card.
	root.get_child(0).hide()
	root.get_child(1).color = Color(0.02,0.08,0.05,0.16)
	var card = UI.panel(Color("18362df5"),20)
	stage.add_child(card)
	UI.place(card,Vector2(216,110),Vector2(720,0))
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	card.add_child(column)
	column.add_child(UI.label("EĞİTİM · %d / 6" % mini(step+1,6),13,UI.AMBER))
	column.add_child(UI.label(title,27,UI.CREAM))
	column.add_child(UI.paragraph(text,19,UI.CREAM))
	var button = UI.button(button_text,continue_lesson,true,42)
	button.name = "ContinueButton"
	column.add_child(button)
	button.grab_focus()
	get_tree().paused = true

func continue_lesson():
	if not is_lesson_open():
		return
	lesson.queue_free()
	lesson = null
	Input.action_release("Jump")
	if retry_position != Vector2.ZERO:
		player.position = retry_position
		player.velocity = Vector2.ZERO
		retry_position = Vector2.ZERO
	get_tree().paused = false
	if finishing:
		AdventureFlow.complete_tutorial()

func pause_game():
	var event = InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	AdventureFlow._unhandled_key_input(event)
