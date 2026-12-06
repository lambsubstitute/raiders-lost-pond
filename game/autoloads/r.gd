@tool
extends "res://addons/popochiu/engine/interfaces/i_room.gd"

# classes ----
const PRTitle := preload("res://game/rooms/title/room_title.gd")
const PRCrisisRoom := preload("res://game/rooms/crisis_room/room_crisis_room.gd")
const PRKettlePond := preload("res://game/rooms/kettle_pond/room_kettle_pond.gd")
const PRGrandHall := preload("res://game/rooms/grand_hall/room_grand_hall.gd")
const PRBackLab := preload("res://game/rooms/back_lab/room_back_lab.gd")
const PRGlacier := preload("res://game/rooms/glacier/room_glacier.gd")
const PRIceCave := preload("res://game/rooms/ice_cave/room_ice_cave.gd")
const PRLair := preload("res://game/rooms/lair/room_lair.gd")
const PRPondFinale := preload("res://game/rooms/pond_finale/room_pond_finale.gd")
# ---- classes

# nodes ----
var Title: PRTitle : get = get_Title
var CrisisRoom: PRCrisisRoom : get = get_CrisisRoom
var KettlePond: PRKettlePond : get = get_KettlePond
var GrandHall: PRGrandHall : get = get_GrandHall
var BackLab: PRBackLab : get = get_BackLab
var Glacier: PRGlacier : get = get_Glacier
var IceCave: PRIceCave : get = get_IceCave
var Lair: PRLair : get = get_Lair
var PondFinale: PRPondFinale : get = get_PondFinale
# ---- nodes

# functions ----
func get_Title() -> PRTitle: return get_runtime_room("Title")
func get_CrisisRoom() -> PRCrisisRoom: return get_runtime_room("CrisisRoom")
func get_KettlePond() -> PRKettlePond: return get_runtime_room("KettlePond")
func get_GrandHall() -> PRGrandHall: return get_runtime_room("GrandHall")
func get_BackLab() -> PRBackLab: return get_runtime_room("BackLab")
func get_Glacier() -> PRGlacier: return get_runtime_room("Glacier")
func get_IceCave() -> PRIceCave: return get_runtime_room("IceCave")
func get_Lair() -> PRLair: return get_runtime_room("Lair")
func get_PondFinale() -> PRPondFinale: return get_runtime_room("PondFinale")
# ---- functions

