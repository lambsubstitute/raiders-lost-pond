extends "res://tests/test_base.gd"
## Bertie's hint button: hints first, and once he has given the answer, a rock pun before it.


func run() -> void:
	Globals.intro_seen = true
	R.goto_room("KettlePond")
	await until(func(): return R.current and R.current.script_name == "KettlePond" and R.current.is_current, 20.0)
	await wait(1.0)
	var hints: int = C.Bertie.HINTS["look"].size()
	for n in hints:
		await C.Bertie.give_hint()
	check(Globals.pun_index == 0, "no puns while there are still hints to give")
	await C.Bertie.give_hint()
	check(Globals.pun_index == 1, "a pun once the full answer has been given")
	await C.Bertie.give_hint()
	check(Globals.pun_index == 2, "the next click gives the next pun")
