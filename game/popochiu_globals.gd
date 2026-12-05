extends Node
## Game-wide puzzle state. Popochiu saves and restores every script variable here.
##
## Kettle pond chain: find the bucket -> fill it at the pond -> cool the hopping pebble ->
## bag it -> streak test -> the President phones.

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


func _ready() -> void:
	var test := OS.get_environment("RLP_TEST")
	if test != "" and ResourceLoader.exists("res://tests/%s_test.gd" % test):
		add_child(load("res://tests/%s_test.gd" % test).new())


## Which puzzle step Beth is on, for Bertie's hints.
func current_step() -> String:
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


## Saves after each puzzle step so Beth can close the laptop and carry on later.
func autosave() -> void:
	if OS.get_environment("RLP_TEST") != "":
		return  # tests never touch the real save
	E.save_game(SAVE_SLOT, "Raiders of the Lost Pond")
