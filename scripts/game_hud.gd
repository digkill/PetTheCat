extends CanvasLayer

signal action_selected(action_name: String)
signal build_rotate_pressed()
signal shop_item_buy_requested(item_id: String)
signal build_item_selected(index: int)
signal build_scale_decrease()
signal build_scale_increase()
signal build_delete_pressed()
signal shop_item_used(item_id: String)
signal delete_confirmed()
signal furniture_context_move_pressed()
signal furniture_context_rotate_pressed()
signal furniture_context_delete_pressed()
signal furniture_context_cancel_pressed()
signal continue_game_requested()
signal new_game_requested()
signal pick_placement_confirm_pressed()
signal pick_placement_cancel_pressed()

const CAT_COIN_SCENE_PATH := "res://assets/models/objects/cat_coin.glb"

var _hunger_bar: ProgressBar
var _happiness_bar: ProgressBar
var _energy_bar: ProgressBar
var _cleanliness_bar: ProgressBar
var _coin_label: Label
var _coin_icon_root: Node3D
var _level_label: Label
var _xp_bar: ProgressBar
var _action_progress_bar: ProgressBar
var _action_name_label: Label
var _action_panel: PanelContainer
var _action_menu_container: Control
var _build_panel: Control
var _build_item_label: Label
var _shop_panel: Control
var _shop_list: VBoxContainer
var _shop_message_label: Label
var _start_panel: Control
var _confirm_delete_panel: Control
var _furniture_context_panel: Control
var _reward_label: Label
var _reward_timer := 0.0
var _shop_message_timer := 0.0
var _inventory_panel: Control
var _inventory_scroll_box: HBoxContainer
var _inventory_cards: Array[Control] = []
var _build_scale_label: Label
var _pick_placement_bar: PanelContainer
var _pick_placement_confirm_btn: Button

const STAT_COLORS := {
	"hunger": Color(1.0, 0.55, 0.1),
	"happiness": Color(1.0, 0.35, 0.65),
	"energy": Color(0.3, 0.75, 1.0),
	"cleanliness": Color(0.35, 0.9, 0.5),
}
const STAT_NAMES := {
	"hunger": "Hunger",
	"happiness": "Happiness",
	"energy": "Energy",
	"cleanliness": "Cleanliness",
}
const ACTION_NAMES := {
	"feed": "Feed",
	"drink": "Drink",
	"play": "Play",
	"pet": "Pet",
	"groom": "Groom",
	"rest": "Rest",
}
const ACTION_COLORS := {
	"feed": Color(1.0, 0.55, 0.1),
	"drink": Color(0.25, 0.65, 0.95),
	"play": Color(0.35, 0.9, 0.5),
	"pet": Color(1.0, 0.35, 0.65),
	"groom": Color(0.3, 0.75, 1.0),
	"rest": Color(0.7, 0.5, 1.0),
}


func _ready() -> void:
	layer = 10
	_build_top_bar()
	_build_bottom_stats()
	_build_action_menu()
	_build_action_progress()
	_build_build_controls()
	_build_shop()
	_build_inventory_panel()
	_build_start_panel()
	_build_confirm_delete_panel()
	_build_furniture_context_panel()
	_build_pick_placement_bar()
	_build_reward_label()


func _process(delta: float) -> void:
	if _coin_icon_root != null:
		_coin_icon_root.rotation.y += delta * 1.8
	if _reward_timer > 0.0:
		_reward_timer -= delta
		if _reward_timer <= 0.0 and _reward_label != null:
			_reward_label.visible = false
	if _shop_message_timer > 0.0:
		_shop_message_timer -= delta
		if _shop_message_timer <= 0.0 and _shop_message_label != null:
			_shop_message_label.visible = false


func _build_top_bar() -> void:
	var panel := PanelContainer.new()
	panel.name = "TopBar"
	panel.anchor_left = 0.0
	panel.anchor_top = 0.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 0.0
	panel.offset_bottom = 76.0
	panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.0, 0.0, 0.0, 0.6)))
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 10)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(hbox)

	var spacer_l := Control.new()
	spacer_l.custom_minimum_size = Vector2(4, 1)
	hbox.add_child(spacer_l)

	var level_bg := PanelContainer.new()
	level_bg.add_theme_stylebox_override("panel", _make_panel_style(Color(1.0, 0.78, 0.0, 0.92), 14))
	level_bg.custom_minimum_size = Vector2(72, 44)
	hbox.add_child(level_bg)
	_level_label = Label.new()
	_level_label.text = "Lv. 1"
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_level_label.add_theme_color_override("font_color", Color(0.12, 0.08, 0.0))
	_level_label.add_theme_font_size_override("font_size", 17)
	_level_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	level_bg.add_child(_level_label)

	var xp_vbox := VBoxContainer.new()
	xp_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	xp_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	xp_vbox.add_theme_constant_override("separation", 3)
	hbox.add_child(xp_vbox)
	var xp_title := Label.new()
	xp_title.text = "XP"
	xp_title.add_theme_color_override("font_color", Color(0.8, 0.8, 1.0))
	xp_title.add_theme_font_size_override("font_size", 12)
	xp_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	xp_vbox.add_child(xp_title)
	_xp_bar = ProgressBar.new()
	_xp_bar.min_value = 0.0
	_xp_bar.max_value = 100.0
	_xp_bar.value = 0.0
	_xp_bar.show_percentage = false
	_xp_bar.custom_minimum_size = Vector2(0, 14)
	_apply_bar_style(_xp_bar, Color(0.55, 0.4, 1.0), Color(0.18, 0.12, 0.38))
	xp_vbox.add_child(_xp_bar)

	var coin_bg := PanelContainer.new()
	coin_bg.add_theme_stylebox_override("panel", _make_panel_style(Color(1.0, 0.82, 0.0, 0.92), 14))
	coin_bg.custom_minimum_size = Vector2(112, 44)
	hbox.add_child(coin_bg)

	var coin_row := HBoxContainer.new()
	coin_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coin_row.alignment = BoxContainer.ALIGNMENT_CENTER
	coin_row.add_theme_constant_override("separation", 4)
	coin_bg.add_child(coin_row)

	_setup_coin_icon(coin_row)

	_coin_label = Label.new()
	_coin_label.text = "50"
	_coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_coin_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_coin_label.add_theme_color_override("font_color", Color(0.12, 0.08, 0.0))
	_coin_label.add_theme_font_size_override("font_size", 17)
	coin_row.add_child(_coin_label)

	var shop_btn := Button.new()
	shop_btn.text = "Shop"
	shop_btn.custom_minimum_size = Vector2(104, 44)
	shop_btn.add_theme_font_size_override("font_size", 15)
	shop_btn.add_theme_stylebox_override("normal", _make_panel_style(Color(0.08, 0.24, 0.28, 0.92), 12))
	shop_btn.add_theme_stylebox_override("hover", _make_panel_style(Color(0.12, 0.36, 0.42, 0.92), 12))
	shop_btn.add_theme_stylebox_override("pressed", _make_panel_style(Color(0.05, 0.18, 0.22, 0.95), 12))
	shop_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	shop_btn.pressed.connect(_toggle_shop)
	hbox.add_child(shop_btn)

	var spacer_r := Control.new()
	spacer_r.custom_minimum_size = Vector2(4, 1)
	hbox.add_child(spacer_r)


func _setup_coin_icon(parent: Control) -> void:
	var viewport_container := SubViewportContainer.new()
	viewport_container.custom_minimum_size = Vector2(34, 34)
	viewport_container.stretch = true
	parent.add_child(viewport_container)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(96, 96)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport)

	var camera := Camera3D.new()
	camera.current = true
	camera.position = Vector3(0.0, 0.0, 2.4)
	camera.look_at(Vector3.ZERO, Vector3.UP)
	camera.fov = 30.0
	viewport.add_child(camera)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35.0, -35.0, 0.0)
	light.light_energy = 1.6
	viewport.add_child(light)

	var ambient := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(1.0, 0.92, 0.72)
	environment.ambient_light_energy = 0.85
	ambient.environment = environment
	viewport.add_child(ambient)

	var scene := load(CAT_COIN_SCENE_PATH) as PackedScene
	if scene == null:
		var fallback := Label.new()
		fallback.text = "CC"
		fallback.add_theme_color_override("font_color", Color(0.12, 0.08, 0.0))
		parent.add_child(fallback)
		viewport_container.visible = false
		return

	var coin := scene.instantiate()
	if coin is Node3D:
		_coin_icon_root = coin
		_remove_embedded_coin_nodes(_coin_icon_root)
		viewport.add_child(_coin_icon_root)
		_fit_coin_icon(_coin_icon_root)
	else:
		coin.queue_free()
		viewport_container.visible = false


func _remove_embedded_coin_nodes(node: Node) -> void:
	for child in node.get_children():
		if child is Camera3D or child is Light3D:
			child.queue_free()
			continue
		_remove_embedded_coin_nodes(child)


func _fit_coin_icon(root: Node3D) -> void:
	var bounds := _compute_coin_aabb(root)
	if bounds.size.length() <= 0.001:
		return
	var max_axis: float = max(bounds.size.x, max(bounds.size.y, bounds.size.z))
	root.scale = Vector3.ONE * (0.675 / max_axis)
	root.position = -(bounds.position + bounds.size * 0.5) * root.scale.x


func _compute_coin_aabb(node: Node) -> AABB:
	var has_bounds := false
	var merged := AABB()
	if node is MeshInstance3D:
		var mesh_aabb: AABB = node.get_aabb()
		for corner in _get_coin_aabb_corners(mesh_aabb):
			var world_corner: Vector3 = node.global_transform * corner
			if not has_bounds:
				merged = AABB(world_corner, Vector3.ZERO)
				has_bounds = true
			else:
				merged = merged.expand(world_corner)
	for child in node.get_children():
		var child_aabb := _compute_coin_aabb(child)
		if child_aabb.size.length() <= 0.001:
			continue
		if not has_bounds:
			merged = child_aabb
			has_bounds = true
		else:
			for corner in _get_coin_aabb_corners(child_aabb):
				merged = merged.expand(corner)
	return merged


func _get_coin_aabb_corners(aabb: AABB) -> Array[Vector3]:
	return [
		aabb.position,
		aabb.position + Vector3(aabb.size.x, 0.0, 0.0),
		aabb.position + Vector3(0.0, aabb.size.y, 0.0),
		aabb.position + Vector3(0.0, 0.0, aabb.size.z),
		aabb.position + Vector3(aabb.size.x, aabb.size.y, 0.0),
		aabb.position + Vector3(aabb.size.x, 0.0, aabb.size.z),
		aabb.position + Vector3(0.0, aabb.size.y, aabb.size.z),
		aabb.position + aabb.size,
	]


func _build_bottom_stats() -> void:
	var panel := PanelContainer.new()
	panel.name = "StatsPanel"
	panel.anchor_left = 0.0
	panel.anchor_top = 1.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_top = -120.0
	panel.offset_bottom = 0.0
	panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.0, 0.0, 0.0, 0.6)))
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 6)
	panel.add_child(hbox)

	var spacer_l := Control.new()
	spacer_l.custom_minimum_size = Vector2(6, 1)
	hbox.add_child(spacer_l)

	for stat_key in ["hunger", "happiness", "energy", "cleanliness"]:
		var color: Color = STAT_COLORS[stat_key]
		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 4)
		hbox.add_child(vbox)

		var icon_bg := PanelContainer.new()
		icon_bg.add_theme_stylebox_override("panel", _make_panel_style(color.darkened(0.3), 10))
		vbox.add_child(icon_bg)
		var icon_lbl := Label.new()
		icon_lbl.text = STAT_NAMES[stat_key]
		icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		icon_lbl.add_theme_font_size_override("font_size", 13)
		icon_bg.add_child(icon_lbl)

		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.value = 75.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 18)
		_apply_bar_style(bar, color, color.darkened(0.65))
		vbox.add_child(bar)

		match stat_key:
			"hunger": _hunger_bar = bar
			"happiness": _happiness_bar = bar
			"energy": _energy_bar = bar
			"cleanliness": _cleanliness_bar = bar

	var spacer_r := Control.new()
	spacer_r.custom_minimum_size = Vector2(6, 1)
	hbox.add_child(spacer_r)


func _build_action_menu() -> void:
	_action_menu_container = Control.new()
	_action_menu_container.name = "ActionMenu"
	_action_menu_container.visible = false
	_action_menu_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_action_menu_container.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_action_menu_container)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.32)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(_on_backdrop_input)
	_action_menu_container.add_child(backdrop)

	var menu_panel := PanelContainer.new()
	menu_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.04, 0.1, 0.94), 18))
	_action_menu_container.add_child(menu_panel)

	var outer_vbox := VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 8)
	menu_panel.add_child(outer_vbox)

	var title := Label.new()
	title.text = "Choose an action"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.9, 0.9, 1.0))
	title.add_theme_font_size_override("font_size", 15)
	outer_vbox.add_child(title)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	outer_vbox.add_child(grid)

	for action_key in ["feed", "drink", "play", "pet", "groom", "rest"]:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(110, 72)
		btn.text = ACTION_NAMES[action_key]
		btn.add_theme_font_size_override("font_size", 15)
		var ac: Color = ACTION_COLORS[action_key]
		btn.add_theme_stylebox_override("normal", _make_panel_style(ac.darkened(0.55), 12))
		btn.add_theme_stylebox_override("hover", _make_panel_style(ac.darkened(0.3), 12))
		btn.add_theme_stylebox_override("pressed", _make_panel_style(ac.darkened(0.7), 12))
		btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		var key: String = action_key
		btn.pressed.connect(func() -> void: action_selected.emit(key); _action_menu_container.visible = false)
		grid.add_child(btn)

	menu_panel.set_anchors_preset(Control.PRESET_CENTER)


func _on_backdrop_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_action_menu_container.visible = false
	elif event is InputEventMouseButton and event.pressed:
		_action_menu_container.visible = false


func _build_action_progress() -> void:
	_action_panel = PanelContainer.new()
	_action_panel.name = "ActionProgress"
	_action_panel.anchor_left = 0.1
	_action_panel.anchor_top = 1.0
	_action_panel.anchor_right = 0.9
	_action_panel.anchor_bottom = 1.0
	_action_panel.offset_top = -188.0
	_action_panel.offset_bottom = -128.0
	_action_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.04, 0.1, 0.9), 12))
	_action_panel.visible = false
	add_child(_action_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 5)
	_action_panel.add_child(vbox)

	_action_name_label = Label.new()
	_action_name_label.text = ""
	_action_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_action_name_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_action_name_label.add_theme_font_size_override("font_size", 15)
	vbox.add_child(_action_name_label)

	_action_progress_bar = ProgressBar.new()
	_action_progress_bar.min_value = 0.0
	_action_progress_bar.max_value = 1.0
	_action_progress_bar.value = 0.0
	_action_progress_bar.show_percentage = false
	_action_progress_bar.custom_minimum_size = Vector2(0, 20)
	_apply_bar_style(_action_progress_bar, Color(0.95, 0.82, 0.18), Color(0.28, 0.22, 0.04))
	vbox.add_child(_action_progress_bar)


func _build_build_controls() -> void:
	_build_panel = VBoxContainer.new()
	_build_panel.name = "BuildPanel"
	_build_panel.anchor_left = 1.0
	_build_panel.anchor_top = 0.5
	_build_panel.anchor_right = 1.0
	_build_panel.anchor_bottom = 0.5
	_build_panel.offset_left = -96.0
	_build_panel.offset_top = -210.0
	_build_panel.offset_right = -8.0
	_build_panel.offset_bottom = -32.0
	_build_panel.add_theme_constant_override("separation", 8)
	_build_panel.visible = false
	add_child(_build_panel)

	_build_item_label = Label.new()
	_build_item_label.text = "No items"
	_build_item_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_item_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_build_item_label.add_theme_color_override("font_color", Color(0.92, 1.0, 0.92))
	_build_item_label.add_theme_font_size_override("font_size", 12)
	_build_panel.add_child(_build_item_label)

	var rotate_btn := Button.new()
	rotate_btn.text = "Rotate"
	rotate_btn.custom_minimum_size = Vector2(0, 44)
	rotate_btn.add_theme_font_size_override("font_size", 12)
	rotate_btn.add_theme_stylebox_override(
		"normal", _make_panel_style(Color(0.12, 0.28, 0.12, 0.92), 10))
	rotate_btn.add_theme_stylebox_override(
		"hover", _make_panel_style(Color(0.2, 0.45, 0.2, 0.92), 10))
	rotate_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	rotate_btn.pressed.connect(func() -> void: build_rotate_pressed.emit())
	_build_panel.add_child(rotate_btn)

	var delete_btn := Button.new()
	delete_btn.text = "Remove"
	delete_btn.custom_minimum_size = Vector2(0, 44)
	delete_btn.add_theme_font_size_override("font_size", 12)
	delete_btn.add_theme_stylebox_override(
		"normal", _make_panel_style(Color(0.32, 0.12, 0.1, 0.92), 10))
	delete_btn.add_theme_stylebox_override(
		"hover", _make_panel_style(Color(0.48, 0.16, 0.12, 0.92), 10))
	delete_btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.82))
	delete_btn.pressed.connect(func() -> void: build_delete_pressed.emit())
	_build_panel.add_child(delete_btn)

	var scale_title := Label.new()
	scale_title.text = "Scale"
	scale_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scale_title.add_theme_color_override("font_color", Color(0.82, 1.0, 0.82))
	scale_title.add_theme_font_size_override("font_size", 11)
	_build_panel.add_child(scale_title)

	var scale_row := HBoxContainer.new()
	scale_row.alignment = BoxContainer.ALIGNMENT_CENTER
	scale_row.add_theme_constant_override("separation", 4)
	_build_panel.add_child(scale_row)

	var minus_btn := Button.new()
	minus_btn.text = "−"
	minus_btn.custom_minimum_size = Vector2(30, 34)
	minus_btn.add_theme_font_size_override("font_size", 16)
	minus_btn.add_theme_stylebox_override(
		"normal", _make_panel_style(Color(0.22, 0.1, 0.1, 0.92), 8))
	minus_btn.add_theme_stylebox_override(
		"hover", _make_panel_style(Color(0.38, 0.15, 0.15, 0.92), 8))
	minus_btn.add_theme_color_override("font_color", Color(1.0, 0.7, 0.7))
	minus_btn.pressed.connect(func() -> void: build_scale_decrease.emit())
	scale_row.add_child(minus_btn)

	_build_scale_label = Label.new()
	_build_scale_label.text = "1.0x"
	_build_scale_label.custom_minimum_size = Vector2(40, 0)
	_build_scale_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_scale_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_build_scale_label.add_theme_font_size_override("font_size", 13)
	scale_row.add_child(_build_scale_label)

	var plus_btn := Button.new()
	plus_btn.text = "+"
	plus_btn.custom_minimum_size = Vector2(30, 34)
	plus_btn.add_theme_font_size_override("font_size", 16)
	plus_btn.add_theme_stylebox_override(
		"normal", _make_panel_style(Color(0.1, 0.22, 0.1, 0.92), 8))
	plus_btn.add_theme_stylebox_override(
		"hover", _make_panel_style(Color(0.15, 0.38, 0.15, 0.92), 8))
	plus_btn.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
	plus_btn.pressed.connect(func() -> void: build_scale_increase.emit())
	scale_row.add_child(plus_btn)


func _build_inventory_panel() -> void:
	_inventory_panel = Control.new()
	_inventory_panel.name = "InventoryPanel"
	_inventory_panel.visible = false
	_inventory_panel.anchor_left = 0.0
	_inventory_panel.anchor_top = 1.0
	_inventory_panel.anchor_right = 1.0
	_inventory_panel.anchor_bottom = 1.0
	_inventory_panel.offset_top = -235.0
	_inventory_panel.offset_bottom = -124.0
	add_child(_inventory_panel)

	var bg := PanelContainer.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.add_theme_stylebox_override("panel", _make_panel_style(Color(0.0, 0.0, 0.0, 0.72)))
	_inventory_panel.add_child(bg)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 4)
	bg.add_child(vbox)

	var title := Label.new()
	title.text = "My Items"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.82, 1.0, 0.82))
	title.add_theme_font_size_override("font_size", 12)
	vbox.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	_inventory_scroll_box = HBoxContainer.new()
	_inventory_scroll_box.add_theme_constant_override("separation", 8)
	_inventory_scroll_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(_inventory_scroll_box)


func _make_inventory_card(item: Dictionary, index: int, selected: bool) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(88, 0)
	var bg_color := Color(0.12, 0.3, 0.12, 0.95) if selected \
		else Color(0.08, 0.15, 0.08, 0.88)
	card.add_theme_stylebox_override("panel", _make_panel_style(bg_color, 10))

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 3)
	card.add_child(vbox)

	var icon_lbl := Label.new()
	var cat: String = str(item.get("category", ""))
	icon_lbl.text = cat.substr(0, 1).to_upper() if cat != "" else "?"
	icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var icon_color := Color(0.55, 1.0, 0.55) if selected else Color(0.38, 0.72, 0.38)
	icon_lbl.add_theme_color_override("font_color", icon_color)
	icon_lbl.add_theme_font_size_override("font_size", 22)
	vbox.add_child(icon_lbl)

	var name_lbl := Label.new()
	name_lbl.text = str(item.get("name", "Item"))
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var name_color := Color(1.0, 1.0, 1.0) if selected else Color(0.72, 0.84, 0.72)
	name_lbl.add_theme_color_override("font_color", name_color)
	name_lbl.add_theme_font_size_override("font_size", 10)
	vbox.add_child(name_lbl)

	var idx: int = index
	card.gui_input.connect(func(ev: InputEvent) -> void:
		var touched: bool = ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed
		var clicked: bool = ev is InputEventMouseButton \
			and (ev as InputEventMouseButton).pressed \
			and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
		if touched or clicked:
			build_item_selected.emit(idx)
	)
	return card


func _build_shop() -> void:
	_shop_panel = Control.new()
	_shop_panel.name = "Shop"
	_shop_panel.visible = false
	_shop_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shop_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_shop_panel)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.38)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(_on_shop_backdrop_input)
	_shop_panel.add_child(backdrop)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.05, 0.08, 0.96), 16))
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220.0
	panel.offset_top = -190.0
	panel.offset_right = 220.0
	panel.offset_bottom = 190.0
	_shop_panel.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	vbox.add_child(title_row)

	var title := Label.new()
	title.text = "Shop"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.3))
	title.add_theme_font_size_override("font_size", 20)
	title_row.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(36, 32)
	close_btn.pressed.connect(func() -> void: _shop_panel.visible = false)
	title_row.add_child(close_btn)

	_shop_message_label = Label.new()
	_shop_message_label.visible = false
	_shop_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_message_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.28))
	_shop_message_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_shop_message_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_shop_list = VBoxContainer.new()
	_shop_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_shop_list)


func _toggle_shop() -> void:
	if _shop_panel != null:
		_shop_panel.visible = not _shop_panel.visible


func close_shop() -> void:
	if _shop_panel != null:
		_shop_panel.visible = false


func _on_shop_backdrop_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_shop_panel.visible = false
	elif event is InputEventMouseButton and event.pressed:
		_shop_panel.visible = false


func _build_start_panel() -> void:
	_start_panel = Control.new()
	_start_panel.name = "StartPanel"
	_start_panel.visible = false
	_start_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_start_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_start_panel)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.58)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_start_panel.add_child(backdrop)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.05, 0.08, 0.96), 16))
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -170.0
	panel.offset_top = -116.0
	panel.offset_right = 170.0
	panel.offset_bottom = 116.0
	_start_panel.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Pet The Cat"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.3))
	title.add_theme_font_size_override("font_size", 22)
	vbox.add_child(title)

	for button_data in [["Continue", "continue"], ["New Game", "new"]]:
		var btn := Button.new()
		btn.text = str(button_data[0])
		btn.custom_minimum_size = Vector2(220, 46)
		btn.add_theme_font_size_override("font_size", 16)
		var action_id: String = str(button_data[1])
		btn.pressed.connect(func() -> void:
			_start_panel.visible = false
			if action_id == "continue":
				continue_game_requested.emit()
			else:
				new_game_requested.emit()
		)
		vbox.add_child(btn)


func _build_confirm_delete_panel() -> void:
	_confirm_delete_panel = Control.new()
	_confirm_delete_panel.name = "ConfirmDeletePanel"
	_confirm_delete_panel.visible = false
	_confirm_delete_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_delete_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_confirm_delete_panel)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.46)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_delete_panel.add_child(backdrop)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.05, 0.04, 0.04, 0.96), 16))
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -165.0
	panel.offset_top = -92.0
	panel.offset_right = 165.0
	panel.offset_bottom = 92.0
	_confirm_delete_panel.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Remove item?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.76))
	title.add_theme_font_size_override("font_size", 18)
	vbox.add_child(title)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	vbox.add_child(row)

	var cancel_btn := Button.new()
	cancel_btn.text = "Cancel"
	cancel_btn.custom_minimum_size = Vector2(120, 42)
	cancel_btn.pressed.connect(func() -> void: _confirm_delete_panel.visible = false)
	row.add_child(cancel_btn)

	var confirm_btn := Button.new()
	confirm_btn.text = "Remove"
	confirm_btn.custom_minimum_size = Vector2(120, 42)
	confirm_btn.add_theme_color_override("font_color", Color(1.0, 0.82, 0.76))
	confirm_btn.pressed.connect(func() -> void:
		_confirm_delete_panel.visible = false
		delete_confirmed.emit()
	)
	row.add_child(confirm_btn)


func _build_furniture_context_panel() -> void:
	_furniture_context_panel = Control.new()
	_furniture_context_panel.name = "FurnitureContextPanel"
	_furniture_context_panel.visible = false
	_furniture_context_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_furniture_context_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_furniture_context_panel)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.28)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_furniture_context_panel.add_child(backdrop)

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.07, 0.1, 0.96), 16))
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -148.0
	panel.offset_top = -148.0
	panel.offset_right = 148.0
	panel.offset_bottom = 148.0
	_furniture_context_panel.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Предмет"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.88, 0.92, 1.0))
	title.add_theme_font_size_override("font_size", 17)
	vbox.add_child(title)

	var mk_btn := func(text: String, cb: Callable) -> Button:
		var b := Button.new()
		b.text = text
		b.custom_minimum_size = Vector2(248, 42)
		b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(cb)
		return b

	vbox.add_child(mk_btn.call("Переместить", func() -> void:
		_furniture_context_panel.visible = false
		furniture_context_move_pressed.emit()
	))
	vbox.add_child(mk_btn.call("Повернуть", func() -> void:
		_furniture_context_panel.visible = false
		furniture_context_rotate_pressed.emit()
	))
	vbox.add_child(mk_btn.call("Удалить", func() -> void:
		_furniture_context_panel.visible = false
		furniture_context_delete_pressed.emit()
	))
	vbox.add_child(mk_btn.call("Отмена", func() -> void:
		hide_furniture_context_menu()
		furniture_context_cancel_pressed.emit()
	))


func show_furniture_context_menu() -> void:
	if _furniture_context_panel:
		_furniture_context_panel.visible = true


func hide_furniture_context_menu() -> void:
	if _furniture_context_panel:
		_furniture_context_panel.visible = false


func sync_build_tools_visible(enabled: bool) -> void:
	if _build_panel != null:
		_build_panel.visible = enabled
	if _inventory_panel != null:
		_inventory_panel.visible = enabled


func _build_pick_placement_bar() -> void:
	_pick_placement_bar = PanelContainer.new()
	_pick_placement_bar.name = "PickPlacementBar"
	_pick_placement_bar.visible = false
	_pick_placement_bar.anchor_left = 0.0
	_pick_placement_bar.anchor_top = 1.0
	_pick_placement_bar.anchor_right = 1.0
	_pick_placement_bar.anchor_bottom = 1.0
	_pick_placement_bar.offset_top = -308.0
	_pick_placement_bar.offset_bottom = -248.0
	_pick_placement_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	_pick_placement_bar.add_theme_stylebox_override(
		"panel", _make_panel_style(Color(0.04, 0.08, 0.06, 0.94), 12))
	add_child(_pick_placement_bar)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 12)
	_pick_placement_bar.add_child(hbox)

	var hint := Label.new()
	hint.text = "Drag on floor to position"
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.85, 0.95, 0.88))
	hint.add_theme_font_size_override("font_size", 13)
	hbox.add_child(hint)

	_pick_placement_confirm_btn = Button.new()
	_pick_placement_confirm_btn.text = "Place"
	_pick_placement_confirm_btn.custom_minimum_size = Vector2(100, 44)
	_pick_placement_confirm_btn.add_theme_font_size_override("font_size", 14)
	_pick_placement_confirm_btn.add_theme_stylebox_override(
		"normal", _make_panel_style(Color(0.12, 0.42, 0.22, 0.95), 10))
	_pick_placement_confirm_btn.add_theme_stylebox_override(
		"disabled", _make_panel_style(Color(0.22, 0.24, 0.22, 0.85), 10))
	_pick_placement_confirm_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_pick_placement_confirm_btn.pressed.connect(func() -> void: pick_placement_confirm_pressed.emit())
	hbox.add_child(_pick_placement_confirm_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "Cancel"
	cancel_btn.custom_minimum_size = Vector2(100, 44)
	cancel_btn.add_theme_font_size_override("font_size", 14)
	cancel_btn.add_theme_stylebox_override(
		"normal", _make_panel_style(Color(0.28, 0.14, 0.12, 0.92), 10))
	cancel_btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.88))
	cancel_btn.pressed.connect(func() -> void: pick_placement_cancel_pressed.emit())
	hbox.add_child(cancel_btn)


func set_pick_placement_bar_visible(show_bar: bool) -> void:
	if _pick_placement_bar != null:
		_pick_placement_bar.visible = show_bar


func set_pick_placement_confirm_enabled(enabled: bool) -> void:
	if _pick_placement_confirm_btn != null:
		_pick_placement_confirm_btn.disabled = not enabled


func _build_reward_label() -> void:
	_reward_label = Label.new()
	_reward_label.name = "RewardLabel"
	_reward_label.anchor_left = 0.5
	_reward_label.anchor_top = 0.4
	_reward_label.anchor_right = 0.5
	_reward_label.anchor_bottom = 0.4
	_reward_label.offset_left = -160.0
	_reward_label.offset_top = -32.0
	_reward_label.offset_right = 160.0
	_reward_label.offset_bottom = 32.0
	_reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_reward_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.2))
	_reward_label.add_theme_font_size_override("font_size", 26)
	_reward_label.visible = false
	add_child(_reward_label)


# --- Public API ---

func update_stats(hunger: float, happiness: float, energy: float, cleanliness: float) -> void:
	if _hunger_bar:
		_hunger_bar.value = hunger
	if _happiness_bar:
		_happiness_bar.value = happiness
	if _energy_bar:
		_energy_bar.value = energy
	if _cleanliness_bar:
		_cleanliness_bar.value = cleanliness


func update_economy(coins: int, xp: int, level: int) -> void:
	if _coin_label:
		_coin_label.text = "%d" % coins
	if _level_label:
		_level_label.text = "Lv. %d" % level
	if _xp_bar:
		_xp_bar.value = float(xp)


func update_build_item(item_name: String) -> void:
	if _build_item_label:
		_build_item_label.text = item_name


func update_build_scale(item_scale: float) -> void:
	if _build_scale_label:
		_build_scale_label.text = "%.1fx" % item_scale


func update_inventory(catalog: Array, selected_index: int) -> void:
	if _inventory_scroll_box == null:
		return
	for child in _inventory_scroll_box.get_children():
		child.queue_free()
	_inventory_cards.clear()
	if catalog.is_empty():
		var empty := Label.new()
		empty.text = "Buy items in Shop"
		empty.add_theme_color_override("font_color", Color(0.6, 0.7, 0.6))
		empty.add_theme_font_size_override("font_size", 12)
		_inventory_scroll_box.add_child(empty)
		return
	for i in range(catalog.size()):
		var item: Dictionary = catalog[i]
		var card := _make_inventory_card(item, i, i == selected_index)
		_inventory_scroll_box.add_child(card)
		_inventory_cards.append(card)


func update_shop(catalog: Array, owned_item_ids: Array, coins: int, free_purchases: bool = false) -> void:
	if _shop_list == null:
		return
	for child in _shop_list.get_children():
		child.queue_free()
	if catalog.is_empty():
		var empty_label := Label.new()
		empty_label.text = "No items yet"
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_label.add_theme_color_override("font_color", Color(0.82, 0.86, 0.9))
		_shop_list.add_child(empty_label)
		return
	for item in catalog:
		if not (item is Dictionary):
			continue
		_shop_list.add_child(_make_shop_item_row(item, owned_item_ids, coins, free_purchases))


func _make_shop_item_row(item: Dictionary, owned_item_ids: Array, coins: int, free_purchases: bool) -> Control:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", _make_panel_style(Color(0.1, 0.12, 0.16, 0.94), 10))
	row.custom_minimum_size = Vector2(0, 76)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 10)
	row.add_child(hbox)

	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_child(text_box)

	var name_label := Label.new()
	name_label.text = str(item.get("name", "Item"))
	name_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	name_label.add_theme_font_size_override("font_size", 16)
	text_box.add_child(name_label)

	var meta_label := Label.new()
	var price := int(item.get("price", 0))
	meta_label.text = "%s · %s" % [item.get("category", "Items"), "Free" if free_purchases else "%d CatCoin" % price]
	meta_label.add_theme_color_override("font_color", Color(0.75, 0.82, 0.88))
	meta_label.add_theme_font_size_override("font_size", 13)
	text_box.add_child(meta_label)

	var item_id: String = str(item.get("id", ""))
	var owned := owned_item_ids.has(item_id)
	var can_use := owned and (item_id == "cat_food_can" or item_id == "fish")
	var can_place_owned := owned and not can_use
	var buy_btn := Button.new()
	buy_btn.custom_minimum_size = Vector2(108, 44)
	buy_btn.text = "Use" if can_use else ("Place" if can_place_owned else "Buy")
	buy_btn.disabled = not owned and not free_purchases and coins < price
	buy_btn.add_theme_font_size_override("font_size", 14)
	buy_btn.add_theme_stylebox_override("normal", _make_panel_style(Color(0.12, 0.34, 0.32, 0.95), 10))
	buy_btn.add_theme_stylebox_override("hover", _make_panel_style(Color(0.18, 0.48, 0.45, 0.95), 10))
	buy_btn.add_theme_stylebox_override("disabled", _make_panel_style(Color(0.22, 0.22, 0.24, 0.85), 10))
	buy_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	buy_btn.pressed.connect(func() -> void:
		if can_use:
			shop_item_used.emit(item_id)
		else:
			shop_item_buy_requested.emit(item_id)
	)
	hbox.add_child(buy_btn)
	return row


func show_action_menu() -> void:
	_action_menu_container.visible = true


func hide_action_menu() -> void:
	_action_menu_container.visible = false


func show_action_progress(action_name: String) -> void:
	if _action_panel:
		_action_panel.visible = true
	if _action_name_label:
		_action_name_label.text = ACTION_NAMES.get(action_name, action_name)
	if _action_progress_bar:
		_action_progress_bar.value = 0.0


func update_action_progress(progress: float) -> void:
	if _action_progress_bar:
		_action_progress_bar.value = progress


func hide_action_progress() -> void:
	if _action_panel:
		_action_panel.visible = false


func show_reward(coins: int, xp: int) -> void:
	if _reward_label:
		_reward_label.text = "+%d CatCoin   +%d XP" % [coins, xp]
		_reward_label.visible = true
		_reward_timer = 2.2


func show_shop_message(message: String) -> void:
	if _shop_message_label:
		_shop_message_label.text = message
		_shop_message_label.visible = true
		_shop_message_timer = 2.0


func show_start_panel() -> void:
	if _start_panel:
		_start_panel.visible = true


func show_delete_confirmation() -> void:
	if _confirm_delete_panel:
		_confirm_delete_panel.visible = true


# --- Style helpers ---

func _make_panel_style(color: Color, corner_radius: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = corner_radius
	style.corner_radius_top_right = corner_radius
	style.corner_radius_bottom_left = corner_radius
	style.corner_radius_bottom_right = corner_radius
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style


func _apply_bar_style(bar: ProgressBar, fill_color: Color, bg_color: Color) -> void:
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = fill_color
	fill_style.corner_radius_top_left = 6
	fill_style.corner_radius_top_right = 6
	fill_style.corner_radius_bottom_left = 6
	fill_style.corner_radius_bottom_right = 6
	bar.add_theme_stylebox_override("fill", fill_style)

	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = bg_color
	bg_style.corner_radius_top_left = 6
	bg_style.corner_radius_top_right = 6
	bg_style.corner_radius_bottom_left = 6
	bg_style.corner_radius_bottom_right = 6
	bar.add_theme_stylebox_override("background", bg_style)
