extends Node
## Keeps every item on screen in the inventory bar. Popochiu sizes each icon as wide as the bar
## is tall (about 120 px), so only ten fit; with more, every icon shrinks to share the width.
## Autoloaded as InventoryFit.

const RESERVED := 190.0  # the sparkle and settings buttons on the right, and a margin


func _ready() -> void:
	I.item_add_done.connect(func(_item, _character): fit.call_deferred())
	I.item_remove_done.connect(func(_item, _character): fit.call_deferred())


func fit() -> void:
	var bar: Control = null
	for n in get_tree().get_nodes_in_group("popochiu_gui_component"):
		if "box" in n and n.box is Container:
			bar = n
	if bar == null:
		return
	var box: Container = bar.box
	var items := box.get_children().filter(func(n): return n is TextureRect)
	if items.is_empty():
		return
	var gap: int = box.get_theme_constant("separation")
	var room: float = bar.get_viewport_rect().size.x - RESERVED - gap * (items.size() - 1)
	var w: float = room / items.size()
	for it: TextureRect in items:
		if w < box.size.y:
			it.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			it.custom_minimum_size.x = w
		else:
			it.expand_mode = TextureRect.EXPAND_FIT_WIDTH
			it.custom_minimum_size.x = 0
