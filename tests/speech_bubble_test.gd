extends "res://tests/test_base.gd"
## The speech bubble is measured with the speech font, so the text always fits inside it.

const LINES := [
	"Hmm. Interesting.",
	"Rainbow glitter again. Still impossible.",
	"Streak test. Scrape the rock across unglazed porcelain and look at the colour of its powder.",
	"Tiny particles that zoom straight through everything. Billions are going through you right now.",
]


func run() -> void:
	Globals.intro_seen = true
	R.goto_room("KettlePond")
	await until(func(): return R.current and R.current.script_name == "KettlePond" and R.current.is_current, 20.0)
	await wait(1.0)
	var dlg: PopochiuDialogText = get_tree().root.find_children("*", "PopochiuDialogText", true, false)[0]
	var lbl: RichTextLabel = dlg.rich_text_label
	for line in LINES:
		C.player.say(line)
		await until(func(): return dlg.modulate.a > 0.0, 5.0)
		await get_tree().process_frame
		await get_tree().process_frame
		var bubble: Rect2 = dlg._bubble_rect()
		var text := Rect2(lbl.position, Vector2(lbl.size.x, lbl.get_content_height()))
		check(lbl.size.x < 560.0, "label is no wider than the wrap width: %s" % line.left(24))
		check(lbl.get_content_height() <= lbl.size.y + 2.0,
			"measured height fits the text (%d <= %d): %s" % [lbl.get_content_height(), lbl.size.y, line.left(24)])
		check(bubble.encloses(text), "bubble encloses the text: %s" % line.left(24))
		check(bubble.position.x >= 0.0 and bubble.end.x <= 1280.0 and bubble.position.y >= 0.0,
			"bubble stays on screen: %s" % line.left(24))
		await until(func(): return dlg.modulate.a == 0.0, 10.0)
		await wait(0.2)
