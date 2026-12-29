extends Control
const UI = preload("res://Scripts/AdventureUI.gd")

func _ready():
	var day = maxi(1,AdventureFlow.last_completed_day)
	var stage = UI.stage(self,AdventureFlow.BACKGROUNDS[day-1])
	var panel = UI.panel(Color("17372bea"),28)
	stage.add_child(panel)
	UI.place(panel,Vector2(76,121),Vector2(1000,414))
	var chapter = UI.label("%d. GÜN TAMAMLANDI" % day,14,UI.AMBER)
	stage.add_child(chapter)
	UI.place(chapter,Vector2(108,151),Vector2(900,26))
	var headings = ["İlk sepet hazır.","Kış yaklaşıyor.","Tavşan artık güvende!"]
	var title = UI.label(headings[day-1],38,UI.CREAM,true)
	stage.add_child(title)
	UI.place(title,Vector2(106,193),Vector2(700,64))
	var stories = [
		"İlk sepet birkaç gün yeter. Pofuduk, yarın dağları aşıp mağaralara inmeli.",
		"Dağ yolu bitti. Pofuduk, kar bastırmadan buzlu mağaradaki son havuçları toplamalı.",
		"Bütün havuçları topladınız. Pofuduk kışa hazır ve artık güvende!"
	]
	var story = UI.paragraph(stories[day-1],21,UI.CREAM)
	stage.add_child(story)
	UI.place(story,Vector2(109,273),Vector2(612,93))
	var harvest = UI.label("+%d havuç   ·   Kiler: %d" % [AdventureFlow.last_harvest,AdventureFlow.pantry_total()],17,UI.AMBER)
	stage.add_child(harvest)
	UI.place(harvest,Vector2(110,384),Vector2(650,30))
	var rabbit = UI.rabbit(Vector2.ZERO)
	stage.add_child(rabbit)
	UI.place(rabbit,Vector2(798,227),Vector2(205,205))
	var back = UI.button("Tamam" if day == 3 else "Devam",AdventureFlow.go_menu,true,49)
	back.name = "BackToMenuButton"
	stage.add_child(back)
	UI.place(back,Vector2(109,451),Vector2(245,49))
	back.grab_focus()
