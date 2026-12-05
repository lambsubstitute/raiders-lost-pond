@tool
extends "res://addons/popochiu/engine/interfaces/i_room.gd"

# classes ----
const PRTitle := preload("res://game/rooms/title/room_title.gd")
const PRCrisisRoom := preload("res://game/rooms/crisis_room/room_crisis_room.gd")
const PRKettlePond := preload("res://game/rooms/kettle_pond/room_kettle_pond.gd")
# ---- classes

# nodes ----
var Title: PRTitle : get = get_Title
var CrisisRoom: PRCrisisRoom : get = get_CrisisRoom
var KettlePond: PRKettlePond : get = get_KettlePond
# ---- nodes

# functions ----
func get_Title() -> PRTitle: return get_runtime_room("Title")
func get_CrisisRoom() -> PRCrisisRoom: return get_runtime_room("CrisisRoom")
func get_KettlePond() -> PRKettlePond: return get_runtime_room("KettlePond")
# ---- functions

