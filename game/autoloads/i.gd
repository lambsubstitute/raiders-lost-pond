@tool
extends "res://addons/popochiu/engine/interfaces/i_inventory.gd"

# classes ----
const PIIRockHammer := preload("res://game/inventory_items/rock_hammer/inventory_item_rock_hammer.gd")
const PIIHandLens := preload("res://game/inventory_items/hand_lens/inventory_item_hand_lens.gd")
const PIIStreakPlate := preload("res://game/inventory_items/streak_plate/inventory_item_streak_plate.gd")
const PIIApple := preload("res://game/inventory_items/apple/inventory_item_apple.gd")
const PIIBucket := preload("res://game/inventory_items/bucket/inventory_item_bucket.gd")
const PIIBucketOfWater := preload("res://game/inventory_items/bucket_of_water/inventory_item_bucket_of_water.gd")
const PIIPebble := preload("res://game/inventory_items/pebble/inventory_item_pebble.gd")
# ---- classes

# nodes ----
var RockHammer: PIIRockHammer : get = get_RockHammer
var HandLens: PIIHandLens : get = get_HandLens
var StreakPlate: PIIStreakPlate : get = get_StreakPlate
var Apple: PIIApple : get = get_Apple
var Bucket: PIIBucket : get = get_Bucket
var BucketOfWater: PIIBucketOfWater : get = get_BucketOfWater
var Pebble: PIIPebble : get = get_Pebble
# ---- nodes

# functions ----
func get_RockHammer() -> PIIRockHammer: return get_item_instance("RockHammer")
func get_HandLens() -> PIIHandLens: return get_item_instance("HandLens")
func get_StreakPlate() -> PIIStreakPlate: return get_item_instance("StreakPlate")
func get_Apple() -> PIIApple: return get_item_instance("Apple")
func get_Bucket() -> PIIBucket: return get_item_instance("Bucket")
func get_BucketOfWater() -> PIIBucketOfWater: return get_item_instance("BucketOfWater")
func get_Pebble() -> PIIPebble: return get_item_instance("Pebble")
# ---- functions

