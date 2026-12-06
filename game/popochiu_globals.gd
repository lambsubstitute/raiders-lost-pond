extends Node
## Game-wide puzzle state. Popochiu saves and restores every script variable here.
##
## Kettle pond chain: find the bucket -> fill it at the pond -> cool the hopping pebble ->
## bag it -> streak test -> the President phones.
## Museum chain: find three crystals -> scratch-test them -> fill the Mohs display -> the shutter
## lifts -> Gneiss's desk -> the Sniffer -> find the quartz (not the Iceland spar) -> power the
## Sniffer -> Sniffer on the globe -> Iceland.
## Iceland chain: beat Grumbold's rock-knowledge battle -> ice axe -> into the cave -> chip the
## diary page out of the ash layers -> the eruption password -> the mountain stands up.
## Lair chain: Gneiss gloats -> the map (he's marching on Beth's pond, the antidote) -> three
## rock types into the Rock Cycle Lock -> the lever stops the mountain beside the pond.
## Finale chain: core the pond -> hand lens on the core, find the Ice Age layer -> cut the clay
## out with the penknife -> give it to Bertie, who bowls it into the cannon -> the end.

const SAVE_SLOT := 1

var intro_seen := false        # watched the crisis room and the pond arrival
var pebble_seen := false       # tried to grab the hopping pebble at least once
var bucket_found := false      # took the old bucket from the reeds
var pebble_calm := false       # cooled the pebble with icy pond water
var pebble_bagged := false     # picked the calm pebble up
var streak_done := false       # did the streak test: rainbow glitter, neutrinos
var slice_done := false        # the President phoned; end of the first slice
var hint_level := 0            # how many hints Bertie has given for the current step
var hint_step := ""            # the step those hints were for
var pun_index := 0             # next of Bertie's rock puns, so he never repeats himself too soon

var museum_intro := false      # met the Curator; got the coin and penknife
var milky_taken := false       # picked up the loose crystals in the Grand Hall
var purple_taken := false
var clear_taken := false
var mohs_mask := 0             # crystals back in the display: 1 gypsum, 2 fluorite, 4 quartz
var shutter_up := false        # display complete; the lab door is open
var lab_visited := false
var gneiss_known := false      # read the desk: Dr Igneous Gneiss used to work here
var sniffer_seen := false      # found the dead Sniffer and its "runs on quartz" note
var spar_seen := false         # saw the double image through the Iceland spar
var quartz_point_taken := false
var sniffer_powered := false
var museum_done := false       # the Sniffer pointed to Iceland; end of the museum level
var glacier_intro := false     # landed in Iceland
var battle_won := false        # beat Grumbold in the rock-knowledge battle; got the ice axe
var cave_seen := false
var page_taken := false        # chipped Gneiss's diary page out of the ash layers
var gneiss_heard := false      # Gneiss jeered over the intercom
var door_open := false         # gave the keypad the right eruption
var iceland_done := false      # the mountain stood up; end of the Iceland level
var lair_intro := false        # met Dr Gneiss in his walking mountain
var map_seen := false          # the map: the mountain is marching on Beth's pond, the antidote
var basalt_taken := false
var sandstone_taken := false
var gneiss_rock_taken := false
var lock_mask := 0             # Rock Cycle Lock sockets filled: 1 igneous, 2 sedimentary, 4 metamorphic
var mountain_stopped := false  # pulled the lever: end of the lair level
var finale_intro := false      # back at the pond, Gneiss's cannon charging
var core_taken := false        # cored the pond right to the bottom
var varves_read := false       # found the Ice Age clay at the bottom of the core
var clay_taken := false        # cut the clay out with the penknife
var antidote_fired := false    # Bertie bowled the clay into the cannon: the end of the game
var entry := ""                # which door Beth just came through ("lab"), for where she appears


func _ready() -> void:
	var test := OS.get_environment("RLP_TEST")
	if test != "" and ResourceLoader.exists("res://tests/%s_test.gd" % test):
		add_child(load("res://tests/%s_test.gd" % test).new())


## Which puzzle step Beth is on, for Bertie's hints.
func current_step() -> String:
	if antidote_fired:
		return "done"
	if mountain_stopped:
		return finale_step()
	if iceland_done:
		return lair_step()
	if museum_done:
		return iceland_step()
	if slice_done:
		return museum_step()
	if streak_done:
		return "done"
	if pebble_bagged:
		return "streak"
	if pebble_calm:
		return "bag"
	if I.is_item_in_inventory("BucketOfWater"):
		return "cool"
	if bucket_found:
		return "fill"
	if pebble_seen:
		return "bucket"
	return "look"


func museum_step() -> String:
	for c in ["CrystalMilky", "CrystalPurple", "CrystalClear"]:
		if I.is_item_in_inventory(c):
			return "test"
	for c in ["Gypsum", "Fluorite", "Quartz"]:
		if I.is_item_in_inventory(c):
			return "case"
	if not shutter_up:
		return "crystals"
	if not lab_visited:
		return "go_lab"
	if not gneiss_known:
		return "lab"
	if not sniffer_seen:
		return "sniffer"
	if not quartz_point_taken:
		return "spar"
	if not sniffer_powered:
		return "power"
	if not I.is_item_in_inventory("Sniffer"):
		return "take"
	return "globe"


func iceland_step() -> String:
	if not battle_won:
		return "gnome"
	if not cave_seen:
		return "enter_cave"
	if not page_taken:
		return "page"
	return "password"


func lair_step() -> String:
	if not map_seen:
		return "map"
	for r in ["Basalt", "Sandstone", "GneissRock"]:
		if I.is_item_in_inventory(r):
			return "lock"
	if lock_mask != 7:
		return "rocks"
	return "lever"


func finale_step() -> String:
	if not core_taken:
		return "core"
	if not varves_read:
		return "read"
	if not clay_taken:
		return "cut"
	return "bowl"


## Saves after each puzzle step so Beth can close the laptop and carry on later.
func autosave() -> void:
	if OS.get_environment("RLP_TEST") != "":
		return  # tests never touch the real save
	E.save_game(SAVE_SLOT, "Raiders of the Lost Pond")
