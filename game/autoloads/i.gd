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
const PIICoin := preload("res://game/inventory_items/coin/inventory_item_coin.gd")
const PIIPenknife := preload("res://game/inventory_items/penknife/inventory_item_penknife.gd")
const PIICrystalMilky := preload("res://game/inventory_items/crystal_milky/inventory_item_crystal_milky.gd")
const PIICrystalPurple := preload("res://game/inventory_items/crystal_purple/inventory_item_crystal_purple.gd")
const PIICrystalClear := preload("res://game/inventory_items/crystal_clear/inventory_item_crystal_clear.gd")
const PIIGypsum := preload("res://game/inventory_items/gypsum/inventory_item_gypsum.gd")
const PIIFluorite := preload("res://game/inventory_items/fluorite/inventory_item_fluorite.gd")
const PIIQuartz := preload("res://game/inventory_items/quartz/inventory_item_quartz.gd")
const PIIQuartzPoint := preload("res://game/inventory_items/quartz_point/inventory_item_quartz_point.gd")
const PIISniffer := preload("res://game/inventory_items/sniffer/inventory_item_sniffer.gd")
const PIIIceAxe := preload("res://game/inventory_items/ice_axe/inventory_item_ice_axe.gd")
const PIIDiaryPage := preload("res://game/inventory_items/diary_page/inventory_item_diary_page.gd")
const PIIBasalt := preload("res://game/inventory_items/basalt/inventory_item_basalt.gd")
const PIISandstone := preload("res://game/inventory_items/sandstone/inventory_item_sandstone.gd")
const PIIGneissRock := preload("res://game/inventory_items/gneiss_rock/inventory_item_gneiss_rock.gd")
const PIIIceAgeClay := preload("res://game/inventory_items/ice_age_clay/inventory_item_ice_age_clay.gd")
# ---- classes

# nodes ----
var RockHammer: PIIRockHammer : get = get_RockHammer
var HandLens: PIIHandLens : get = get_HandLens
var StreakPlate: PIIStreakPlate : get = get_StreakPlate
var Apple: PIIApple : get = get_Apple
var Bucket: PIIBucket : get = get_Bucket
var BucketOfWater: PIIBucketOfWater : get = get_BucketOfWater
var Pebble: PIIPebble : get = get_Pebble
var Coin: PIICoin : get = get_Coin
var Penknife: PIIPenknife : get = get_Penknife
var CrystalMilky: PIICrystalMilky : get = get_CrystalMilky
var CrystalPurple: PIICrystalPurple : get = get_CrystalPurple
var CrystalClear: PIICrystalClear : get = get_CrystalClear
var Gypsum: PIIGypsum : get = get_Gypsum
var Fluorite: PIIFluorite : get = get_Fluorite
var Quartz: PIIQuartz : get = get_Quartz
var QuartzPoint: PIIQuartzPoint : get = get_QuartzPoint
var Sniffer: PIISniffer : get = get_Sniffer
var IceAxe: PIIIceAxe : get = get_IceAxe
var DiaryPage: PIIDiaryPage : get = get_DiaryPage
var Basalt: PIIBasalt : get = get_Basalt
var Sandstone: PIISandstone : get = get_Sandstone
var GneissRock: PIIGneissRock : get = get_GneissRock
var IceAgeClay: PIIIceAgeClay : get = get_IceAgeClay
# ---- nodes

# functions ----
func get_RockHammer() -> PIIRockHammer: return get_item_instance("RockHammer")
func get_HandLens() -> PIIHandLens: return get_item_instance("HandLens")
func get_StreakPlate() -> PIIStreakPlate: return get_item_instance("StreakPlate")
func get_Apple() -> PIIApple: return get_item_instance("Apple")
func get_Bucket() -> PIIBucket: return get_item_instance("Bucket")
func get_BucketOfWater() -> PIIBucketOfWater: return get_item_instance("BucketOfWater")
func get_Pebble() -> PIIPebble: return get_item_instance("Pebble")
func get_Coin() -> PIICoin: return get_item_instance("Coin")
func get_Penknife() -> PIIPenknife: return get_item_instance("Penknife")
func get_CrystalMilky() -> PIICrystalMilky: return get_item_instance("CrystalMilky")
func get_CrystalPurple() -> PIICrystalPurple: return get_item_instance("CrystalPurple")
func get_CrystalClear() -> PIICrystalClear: return get_item_instance("CrystalClear")
func get_Gypsum() -> PIIGypsum: return get_item_instance("Gypsum")
func get_Fluorite() -> PIIFluorite: return get_item_instance("Fluorite")
func get_Quartz() -> PIIQuartz: return get_item_instance("Quartz")
func get_QuartzPoint() -> PIIQuartzPoint: return get_item_instance("QuartzPoint")
func get_Sniffer() -> PIISniffer: return get_item_instance("Sniffer")
func get_IceAxe() -> PIIIceAxe: return get_item_instance("IceAxe")
func get_DiaryPage() -> PIIDiaryPage: return get_item_instance("DiaryPage")
func get_Basalt() -> PIIBasalt: return get_item_instance("Basalt")
func get_Sandstone() -> PIISandstone: return get_item_instance("Sandstone")
func get_GneissRock() -> PIIGneissRock: return get_item_instance("GneissRock")
func get_IceAgeClay() -> PIIIceAgeClay: return get_item_instance("IceAgeClay")
# ---- functions

