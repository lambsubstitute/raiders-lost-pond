@tool
extends EditorPlugin
## One-shot scaffolder: `godot --headless --editor --path . -- --rlp-bootstrap`.
## Creates the GUI template, rooms, characters, items, hotspots and props via Popochiu's own
## factories, then quits. Safe to re-run: skips anything that already exists.

const ROOMS := {
	"Title": {"main": true, "hotspots": ["Start"], "props": []},
	"CrisisRoom": {"main": false, "hotspots": ["WorldMap"], "props": []},
	"KettlePond": {
		"main": false,
		"hotspots": ["Pond", "Erratic", "CoreRig", "Sign", "Reeds"],
		"props": ["Pebble", "Bucket"],
	},
	"GrandHall": {
		"main": false,
		"hotspots": ["Reception", "GiftShop", "Geode", "Meteorite", "Cafe", "PlantPot", "LabDoor"],
		"props": ["Ichthyosaur", "MohsCase", "Shutter", "CrystalMilky", "CrystalPurple", "CrystalClear"],
	},
	"BackLab": {
		"main": false,
		"hotspots": ["HallDoor", "Desk", "Microscope", "RockSaw", "Seismograph", "Globe"],
		"props": ["Sniffer", "TrayQuartz", "TraySpar"],
	},
	"Glacier": {
		"main": false,
		"hotspots": ["CaveMouth", "Esker", "Erratic", "River", "Helicopter", "Volcano"],
		"props": [],
	},
	"IceCave": {
		"main": false,
		"hotspots": ["CaveExit", "AshLayers", "Fumarole", "Icicles"],
		"props": ["FrozenPage", "SteelDoor"],
	},
	"Lair": {
		"main": false,
		"hotspots": ["Hatch", "Columns", "MapScreen", "Window", "Cannon", "Desk"],
		"props": ["Basalt", "Sandstone", "GneissRock", "LockPanel", "Lever"],
	},
	"PondFinale": {
		"main": false,
		"hotspots": ["Pond", "Erratic", "CoreRig", "Sign", "Reeds", "Mountain"],
		"props": ["CoreTable"],
	},
}
const CHARACTERS := {"Beth": true, "Bertie": false, "President": false, "Aide": false, "Curator": false, "Grumbold": false, "Gneiss": false}
const ITEMS := [
	"RockHammer", "HandLens", "StreakPlate", "Apple", "Bucket", "BucketOfWater", "Pebble",
	"Coin", "Penknife", "CrystalMilky", "CrystalPurple", "CrystalClear", "Gypsum", "Fluorite", "Quartz",
	"QuartzPoint", "Sniffer", "IceAxe", "DiaryPage", "Basalt", "Sandstone", "GneissRock", "IceAgeClay",
]
const PopochiuGuiTemplatesHelper = preload(
	"res://addons/popochiu/editor/helpers/popochiu_gui_templates_helper.gd"
)


func _enter_tree() -> void:
	if not OS.get_cmdline_user_args().has("--rlp-bootstrap"):
		return
	_run.call_deferred()


func _wait(t := 0.5) -> void:
	await get_tree().create_timer(t).timeout


func _run() -> void:
	await _wait(3.0)
	print("[rlp] bootstrap start")

	if not PopochiuResources.is_gui_set():
		PopochiuResources.set_data_value("setup", "done", true)
		ProjectSettings.set_setting(PopochiuResources.DISPLAY_WIDTH, 1280)
		ProjectSettings.set_setting(PopochiuResources.DISPLAY_HEIGHT, 720)
		ProjectSettings.set_setting(PopochiuResources.TEST_WIDTH, 1280)
		ProjectSettings.set_setting(PopochiuResources.TEST_HEIGHT, 720)
		ProjectSettings.set_setting(PopochiuResources.STRETCH_MODE, "canvas_items")
		ProjectSettings.set_setting(PopochiuResources.STRETCH_ASPECT, "keep")
		PopochiuConfig.set_pixel_art_textures(false)
		ProjectSettings.save()
		var done := [false]
		await PopochiuGuiTemplatesHelper.copy_gui_template(
			"Simple Click High Res",
			func(p, m): print("[rlp] gui %s%% %s" % [p, m]),
			func(): done[0] = true
		)
		while not done[0]:
			await _wait(0.2)
		print("[rlp] gui done")

	for c in CHARACTERS:
		if not DirAccess.dir_exists_absolute("res://game/characters/%s" % c.to_snake_case()):
			print("[rlp] character ", c, " -> ", PopochiuCharacterFactory.new().create(c, CHARACTERS[c]))
			await _wait()

	for it in ITEMS:
		if not DirAccess.dir_exists_absolute("res://game/inventory_items/%s" % it.to_snake_case()):
			print("[rlp] item ", it, " -> ", PopochiuInventoryItemFactory.new().create(it))
			await _wait()

	for r in ROOMS:
		var dir := "res://game/rooms/%s" % r.to_snake_case()
		var scene_path := "%s/room_%s.tscn" % [dir, r.to_snake_case()]
		if not FileAccess.file_exists(scene_path):
			print("[rlp] room ", r, " -> ", PopochiuRoomFactory.new().create(r, ROOMS[r].main))
			await _wait()
		EditorInterface.open_scene_from_path(scene_path)
		await _wait()
		var room: PopochiuRoom = EditorInterface.get_edited_scene_root()
		if not room or room.scene_file_path != scene_path:
			push_error("[rlp] could not open %s, skipping its objects" % scene_path)
			continue
		if not room.has_node("WalkableAreas/Floor"):
			var wp := PopochiuWalkableAreaFactory.PopochiuWalkableAreaFactoryParam.new()
			wp.obj_name = "Floor"
			wp.room = room
			print("[rlp]  walkable Floor -> ", PopochiuWalkableAreaFactory.new().create(wp))
			await _wait()
		for h in ROOMS[r].hotspots:
			if not room.has_node("Hotspots/%s" % h):
				var hp := PopochiuHotspotFactory.PopochiuHotspotFactoryParam.new()
				hp.obj_name = h
				hp.room = room
				print("[rlp]  hotspot ", h, " -> ", PopochiuHotspotFactory.new().create(hp))
				await _wait()
		for p in ROOMS[r].props:
			if not room.has_node("Props/%s" % p):
				var pp := PopochiuPropFactory.PopochiuPropFactoryParam.new()
				pp.obj_name = p
				pp.room = room
				pp.is_interactive = true
				print("[rlp]  prop ", p, " -> ", PopochiuPropFactory.new().create(pp))
				await _wait()
		EditorInterface.save_scene()
		await _wait()

	await _wait(1.0)
	print("[rlp] bootstrap done")
	get_tree().quit()
