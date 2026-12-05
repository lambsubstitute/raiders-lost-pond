@tool
extends "res://addons/popochiu/engine/interfaces/i_character.gd"

# classes ----
const PCBeth := preload("res://game/characters/beth/character_beth.gd")
const PCBertie := preload("res://game/characters/bertie/character_bertie.gd")
const PCPresident := preload("res://game/characters/president/character_president.gd")
const PCAide := preload("res://game/characters/aide/character_aide.gd")
const PCCurator := preload("res://game/characters/curator/character_curator.gd")
const PCGrumbold := preload("res://game/characters/grumbold/character_grumbold.gd")
const PCGneiss := preload("res://game/characters/gneiss/character_gneiss.gd")
# ---- classes

# nodes ----
var Beth: PCBeth : get = get_Beth
var Bertie: PCBertie : get = get_Bertie
var President: PCPresident : get = get_President
var Aide: PCAide : get = get_Aide
var Curator: PCCurator : get = get_Curator
var Grumbold: PCGrumbold : get = get_Grumbold
var Gneiss: PCGneiss : get = get_Gneiss
# ---- nodes

# functions ----
func get_Beth() -> PCBeth: return get_runtime_character("Beth")
func get_Bertie() -> PCBertie: return get_runtime_character("Bertie")
func get_President() -> PCPresident: return get_runtime_character("President")
func get_Aide() -> PCAide: return get_runtime_character("Aide")
func get_Curator() -> PCCurator: return get_runtime_character("Curator")
func get_Grumbold() -> PCGrumbold: return get_runtime_character("Grumbold")
func get_Gneiss() -> PCGneiss: return get_runtime_character("Gneiss")
# ---- functions

