extends Node3D

@export var build_mode_enabled := false
@export var furniture_catalog_paths: Array[String] = []
@export var current_furniture_index := 0

const ROOM_SCENE_PATH := "res://assets/models/rooms/room_blank.glb"
const SKYBOX_SCENE_PATH := "res://assets/models/env/skybox.glb"
const CAT_SCENE_PATH := "res://assets/models/cats/cat.glb"
const HAND_SCENE_PATH := "res://assets/models/the_hand.glb"

const ROOM_SCALE := 8.0
const SKYBOX_SCALE := 48.0

const CAMERA_DISTANCE_MIN := 19.0
const CAMERA_DISTANCE_MAX := 45.0
const CAMERA_DISTANCE_DEFAULT := 30.0
const CAMERA_ELEVATION_MIN := 0.62
const CAMERA_ELEVATION_MAX := 1.08
const CAMERA_ELEVATION_DEFAULT := 0.92
const CAMERA_YAW_DEFAULT := PI / 4.0
const CAMERA_PAN_SPEED := 0.026
const CAMERA_PINCH_SPEED := 0.03
const CAMERA_ROTATE_SPEED := 0.75
const CAMERA_TILT_SPEED := 0.0045
const CAMERA_SMOOTH_SPEED := 10.0
const CAMERA_FOCUS_HEIGHT := 1.7
const DOUBLE_TAP_TIMEOUT_MS := 320
const DOUBLE_TAP_MAX_MOVE := 48.0
const TAP_MAX_MOVE := 18.0
const TAP_MAX_DURATION_MS := 260
const LONG_TAP_MIN_DURATION_MS := 420
const VERY_LONG_TAP_MIN_DURATION_MS := 820
const CAT_TAP_RADIUS := 140.0
const MOUSE_ZOOM_STEP := 1.8

const CAT_DESIRED_HEIGHT := 2.025
const CAT_HEIGHT_OFFSET := 0.12
const CAT_TURN_THRESHOLD := 0.32
const CAT_REST_MIN := 2.5
const CAT_REST_MAX := 5.0
const CAT_MOVE_MIN := 5.0
const CAT_MOVE_MAX := 9.0
const CAT_WALK_SPEED := 1.6
const CAT_TROT_SPEED := 3.0
const CAT_JUMP_SPEED := 4.2
const CAT_TURN_SPEED := 7.0
const CAT_WALL_MARGIN := 1.2
const CAT_STOP_DISTANCE := 0.4
const CAT_JUMP_HEIGHT := 0.55
const CAT_FORWARD_YAW_OFFSET := PI * 0.5
const CAT_TURN_TRIGGER_ANGLE := 0.72
const CAT_TURN_180_ANGLE := 2.35
const CAT_TURN_COOLDOWN := 0.32
const HAND_TAP_RELEASE_DELAY := 0.11
const HAND_SHOW_DURATION := 0.42
const HAND_MOVE_SPEED := 16.0
const HAND_PET_REPEAT_DELAY := 0.12
const CAT_SLOWDOWN_DISTANCE := 2.2
const COMMAND_INDICATOR_DURATION := 1.15
const OBSERVE_LOOK_DURATION := 3.2
const BUILD_GRID_CELL_SIZE := 4.0
const BUILD_GRID_HEIGHT := 0.035
const BUILD_PREVIEW_HEIGHT := 0.52
const BUILD_PREVIEW_PLACEHOLDER_COLOR := Color(0.9, 1.0, 1.0, 0.28)
const BUILD_PREVIEW_INVALID_COLOR := Color(1.0, 0.35, 0.3, 0.24)
const CAT_PERCH_MIN_HEIGHT := 0.45
const CAT_PERCH_MAX_HEIGHT := 2.2
const CAT_PERCH_MIN_SIZE := 0.75
const CAT_JUMP_TO_PERCH_CHANCE := 0.26
const CAT_JUMP_DOWN_CHANCE := 0.72
const PERCH_ANY := "any"
const PERCH_SLEEP := "sleep"
const PERCH_SIT := "sit"
const PERCH_GROOM := "groom"
const PERCH_JUMP := "jump"
const PERCH_PLAY := "play"
const PERCH_OBSERVE := "observe"
const PERCH_FOOD := "food"
const PERCH_WATER := "water"
const DEFAULT_PERCH_COOLDOWN_MS := 12000

const CAT_STATE_WALK := "walk"
const CAT_STATE_TROT := "trot"
const CAT_STATE_IDLE := "idle"
const CAT_STATE_SLEEP := "sleep"
const CAT_STATE_SLEEP_END := "sleep_end"
const CAT_STATE_SIT := "sit"
const CAT_STATE_SIT_END := "sit_end"
const CAT_STATE_LIE := "lie"
const CAT_STATE_LIE_END := "lie_end"
const CAT_STATE_EAT := "eat"
const CAT_STATE_DRINK := "drink"
const CAT_STATE_CROUCH := "crouch"
const CAT_STATE_PLAY := "play"
const CAT_STATE_TURN_LEFT := "turn_left"
const CAT_STATE_TURN_RIGHT := "turn_right"
const CAT_STATE_GROOM_SIT := "groom_sit"
const CAT_STATE_GROOM_LIE := "groom_lie"
const CAT_STATE_JUMP := "jump"

var _camera: Camera3D
var _world_environment: WorldEnvironment
var _room_root: Node3D
var _skybox_root: Node3D
var _cat_pivot: Node3D
var _cat_visual: Node3D
var _cat_animation_player: AnimationPlayer
var _hand_root: Node3D
var _hand_visual: Node3D
var _hand_animation_player: AnimationPlayer
var _build_grid_root: Node3D
var _build_grid_mesh: MultiMeshInstance3D
var _build_preview_root: Node3D
var _build_preview_mesh: MeshInstance3D
var _build_preview_instance: Node3D
var _placed_furniture_root: Node3D
var _build_hover_cell_valid := false
var _build_hover_cell := Vector3.ZERO
var _build_hover_rotation_index := 0
var _build_hover_occupied := false
var _build_furniture_catalog: Array[Dictionary] = []
var _placed_furniture_entries: Array[Dictionary] = []
var _command_indicator_root: Node3D
var _command_indicator_mesh: MeshInstance3D
var _cat_collider: Area3D
var _cat_collision_shape: CollisionShape3D
var _room_collision_body: StaticBody3D
var _perch_markers_root: Node3D
var _forbidden_zones_root: Node3D

var _camera_distance := CAMERA_DISTANCE_DEFAULT
var _camera_distance_target := CAMERA_DISTANCE_DEFAULT
var _camera_yaw := CAMERA_YAW_DEFAULT
var _camera_yaw_target := CAMERA_YAW_DEFAULT
var _camera_elevation := CAMERA_ELEVATION_DEFAULT
var _camera_elevation_target := CAMERA_ELEVATION_DEFAULT
var _camera_target := Vector3(0.0, 1.5, 0.0)
var _camera_target_goal := Vector3(0.0, 1.5, 0.0)

var _touch_points := {}
var _last_pinch_distance := -1.0
var _last_twist_angle := 0.0
var _last_two_finger_center := Vector2.ZERO
var _last_tap_time_ms := 0
var _last_tap_position := Vector2.ZERO
var _pending_tap_position := Vector2.ZERO
var _pending_tap_start_ms := 0
var _pending_tap_active := false
var _pending_tap_moved := false
var _mouse_press_position := Vector2.ZERO
var _mouse_press_start_ms := 0
var _mouse_click_candidate := false
var _mouse_pan_active := false
var _mouse_rotate_active := false
var _hand_tap_timer := -1.0
var _hand_visible_timer := -1.0
var _hand_is_holding := false
var _hand_screen_position := Vector2.ZERO
var _hand_current_screen_position := Vector2.ZERO
var _hand_target_screen_position := Vector2.ZERO
var _hand_pet_repeat_timer := -1.0
var _hand_pet_strokes_remaining := 0
var _hand_pet_base_screen_position := Vector2.ZERO
var _command_indicator_timer := -1.0
var _observe_look_timer := -1.0
var _observe_look_target := Vector3.ZERO
var _cat_state := CAT_STATE_WALK
var _cat_state_time := 0.0
var _cat_state_duration := 0.0
var _cat_facing_yaw := 0.0
var _cat_turn_hold := 0.0
var _cat_turn_target_yaw := 0.0
var _cat_turn_return_state := CAT_STATE_WALK
var _cat_turn_animation_name := ""
var _cat_animation_map := {}
var _cat_idle_cycle := ["Idle_1", "Idle_2", "Idle_3", "Idle_4"]
var _cat_sit_cycle := ["Sit_idle_1", "Sit_idle_2", "Sit_idle_3"]
var _cat_current_idle_index := 0
var _cat_current_sit_index := 0
var _room_walk_bounds := AABB(Vector3(-8.0, 0.0, -8.0), Vector3(16.0, 4.0, 16.0))
var _cat_target_position := Vector3.ZERO
var _cat_move_from := Vector3.ZERO
var _cat_move_to := Vector3.ZERO
var _cat_move_progress := 0.0
var _cat_path_control := Vector3.ZERO
var _cat_forced_arrival_state := ""
var _cat_jump_triggered := false
var _cat_surface_height := CAT_HEIGHT_OFFSET
var _cat_ground_offset := CAT_HEIGHT_OFFSET
var _cat_is_on_perch := false
var _cat_perch_points: Array[Vector3] = []
var _cat_perch_types: Array[String] = []
var _cat_perch_weights: Array[float] = []
var _cat_perch_cooldowns_ms: Array[int] = []
var _cat_perch_last_used_ms: Array[int] = []
var _cat_current_perch_type := PERCH_ANY
var _cat_target_perch_type := PERCH_ANY
var _cat_current_perch_index := -1
var _cat_target_perch_index := -1
var _forbidden_zone_boxes: Array[AABB] = []


func _ready() -> void:
	randomize()
	_world_environment = get_node_or_null("WorldEnvironment")
	if _world_environment == null:
		_world_environment = WorldEnvironment.new()
		_world_environment.name = "WorldEnvironment"
		add_child(_world_environment)
	if _world_environment.environment == null:
		_world_environment.environment = _build_environment()

	_room_root = get_node_or_null("RoomRoot")
	if _room_root == null:
		_room_root = Node3D.new()
		_room_root.name = "RoomRoot"
		add_child(_room_root)

	_skybox_root = get_node_or_null("SkyboxRoot")
	if _skybox_root == null:
		_skybox_root = Node3D.new()
		_skybox_root.name = "SkyboxRoot"
		add_child(_skybox_root)

	_cat_pivot = get_node_or_null("CatPivot")
	if _cat_pivot == null:
		_cat_pivot = Node3D.new()
		_cat_pivot.name = "CatPivot"
		add_child(_cat_pivot)

	_hand_root = get_node_or_null("HandRoot")
	if _hand_root == null:
		_hand_root = Node3D.new()
		_hand_root.name = "HandRoot"
		add_child(_hand_root)

	_build_grid_root = get_node_or_null("BuildGridRoot")
	if _build_grid_root == null:
		_build_grid_root = Node3D.new()
		_build_grid_root.name = "BuildGridRoot"
		add_child(_build_grid_root)
	_build_grid_mesh = get_node_or_null("BuildGridRoot/BuildGrid")
	_build_preview_root = get_node_or_null("BuildPreviewRoot")
	if _build_preview_root == null:
		_build_preview_root = Node3D.new()
		_build_preview_root.name = "BuildPreviewRoot"
		add_child(_build_preview_root)
	_build_preview_mesh = get_node_or_null("BuildPreviewRoot/BuildPreview")
	_placed_furniture_root = get_node_or_null("PlacedFurnitureRoot")
	if _placed_furniture_root == null:
		_placed_furniture_root = Node3D.new()
		_placed_furniture_root.name = "PlacedFurnitureRoot"
		add_child(_placed_furniture_root)

	_command_indicator_root = get_node_or_null("CommandIndicatorRoot")
	if _command_indicator_root == null:
		_command_indicator_root = Node3D.new()
		_command_indicator_root.name = "CommandIndicatorRoot"
		add_child(_command_indicator_root)
	_command_indicator_mesh = get_node_or_null("CommandIndicatorRoot/CommandIndicator")

	_perch_markers_root = get_node_or_null("PerchMarkers")
	_forbidden_zones_root = get_node_or_null("ForbiddenZones")
	_cat_collider = get_node_or_null("CatPivot/CatCollider")
	_cat_collision_shape = get_node_or_null("CatPivot/CatCollider/CatCollisionShape")

	_camera = get_node_or_null("MainCamera")
	if _camera == null:
		_camera = Camera3D.new()
		_camera.name = "MainCamera"
		add_child(_camera)
	_camera.current = true
	_camera.near = 0.05
	_camera.far = 400.0
	_camera.fov = 40.0

	_setup_viewport()
	_load_environment_model()
	_load_room()
	_load_cat()
	_load_hand()
	_build_furniture_catalog = _discover_furniture_catalog()
	if not _build_furniture_catalog.is_empty():
		current_furniture_index = clamp(current_furniture_index, 0, _build_furniture_catalog.size() - 1)
	_setup_build_grid()
	_setup_build_preview()
	_setup_command_indicator()
	_collect_forbidden_zones()
	_pick_new_cat_destination()
	_update_camera_transform(0.0)


func _process(delta: float) -> void:
	_update_cat_state(delta)
	_update_cat_motion(delta)
	_update_camera_transform(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_screen_touch(event)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			build_mode_enabled = not build_mode_enabled
			if _build_preview_root != null:
				_build_preview_root.visible = build_mode_enabled and _build_hover_cell_valid
		elif build_mode_enabled and event.keycode == KEY_R:
			_build_hover_rotation_index = (_build_hover_rotation_index + 1) % 4
			_refresh_build_preview_state()
		elif build_mode_enabled and event.keycode == KEY_BRACKETRIGHT and not _build_furniture_catalog.is_empty():
			current_furniture_index = (current_furniture_index + 1) % _build_furniture_catalog.size()
			_rebuild_build_preview_content()
			_refresh_build_preview_state()
		elif build_mode_enabled and event.keycode == KEY_BRACKETLEFT and not _build_furniture_catalog.is_empty():
			current_furniture_index = posmod(current_furniture_index - 1, _build_furniture_catalog.size())
			_rebuild_build_preview_content()
			_refresh_build_preview_state()


func _setup_viewport() -> void:
	var viewport := get_viewport()
	var rendering_method: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "mobile"))
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	viewport.use_taa = rendering_method == "forward_plus"
	viewport.use_debanding = true


func _build_environment() -> Environment:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.68, 0.82, 1.0)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.93, 0.96, 1.0)
	environment.ambient_light_energy = 0.42
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_exposure = 0.85
	environment.ssao_enabled = false
	environment.ssil_enabled = false
	environment.sdfgi_enabled = false
	environment.glow_enabled = false
	environment.volumetric_fog_enabled = false
	return environment


func _load_environment_model() -> void:
	var instance := get_node_or_null("SkyboxRoot/SkyboxModel")
	if instance == null:
		instance = _instantiate_scene(SKYBOX_SCENE_PATH)
		if instance == null:
			return
		instance.name = "SkyboxModel"
		_skybox_root.add_child(instance)

	instance.scale = Vector3.ONE * SKYBOX_SCALE
	_remove_embedded_gameplay_nodes(instance)
	_disable_shadows(instance)


func _load_room() -> void:
	var instance := get_node_or_null("RoomRoot/RoomModel")
	if instance == null:
		instance = _instantiate_scene(ROOM_SCENE_PATH)
		if instance == null:
			return
		instance.name = "RoomModel"
		_room_root.add_child(instance)

	instance.scale = Vector3.ONE * ROOM_SCALE
	_remove_embedded_gameplay_nodes(instance)
	_build_room_collision(instance)
	_update_room_walk_bounds(instance)
	_collect_room_perch_points(instance)


func _load_cat() -> void:
	var instance := get_node_or_null("CatPivot/CatModel")
	if instance == null:
		instance = _instantiate_scene(CAT_SCENE_PATH)
		if instance == null:
			return
		instance.name = "CatModel"
		_cat_pivot.add_child(instance)

	_remove_embedded_gameplay_nodes(instance)
	_cat_visual = instance

	_normalize_cat_scale(instance)
	_setup_cat_collider(instance)
	_cat_animation_player = _find_animation_player(instance)
	_build_cat_animation_map()
	_enter_cat_state(CAT_STATE_WALK)
	_update_cat_motion(0.0)


func _load_hand() -> void:
	var instance := get_node_or_null("HandRoot/HandModel")
	if instance == null:
		instance = _instantiate_scene(HAND_SCENE_PATH)
		if instance == null:
			return
		instance.name = "HandModel"
		_hand_root.add_child(instance)

	_remove_embedded_gameplay_nodes(instance)
	_disable_shadows(instance)
	_hand_visual = instance
	_hand_animation_player = _find_animation_player(instance)
	_hand_root.scale = Vector3.ONE * 0.011
	_hand_root.rotation_degrees = Vector3(-18.0, -12.0, 0.0)
	_hand_root.visible = false

	if _hand_animation_player != null:
		if _hand_animation_player.has_animation("Static Pose"):
			_hand_animation_player.play("Static Pose")


func _setup_build_grid() -> void:
	if _build_grid_root == null:
		return
	if _build_grid_mesh == null:
		_build_grid_mesh = MultiMeshInstance3D.new()
		_build_grid_mesh.name = "BuildGrid"
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.52, 0.82, 1.0, 0.14)
		material.emission_enabled = true
		material.emission = Color(0.24, 0.66, 0.9)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_build_grid_mesh.material_override = material
		_build_grid_root.add_child(_build_grid_mesh)
	_rebuild_build_grid()


func _setup_build_preview() -> void:
	if _build_preview_root == null:
		return
	if _build_preview_mesh == null and _build_preview_instance == null:
		_build_preview_mesh = MeshInstance3D.new()
		_build_preview_mesh.name = "BuildPreview"
		var box := BoxMesh.new()
		box.size = Vector3(BUILD_GRID_CELL_SIZE * 0.92, BUILD_PREVIEW_HEIGHT, BUILD_GRID_CELL_SIZE * 0.92)
		_build_preview_mesh.mesh = box
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.9, 1.0, 1.0, 0.28)
		material.emission_enabled = true
		material.emission = Color(0.45, 0.9, 1.0)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_build_preview_mesh.material_override = material
		_build_preview_root.add_child(_build_preview_mesh)
	_rebuild_build_preview_content()
	_build_preview_root.visible = false


func _rebuild_build_grid() -> void:
	if _build_grid_root == null or _build_grid_mesh == null:
		return

	var min_x: float = floor(_room_walk_bounds.position.x / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE
	var max_x: float = ceil(_room_walk_bounds.end.x / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE
	var min_z: float = floor(_room_walk_bounds.position.z / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE
	var max_z: float = ceil(_room_walk_bounds.end.z / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE
	var count_x: int = max(int(round((max_x - min_x) / BUILD_GRID_CELL_SIZE)), 1)
	var count_z: int = max(int(round((max_z - min_z) / BUILD_GRID_CELL_SIZE)), 1)
	var total_cells: int = count_x * count_z

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var quad := QuadMesh.new()
	quad.size = Vector2(BUILD_GRID_CELL_SIZE * 0.94, BUILD_GRID_CELL_SIZE * 0.94)
	multimesh.mesh = quad
	multimesh.instance_count = total_cells
	_build_grid_mesh.multimesh = multimesh

	var index := 0
	for z in range(count_z):
		for x in range(count_x):
			var cell_center := Vector3(
				min_x + (float(x) + 0.5) * BUILD_GRID_CELL_SIZE,
				_room_walk_bounds.position.y + BUILD_GRID_HEIGHT,
				min_z + (float(z) + 0.5) * BUILD_GRID_CELL_SIZE
			)
			var transform := Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0.0, 0.0)), cell_center)
			multimesh.set_instance_transform(index, transform)
			index += 1


func _snap_world_point_to_grid(world_point: Vector3) -> Vector3:
	var cell_x: float = floor(world_point.x / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE + BUILD_GRID_CELL_SIZE * 0.5
	var cell_z: float = floor(world_point.z / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE + BUILD_GRID_CELL_SIZE * 0.5
	return Vector3(cell_x, _room_walk_bounds.position.y, cell_z)


func _grid_cell_key(x: int, z: int) -> String:
	return "%d:%d" % [x, z]


func _world_to_grid_coords(world_point: Vector3) -> Vector2i:
	return Vector2i(
		int(floor(world_point.x / BUILD_GRID_CELL_SIZE)),
		int(floor(world_point.z / BUILD_GRID_CELL_SIZE))
	)


func _current_furniture_definition() -> Dictionary:
	if _build_furniture_catalog.is_empty():
		return {
			"name": "Block",
			"path": "",
			"size_cells": Vector2i(1, 1),
			"size_world": Vector3(BUILD_GRID_CELL_SIZE * 0.92, BUILD_PREVIEW_HEIGHT, BUILD_GRID_CELL_SIZE * 0.92)
		}
	return _build_furniture_catalog[current_furniture_index]


func _get_rotated_size_cells(size_cells: Vector2i, rotation_index: int) -> Vector2i:
	if rotation_index % 2 == 0:
		return size_cells
	return Vector2i(size_cells.y, size_cells.x)


func _compute_build_cells(origin_cell: Vector3, size_cells: Vector2i, rotation_index: int) -> Array[Vector2i]:
	var rotated_size: Vector2i = _get_rotated_size_cells(size_cells, rotation_index)
	var base_coords: Vector2i = _world_to_grid_coords(origin_cell)
	var cells: Array[Vector2i] = []
	for z in range(rotated_size.y):
		for x in range(rotated_size.x):
			cells.append(Vector2i(base_coords.x + x, base_coords.y + z))
	return cells


func _is_build_cells_available(cells: Array[Vector2i]) -> bool:
	for cell in cells:
		var world_center := Vector3(
			(float(cell.x) + 0.5) * BUILD_GRID_CELL_SIZE,
			_room_walk_bounds.position.y,
			(float(cell.y) + 0.5) * BUILD_GRID_CELL_SIZE
		)
		if world_center.x < _room_walk_bounds.position.x or world_center.x > _room_walk_bounds.end.x:
			return false
		if world_center.z < _room_walk_bounds.position.z or world_center.z > _room_walk_bounds.end.z:
			return false
		if _is_point_forbidden(world_center):
			return false
	for entry in _placed_furniture_entries:
		var occupied: Dictionary = entry.get("occupied", {})
		for cell in cells:
			if occupied.has(_grid_cell_key(cell.x, cell.y)):
				return false
	return true


func _rebuild_build_preview_content() -> void:
	if _build_preview_root == null:
		return
	for child in _build_preview_root.get_children():
		child.queue_free()
	_build_preview_mesh = null
	_build_preview_instance = null

	var definition := _current_furniture_definition()
	var path: String = definition.get("path", "")
	if path != "":
		var instance := _instantiate_scene(path)
		if instance != null:
			instance.name = "BuildPreviewInstance"
			_remove_embedded_gameplay_nodes(instance)
			_disable_shadows(instance)
			_build_preview_root.add_child(instance)
			_build_preview_instance = instance
			return

	_build_preview_mesh = MeshInstance3D.new()
	_build_preview_mesh.name = "BuildPreview"
	var box := BoxMesh.new()
	box.size = definition.get("size_world", Vector3(BUILD_GRID_CELL_SIZE * 0.92, BUILD_PREVIEW_HEIGHT, BUILD_GRID_CELL_SIZE * 0.92))
	_build_preview_mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = BUILD_PREVIEW_PLACEHOLDER_COLOR
	material.emission_enabled = true
	material.emission = Color(0.45, 0.9, 1.0)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_build_preview_mesh.material_override = material
	_build_preview_root.add_child(_build_preview_mesh)


func _set_preview_valid_state(valid: bool) -> void:
	var target_color: Color = BUILD_PREVIEW_PLACEHOLDER_COLOR if valid else BUILD_PREVIEW_INVALID_COLOR
	if _build_preview_mesh != null:
		var material := _build_preview_mesh.material_override as StandardMaterial3D
		if material != null:
			material.albedo_color = target_color
			material.emission = Color(0.45, 0.9, 1.0) if valid else Color(1.0, 0.24, 0.18)
	if _build_preview_instance != null:
		_set_preview_instance_tint(_build_preview_instance, valid)


func _set_preview_instance_tint(node: Node, valid: bool) -> void:
	if node is MeshInstance3D:
		var material := StandardMaterial3D.new()
		material.albedo_color = BUILD_PREVIEW_PLACEHOLDER_COLOR if valid else BUILD_PREVIEW_INVALID_COLOR
		material.emission_enabled = true
		material.emission = Color(0.45, 0.9, 1.0) if valid else Color(1.0, 0.24, 0.18)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		node.material_override = material
	for child in node.get_children():
		_set_preview_instance_tint(child, valid)


func _refresh_build_preview_state() -> void:
	if _build_preview_root == null:
		return
	if not _build_hover_cell_valid or not build_mode_enabled:
		_build_preview_root.visible = false
		return
	var definition := _current_furniture_definition()
	var size_cells: Vector2i = definition.get("size_cells", Vector2i(1, 1))
	var occupied_cells := _compute_build_cells(_build_hover_cell, size_cells, _build_hover_rotation_index)
	_build_hover_occupied = not _is_build_cells_available(occupied_cells)
	_build_preview_root.visible = true
	_build_preview_root.position = _build_hover_cell + Vector3(0.0, BUILD_PREVIEW_HEIGHT * 0.5, 0.0)
	_build_preview_root.rotation.y = _build_hover_rotation_index * PI * 0.5
	_set_preview_valid_state(not _build_hover_occupied)


func _discover_furniture_catalog() -> Array[Dictionary]:
	var catalog: Array[Dictionary] = []
	var candidate_paths: Array[String] = []
	for path in furniture_catalog_paths:
		candidate_paths.append(path)
	if candidate_paths.is_empty():
		_collect_glb_paths("res://assets/models/furniture", candidate_paths)
	for path in candidate_paths:
		var definition := _create_furniture_definition(path)
		if not definition.is_empty():
			catalog.append(definition)
	return catalog


func _collect_glb_paths(root_path: String, out_paths: Array[String]) -> void:
	if not DirAccess.dir_exists_absolute(root_path):
		return
	var dir := DirAccess.open(root_path)
	if dir == null:
		return
	dir.list_dir_begin()
	while true:
		var name := dir.get_next()
		if name == "":
			break
		if name.begins_with("."):
			continue
		var child_path := root_path.path_join(name)
		if dir.current_is_dir():
			_collect_glb_paths(child_path, out_paths)
		elif name.ends_with(".glb") or name.ends_with(".gltf"):
			out_paths.append(child_path)
	dir.list_dir_end()


func _create_furniture_definition(path: String) -> Dictionary:
	if path == "" or path == ROOM_SCENE_PATH or path == SKYBOX_SCENE_PATH or path == CAT_SCENE_PATH or path == HAND_SCENE_PATH:
		return {}
	var instance := _instantiate_scene(path)
	if instance == null:
		return {}
	_remove_embedded_gameplay_nodes(instance)
	var bounds := _compute_merged_aabb(instance)
	instance.queue_free()
	if bounds.size.x <= 0.001 or bounds.size.z <= 0.001:
		return {}
	var size_cells := Vector2i(
		max(int(ceil(bounds.size.x / BUILD_GRID_CELL_SIZE)), 1),
		max(int(ceil(bounds.size.z / BUILD_GRID_CELL_SIZE)), 1)
	)
	return {
		"name": path.get_file().get_basename(),
		"path": path,
		"size_cells": size_cells,
		"size_world": bounds.size
	}


func _update_build_hover(screen_position: Vector2) -> void:
	var floor_point = _screen_to_floor_point(screen_position)
	if floor_point == null:
		_build_hover_cell_valid = false
		if _build_preview_root != null:
			_build_preview_root.visible = false
		return
	_build_hover_cell = _snap_world_point_to_grid(floor_point)
	_build_hover_cell_valid = true
	_refresh_build_preview_state()


func _place_build_item() -> void:
	if not _build_hover_cell_valid or _placed_furniture_root == null or _build_hover_occupied:
		return
	var definition := _current_furniture_definition()
	var size_cells: Vector2i = definition.get("size_cells", Vector2i(1, 1))
	var occupied_cells := _compute_build_cells(_build_hover_cell, size_cells, _build_hover_rotation_index)
	if not _is_build_cells_available(occupied_cells):
		_build_hover_occupied = true
		_refresh_build_preview_state()
		return
	var furniture := Node3D.new()
	furniture.name = "Furniture_%d_%s" % [_placed_furniture_root.get_child_count(), definition.get("name", "item")]
	var path: String = definition.get("path", "")
	if path != "":
		var instance := _instantiate_scene(path)
		if instance != null:
			instance.name = "Visual"
			_remove_embedded_gameplay_nodes(instance)
			furniture.add_child(instance)
	else:
		var mesh_instance := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = definition.get("size_world", Vector3(BUILD_GRID_CELL_SIZE * 0.92, BUILD_PREVIEW_HEIGHT, BUILD_GRID_CELL_SIZE * 0.92))
		mesh_instance.mesh = box
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.86, 0.84, 0.8, 1.0)
		material.roughness = 0.88
		mesh_instance.material_override = material
		furniture.add_child(mesh_instance)
	var body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	var size_world: Vector3 = definition.get("size_world", Vector3(BUILD_GRID_CELL_SIZE * 0.92, BUILD_PREVIEW_HEIGHT, BUILD_GRID_CELL_SIZE * 0.92))
	shape.size = Vector3(
		max(float(size_cells.x) * BUILD_GRID_CELL_SIZE * 0.92, size_world.x),
		max(BUILD_PREVIEW_HEIGHT, size_world.y),
		max(float(size_cells.y) * BUILD_GRID_CELL_SIZE * 0.92, size_world.z)
	)
	collision.shape = shape
	body.add_child(collision)
	furniture.add_child(body)
	furniture.position = _build_hover_cell + Vector3(0.0, shape.size.y * 0.5, 0.0)
	furniture.rotation.y = _build_hover_rotation_index * PI * 0.5
	_placed_furniture_root.add_child(furniture)
	var occupied: Dictionary = {}
	for cell in occupied_cells:
		occupied[_grid_cell_key(cell.x, cell.y)] = true
	_placed_furniture_entries.append({
		"node": furniture,
		"occupied": occupied
	})
	_refresh_build_preview_state()


func _find_placed_furniture_at_cell(world_point: Vector3) -> Node3D:
	var cell_coords := _world_to_grid_coords(_snap_world_point_to_grid(world_point))
	var key := _grid_cell_key(cell_coords.x, cell_coords.y)
	for entry in _placed_furniture_entries:
		if entry.get("occupied", {}).has(key):
			return entry.get("node")
	return null


func _remove_placed_furniture_at_screen(screen_position: Vector2) -> bool:
	var floor_point = _screen_to_floor_point(screen_position)
	if floor_point == null:
		return false
	var target := _find_placed_furniture_at_cell(floor_point)
	if target == null:
		return false
	for i in range(_placed_furniture_entries.size() - 1, -1, -1):
		if _placed_furniture_entries[i].get("node") == target:
			_placed_furniture_entries.remove_at(i)
			break
	target.queue_free()
	_refresh_build_preview_state()
	return true


func _setup_command_indicator() -> void:
	if _command_indicator_root == null:
		return
	if _command_indicator_mesh == null:
		_command_indicator_mesh = MeshInstance3D.new()
		_command_indicator_mesh.name = "CommandIndicator"
		var sphere := SphereMesh.new()
		sphere.radius = 0.16
		sphere.height = 0.32
		_command_indicator_mesh.mesh = sphere
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.4, 0.8, 1.0, 0.9)
		material.emission_enabled = true
		material.emission = Color(0.35, 0.75, 1.0)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_command_indicator_mesh.material_override = material
		_command_indicator_root.add_child(_command_indicator_mesh)
	_command_indicator_root.visible = false


func _instantiate_scene(path: String) -> Node3D:
	var scene := load(path) as PackedScene
	if scene == null:
		push_error("Could not load scene: %s" % path)
		return null

	var node := scene.instantiate()
	if node is Node3D:
		return node

	push_error("Scene root is not Node3D: %s" % path)
	node.queue_free()
	return null


func _remove_embedded_gameplay_nodes(node: Node) -> void:
	for child in node.get_children():
		if child is Camera3D or child is Light3D:
			child.queue_free()
			continue
		_remove_embedded_gameplay_nodes(child)


func _disable_shadows(node: Node) -> void:
	if node is GeometryInstance3D:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	for child in node.get_children():
		_disable_shadows(child)


func _normalize_cat_scale(cat: Node3D) -> void:
	var bounds := _compute_merged_aabb(cat)
	if bounds.size.y <= 0.0001:
		return

	var scale_factor := CAT_DESIRED_HEIGHT / bounds.size.y
	cat.scale *= Vector3.ONE * scale_factor
	var scaled_bounds := _compute_merged_aabb(cat)
	_cat_ground_offset = CAT_HEIGHT_OFFSET - scaled_bounds.position.y
	_cat_surface_height = _cat_ground_offset


func _setup_cat_collider(cat: Node3D) -> void:
	if _cat_collider == null:
		_cat_collider = Area3D.new()
		_cat_collider.name = "CatCollider"
		_cat_collider.collision_layer = 2
		_cat_collider.collision_mask = 0
		_cat_pivot.add_child(_cat_collider)
	if _cat_collision_shape == null:
		_cat_collision_shape = CollisionShape3D.new()
		_cat_collision_shape.name = "CatCollisionShape"
		_cat_collider.add_child(_cat_collision_shape)

	var bounds := _compute_merged_aabb(cat)
	if bounds.size.y <= 0.0001:
		return

	var capsule := _cat_collision_shape.shape as CapsuleShape3D
	if capsule == null:
		capsule = CapsuleShape3D.new()
		_cat_collision_shape.shape = capsule

	capsule.radius = max(bounds.size.x, bounds.size.z) * 0.22
	capsule.height = max(bounds.size.y - capsule.radius * 2.0, 0.2)
	_cat_collision_shape.position = Vector3(0.0, bounds.position.y + bounds.size.y * 0.5, 0.0)


func _is_cat_position_blocked(position: Vector3) -> bool:
	if _cat_collision_shape == null or _cat_collision_shape.shape == null:
		return false
	var space_state := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _cat_collision_shape.shape
	query.transform = Transform3D(Basis.IDENTITY, position + _cat_collision_shape.position)
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	if _cat_collider != null:
		query.exclude = [_cat_collider.get_rid()]
	var results: Array[Dictionary] = space_state.intersect_shape(query, 8)
	return not results.is_empty()


func _resolve_cat_collision(current_position: Vector3, next_position: Vector3) -> Vector3:
	if not _is_cat_position_blocked(next_position):
		return next_position

	var try_x := Vector3(next_position.x, next_position.y, current_position.z)
	if not _is_cat_position_blocked(try_x):
		return try_x

	var try_z := Vector3(current_position.x, next_position.y, next_position.z)
	if not _is_cat_position_blocked(try_z):
		return try_z

	return current_position


func _compute_merged_aabb(node: Node) -> AABB:
	var has_bounds := false
	var merged := AABB()

	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(node, meshes)
	for mesh in meshes:
		var local_aabb := mesh.get_aabb()
		for corner in _get_aabb_corners(local_aabb):
			var world_corner: Vector3 = mesh.global_transform * corner
			var root_local_corner: Vector3 = to_local(world_corner)
			if not has_bounds:
				merged = AABB(root_local_corner, Vector3.ZERO)
				has_bounds = true
			else:
				merged = merged.expand(root_local_corner)

	if has_bounds:
		return merged
	return AABB(Vector3.ZERO, Vector3.ONE)


func _get_aabb_corners(aabb: AABB) -> Array[Vector3]:
	var p := aabb.position
	var s := aabb.size
	return [
		p,
		p + Vector3(s.x, 0.0, 0.0),
		p + Vector3(0.0, s.y, 0.0),
		p + Vector3(0.0, 0.0, s.z),
		p + Vector3(s.x, s.y, 0.0),
		p + Vector3(s.x, 0.0, s.z),
		p + Vector3(0.0, s.y, s.z),
		p + s
	]


func _collect_meshes(node: Node, meshes: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and node.mesh != null:
		meshes.append(node)

	for child in node.get_children():
		_collect_meshes(child, meshes)


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node

	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found

	return null


func _build_cat_animation_map() -> void:
	if _cat_animation_player == null:
		return

	_cat_animation_map = {
		"walk": _pick_first_animation(["Walk_F_IP", "Walk_F_RM", "Walk_L_IP", "Walk_R_IP"]),
		"trot": _pick_first_animation(["Trot_F_IP", "Trot_F_RM", "Trot_L_IP", "Trot_R_IP"]),
		"run": _pick_first_animation(["Run_F_IP", "Run_F_RM", "Run_L_IP", "Run_R_IP"]),
		"idle": _pick_first_animation(_cat_idle_cycle),
		"turn_left": _pick_first_animation(["Turn_L_IP", "Turn_90_L_IP", "Turn_L_RM", "Turn_90_L_RM"]),
		"turn_right": _pick_first_animation(["Turn_R_IP", "Turn_90_R_IP", "Turn_R_RM", "Turn_90_R_RM"]),
		"turn_left_90": _pick_first_animation(["Turn_90_L_IP", "Turn_L_IP", "Turn_90_L_RM", "Turn_L_RM"]),
		"turn_right_90": _pick_first_animation(["Turn_90_R_IP", "Turn_R_IP", "Turn_90_R_RM", "Turn_R_RM"]),
		"turn_left_180": _pick_first_animation(["Turn_180_L_IP", "Turn_90_L_IP", "Turn_180_L_RM", "Turn_90_L_RM"]),
		"turn_right_180": _pick_first_animation(["Turn_180_R_IP", "Turn_90_R_IP", "Turn_180_R_RM", "Turn_90_R_RM"]),
		"crouch_turn_left": _pick_first_animation(["Crouch_turn_L_IP", "Crouch_turn_L_RM", "Turn_90_L_IP"]),
		"crouch_turn_right": _pick_first_animation(["Crouch_turn_R_IP", "Crouch_turn_R_RM", "Turn_90_R_IP"]),
		"sit_start": _pick_first_animation(["Sit_start"]),
		"sit_loop": _pick_first_animation(_cat_sit_cycle),
		"sit_end": _pick_first_animation(["Sit_end"]),
		"groom_sit": _pick_first_animation(["Caress_sit", "Caress_idle"]),
		"groom_lie": _pick_first_animation(["Caress_lie", "Caress_idle"]),
		"groom_idle": _pick_first_animation(["Caress_idle"]),
		"lie_start": _pick_first_animation(["Lie_start", "Lie_start_sit"]),
		"lie_loop": _pick_first_animation(["Lie", "Sleep"]),
		"lie_end": _pick_first_animation(["Lie_end", "Sleep_end", "Sit_start_lie"]),
		"sleep_start": _pick_first_animation(["Sleep_start", "Lie_start"]),
		"sleep_loop": _pick_first_animation(["Sleep", "Lie"]),
		"sleep_end": _pick_first_animation(["Sleep_end", "Lie_end"]),
		"eat_start": _pick_first_animation(["Drink_Eat_start"]),
		"eat_loop": _pick_first_animation(["Eat", "Drink"]),
		"eat_end": _pick_first_animation(["Drink_Eat_end"]),
		"drink_start": _pick_first_animation(["Drink_Eat_start"]),
		"drink_loop": _pick_first_animation(["Drink", "Eat"]),
		"drink_end": _pick_first_animation(["Drink_Eat_end"]),
		"crouch_start": _pick_first_animation(["Crouch_idle_start", "Crouch_F_IP"]),
		"crouch_loop": _pick_first_animation(["Crouch_idle", "Crouch_F_IP", "Crouch_B_IP"]),
		"crouch_end": _pick_first_animation(["Crouch_idle_end"]),
		"play": _pick_first_animation(["Attack_trot_IP", "Attack_run_IP", "Attack_1", "Attack_2", "Attack_3"]),
		"aggression": _pick_first_animation(["Agression_astart", "Agression"]),
		"fear": _pick_first_animation(["Fear_IP", "Fear_RM"]),
		"jump": _pick_first_animation(["Jump_run_IP", "Jump_trot_IP", "Jump_Place", "Jump_up_IP", "Jump_up_long_IP"])
	}


func _pick_first_animation(candidates: Array) -> String:
	if _cat_animation_player == null:
		return ""

	for candidate in candidates:
		if _cat_animation_player.has_animation(candidate):
			return candidate
	return ""


func _play_cat_animation(animation_name: String, custom_speed: float = 1.0) -> void:
	if _cat_animation_player == null or animation_name == "":
		return
	if _cat_animation_player.current_animation == animation_name and _cat_animation_player.is_playing():
		return
	_cat_animation_player.play(animation_name, 0.2, custom_speed)


func _play_hand_animation(animation_name: String, custom_speed: float = 1.0, from_end: bool = false) -> void:
	if _hand_animation_player == null or animation_name == "":
		return
	_hand_animation_player.play(animation_name, 0.03, custom_speed, from_end)


func _trigger_hand_tap(screen_position: Vector2, swipe_in: bool = false) -> void:
	if _hand_animation_player == null:
		return
	_hand_screen_position = screen_position
	_hand_target_screen_position = screen_position
	_hand_current_screen_position = screen_position
	if swipe_in:
		_hand_current_screen_position += Vector2(180.0, 140.0)
	_hand_visible_timer = HAND_SHOW_DURATION
	_hand_root.visible = true
	if _hand_animation_player.has_animation("GrabHold"):
		_play_hand_animation("GrabHold", 1.6)
		_hand_is_holding = true
		_hand_tap_timer = HAND_TAP_RELEASE_DELAY
	elif _hand_animation_player.has_animation("GrabRelease"):
		_play_hand_animation("GrabRelease", 1.4, true)


func _trigger_hand_pet_sequence(screen_position: Vector2, strokes: int = 3) -> void:
	_hand_pet_base_screen_position = screen_position
	_hand_pet_strokes_remaining = max(strokes - 1, 0)
	_hand_pet_repeat_timer = HAND_PET_REPEAT_DELAY
	_trigger_hand_tap(screen_position, true)


func _resolve_long_press_state(duration_ms: int) -> String:
	if duration_ms >= VERY_LONG_TAP_MIN_DURATION_MS:
		return CAT_STATE_PLAY
	return CAT_STATE_CROUCH


func _show_command_indicator(world_point: Vector3, state_name: String) -> void:
	if _command_indicator_root == null or _command_indicator_mesh == null:
		return
	var material := _command_indicator_mesh.material_override as StandardMaterial3D
	if material != null:
		if state_name == CAT_STATE_PLAY:
			material.albedo_color = Color(1.0, 0.72, 0.28, 0.92)
			material.emission = Color(1.0, 0.55, 0.15)
		else:
			material.albedo_color = Color(0.4, 0.82, 1.0, 0.92)
			material.emission = Color(0.35, 0.75, 1.0)
	_command_indicator_root.visible = true
	_command_indicator_root.position = world_point + Vector3(0.0, 0.18, 0.0)
	_command_indicator_root.scale = Vector3.ONE
	_command_indicator_timer = COMMAND_INDICATOR_DURATION


func _choose_rest_state() -> String:
	var roll := randf()
	if _cat_is_on_perch:
		if _cat_current_perch_type == PERCH_SLEEP:
			if roll < 0.72 and _cat_animation_map.get("sleep_start", "") != "":
				return CAT_STATE_SLEEP
			if roll < 0.9 and _cat_animation_map.get("groom_lie", "") != "":
				return CAT_STATE_GROOM_LIE
			return CAT_STATE_IDLE
		if _cat_current_perch_type == PERCH_SIT:
			if roll < 0.6 and _cat_animation_map.get("sit_start", "") != "":
				return CAT_STATE_SIT
			if roll < 0.85 and _cat_animation_map.get("groom_sit", "") != "":
				return CAT_STATE_GROOM_SIT
			return CAT_STATE_IDLE
		if _cat_current_perch_type == PERCH_GROOM:
			if roll < 0.55 and _cat_animation_map.get("groom_sit", "") != "":
				return CAT_STATE_GROOM_SIT
			if roll < 0.82 and _cat_animation_map.get("groom_lie", "") != "":
				return CAT_STATE_GROOM_LIE
			return CAT_STATE_IDLE
		if _cat_current_perch_type == PERCH_PLAY:
			if roll < 0.55 and _cat_animation_map.get("play", "") != "":
				return CAT_STATE_PLAY
			if roll < 0.82 and _cat_animation_map.get("crouch_loop", "") != "":
				return CAT_STATE_CROUCH
			return CAT_STATE_IDLE
		if _cat_current_perch_type == PERCH_OBSERVE:
			if roll < 0.42 and _cat_animation_map.get("sit_start", "") != "":
				return CAT_STATE_SIT
			if roll < 0.78 and _cat_animation_map.get("crouch_loop", "") != "":
				return CAT_STATE_CROUCH
			return CAT_STATE_IDLE
		if _cat_current_perch_type == PERCH_FOOD:
			if _cat_animation_map.get("eat_start", "") != "":
				return CAT_STATE_EAT
			return CAT_STATE_IDLE
		if _cat_current_perch_type == PERCH_WATER:
			if _cat_animation_map.get("drink_start", "") != "":
				return CAT_STATE_DRINK
			return CAT_STATE_IDLE
		if roll < 0.35 and _cat_animation_map.get("groom_lie", "") != "":
			return CAT_STATE_GROOM_LIE
		if roll < 0.62 and _cat_animation_map.get("lie_start", "") != "":
			return CAT_STATE_LIE
		if roll < 0.84 and _cat_animation_map.get("groom_sit", "") != "":
			return CAT_STATE_GROOM_SIT
		return CAT_STATE_IDLE
	if roll < 0.12 and _cat_animation_map.get("groom_lie", "") != "":
		return CAT_STATE_GROOM_LIE
	if roll < 0.28 and _cat_animation_map.get("groom_sit", "") != "":
		return CAT_STATE_GROOM_SIT
	if roll < 0.46 and _cat_animation_map.get("lie_start", "") != "":
		return CAT_STATE_LIE
	if roll < 0.72 and _cat_animation_map.get("sit_start", "") != "":
		return CAT_STATE_SIT
	return CAT_STATE_IDLE


func _enter_cat_state(new_state: String) -> void:
	_cat_state = new_state
	_cat_state_time = 0.0

	match new_state:
		CAT_STATE_WALK:
			_cat_state_duration = randf_range(CAT_MOVE_MIN, CAT_MOVE_MAX)
			_pick_new_cat_destination(false)
			_play_cat_animation(_cat_animation_map.get("walk", ""), 1.0)
		CAT_STATE_TROT:
			_cat_state_duration = randf_range(1.8, 3.4)
			_pick_new_cat_destination(false)
			_play_cat_animation(_cat_animation_map.get("trot", ""), 1.1)
		CAT_STATE_IDLE:
			_cat_state_duration = randf_range(CAT_REST_MIN, CAT_REST_MAX)
			var idle_name: String = _cat_idle_cycle[_cat_current_idle_index % _cat_idle_cycle.size()]
			_cat_current_idle_index += 1
			_play_cat_animation(_pick_first_animation([idle_name, _cat_animation_map.get("idle", "")]))
		CAT_STATE_SLEEP:
			_cat_state_duration = randf_range(5.0, 9.0)
			_play_cat_animation(_cat_animation_map.get("sleep_start", ""))
		CAT_STATE_SLEEP_END:
			_cat_state_duration = 0.7
			_play_cat_animation(_cat_animation_map.get("sleep_end", ""))
		CAT_STATE_SIT:
			_cat_state_duration = randf_range(3.0, 5.5)
			_play_cat_animation(_cat_animation_map.get("sit_start", ""))
		CAT_STATE_SIT_END:
			_cat_state_duration = 0.45
			_play_cat_animation(_cat_animation_map.get("sit_end", ""))
		CAT_STATE_GROOM_SIT:
			_cat_state_duration = randf_range(2.0, 4.0)
			_play_cat_animation(_cat_animation_map.get("groom_sit", ""))
		CAT_STATE_LIE:
			_cat_state_duration = randf_range(4.5, 7.0)
			_play_cat_animation(_cat_animation_map.get("lie_start", ""))
		CAT_STATE_LIE_END:
			_cat_state_duration = 0.6
			_play_cat_animation(_cat_animation_map.get("lie_end", ""))
		CAT_STATE_EAT:
			_cat_state_duration = randf_range(2.8, 4.2)
			_play_cat_animation(_cat_animation_map.get("eat_start", ""))
		CAT_STATE_DRINK:
			_cat_state_duration = randf_range(2.2, 3.4)
			_play_cat_animation(_cat_animation_map.get("drink_start", ""))
		CAT_STATE_CROUCH:
			_cat_state_duration = randf_range(2.0, 3.6)
			_play_cat_animation(_cat_animation_map.get("crouch_start", ""))
		CAT_STATE_PLAY:
			_cat_state_duration = randf_range(1.2, 2.4)
			_play_cat_animation(_cat_animation_map.get("play", ""))
		CAT_STATE_GROOM_LIE:
			_cat_state_duration = randf_range(2.5, 4.5)
			_play_cat_animation(_cat_animation_map.get("groom_lie", ""))
		CAT_STATE_JUMP:
			_cat_state_duration = 0.9
			_cat_jump_triggered = false
			_play_cat_animation(_cat_animation_map.get("jump", ""), 1.0)
		CAT_STATE_TURN_LEFT:
			_cat_state_duration = 0.45 if _cat_turn_animation_name.find("180") == -1 else 0.62
			_play_cat_animation(_cat_turn_animation_name if _cat_turn_animation_name != "" else _cat_animation_map.get("turn_left", ""), 1.1)
		CAT_STATE_TURN_RIGHT:
			_cat_state_duration = 0.45 if _cat_turn_animation_name.find("180") == -1 else 0.62
			_play_cat_animation(_cat_turn_animation_name if _cat_turn_animation_name != "" else _cat_animation_map.get("turn_right", ""), 1.1)


func _update_cat_state(delta: float) -> void:
	_cat_state_time += delta

	match _cat_state:
		CAT_STATE_WALK:
			if _cat_move_progress >= 1.0:
				if _cat_forced_arrival_state != "":
					var forced_state: String = _cat_forced_arrival_state
					_cat_forced_arrival_state = ""
					_enter_cat_state(forced_state)
					return
				if not _cat_is_on_perch and not _cat_perch_points.is_empty() and randf() < CAT_JUMP_TO_PERCH_CHANCE:
					if _prepare_cat_jump(true, _choose_perch_preference()):
						_enter_cat_state(CAT_STATE_JUMP)
					else:
						_enter_cat_state(_choose_rest_state())
				else:
					_enter_cat_state(_choose_rest_state())
				return
			if _cat_state_time >= _cat_state_duration:
				if randf() < 0.28 and _cat_animation_map.get("trot", "") != "":
					_enter_cat_state(CAT_STATE_TROT)
				else:
					_enter_cat_state(_choose_rest_state())
		CAT_STATE_TROT:
			if _cat_move_progress >= 1.0:
				if _cat_forced_arrival_state != "":
					var forced_state_trot: String = _cat_forced_arrival_state
					_cat_forced_arrival_state = ""
					_enter_cat_state(forced_state_trot)
					return
				if not _cat_is_on_perch and not _cat_perch_points.is_empty() and randf() < 0.35:
					if _prepare_cat_jump(true, _choose_perch_preference(true)):
						_enter_cat_state(CAT_STATE_JUMP)
					else:
						_enter_cat_state(_choose_rest_state())
				else:
					_enter_cat_state(_choose_rest_state())
				return
			if _cat_state_time >= _cat_state_duration:
				_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_IDLE:
			if _cat_state_time >= _cat_state_duration:
				if _cat_is_on_perch and randf() < CAT_JUMP_DOWN_CHANCE and _prepare_cat_jump(false):
					_enter_cat_state(CAT_STATE_JUMP)
				else:
					_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_SLEEP:
			if _cat_state_time >= 0.8 and _cat_animation_player.current_animation == _cat_animation_map.get("sleep_start", ""):
				_play_cat_animation(_cat_animation_map.get("sleep_loop", ""))
			if _cat_state_time >= _cat_state_duration:
				if _cat_animation_map.get("sleep_end", "") != "":
					_enter_cat_state(CAT_STATE_SLEEP_END)
				else:
					_enter_cat_state(CAT_STATE_IDLE)
		CAT_STATE_SLEEP_END:
			if _cat_state_time >= _cat_state_duration:
				if _cat_is_on_perch and randf() < CAT_JUMP_DOWN_CHANCE and _prepare_cat_jump(false):
					_enter_cat_state(CAT_STATE_JUMP)
				else:
					_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_SIT:
			if _cat_state_time >= 0.55 and _cat_animation_player.current_animation == _cat_animation_map.get("sit_start", ""):
				var sit_name: String = _cat_sit_cycle[_cat_current_sit_index % _cat_sit_cycle.size()]
				_cat_current_sit_index += 1
				_play_cat_animation(_pick_first_animation([sit_name, _cat_animation_map.get("sit_loop", "")]))
			if _cat_state_time >= _cat_state_duration:
				if _cat_animation_map.get("sit_end", "") != "":
					_enter_cat_state(CAT_STATE_SIT_END)
				else:
					_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_SIT_END:
			if _cat_state_time >= _cat_state_duration:
				if _cat_is_on_perch and randf() < CAT_JUMP_DOWN_CHANCE and _prepare_cat_jump(false):
					_enter_cat_state(CAT_STATE_JUMP)
				else:
					_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_GROOM_SIT:
			if _cat_state_time >= _cat_state_duration:
				if _cat_animation_map.get("sit_end", "") != "":
					_enter_cat_state(CAT_STATE_SIT_END)
				else:
					_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_LIE:
			if _cat_state_time >= 0.7 and _cat_animation_player.current_animation == _cat_animation_map.get("lie_start", ""):
				_play_cat_animation(_cat_animation_map.get("lie_loop", ""))
			if _cat_state_time >= _cat_state_duration:
				if _cat_animation_map.get("lie_end", "") != "":
					_enter_cat_state(CAT_STATE_LIE_END)
				else:
					_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_LIE_END:
			if _cat_state_time >= _cat_state_duration:
				if _cat_is_on_perch and randf() < CAT_JUMP_DOWN_CHANCE and _prepare_cat_jump(false):
					_enter_cat_state(CAT_STATE_JUMP)
				else:
					_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_EAT:
			if _cat_state_time >= 0.4 and _cat_animation_player.current_animation == _cat_animation_map.get("eat_start", ""):
				_play_cat_animation(_cat_animation_map.get("eat_loop", ""))
			if _cat_state_time >= _cat_state_duration:
				if _cat_animation_map.get("eat_end", "") != "":
					_play_cat_animation(_cat_animation_map.get("eat_end", ""))
				_enter_cat_state(CAT_STATE_IDLE)
		CAT_STATE_DRINK:
			if _cat_state_time >= 0.4 and _cat_animation_player.current_animation == _cat_animation_map.get("drink_start", ""):
				_play_cat_animation(_cat_animation_map.get("drink_loop", ""))
			if _cat_state_time >= _cat_state_duration:
				if _cat_animation_map.get("drink_end", "") != "":
					_play_cat_animation(_cat_animation_map.get("drink_end", ""))
				_enter_cat_state(CAT_STATE_IDLE)
		CAT_STATE_CROUCH:
			if _cat_state_time >= 0.35 and _cat_animation_player.current_animation == _cat_animation_map.get("crouch_start", ""):
				_play_cat_animation(_cat_animation_map.get("crouch_loop", ""))
			if _cat_state_time >= _cat_state_duration:
				if _cat_animation_map.get("crouch_end", "") != "":
					_play_cat_animation(_cat_animation_map.get("crouch_end", ""))
				_enter_cat_state(CAT_STATE_IDLE)
		CAT_STATE_PLAY:
			if _cat_state_time >= _cat_state_duration:
				if randf() < 0.4 and _cat_animation_map.get("crouch_loop", "") != "":
					_enter_cat_state(CAT_STATE_CROUCH)
				else:
					_enter_cat_state(CAT_STATE_IDLE)
		CAT_STATE_GROOM_LIE:
			if _cat_state_time >= _cat_state_duration:
				if _cat_animation_map.get("lie_end", "") != "":
					_enter_cat_state(CAT_STATE_LIE_END)
				else:
					_enter_cat_state(CAT_STATE_WALK)
		CAT_STATE_JUMP:
			if not _cat_jump_triggered and _cat_state_time > 0.12:
				_cat_jump_triggered = true
			if _cat_state_time >= _cat_state_duration:
				_cat_surface_height = _cat_move_to.y
				_cat_is_on_perch = _cat_surface_height > _cat_ground_offset + 0.2
				_cat_current_perch_type = _cat_target_perch_type if _cat_is_on_perch else PERCH_ANY
				_cat_current_perch_index = _cat_target_perch_index if _cat_is_on_perch else -1
				if _cat_current_perch_index >= 0 and _cat_current_perch_index < _cat_perch_last_used_ms.size():
					_cat_perch_last_used_ms[_cat_current_perch_index] = Time.get_ticks_msec()
				if _cat_is_on_perch:
					_enter_cat_state(_choose_rest_state())
				else:
					_cat_current_perch_index = -1
					_enter_cat_state(CAT_STATE_TROT if randf() < 0.4 else CAT_STATE_WALK)
		CAT_STATE_TURN_LEFT, CAT_STATE_TURN_RIGHT:
			if _cat_state_time >= _cat_state_duration:
				_cat_facing_yaw = _cat_turn_target_yaw
				_enter_cat_state(_cat_turn_return_state)


func _try_start_turn(target_yaw: float, return_state: String) -> bool:
	if _cat_turn_hold > 0.0:
		return false

	var angle_delta: float = wrapf(target_yaw - _cat_facing_yaw, -PI, PI)
	var abs_delta: float = abs(angle_delta)
	if abs_delta < CAT_TURN_TRIGGER_ANGLE:
		return false

	var turning_left: bool = angle_delta > 0.0
	var is_180: bool = abs_delta >= CAT_TURN_180_ANGLE
	_cat_turn_target_yaw = target_yaw
	_cat_turn_return_state = return_state
	_cat_turn_hold = CAT_TURN_COOLDOWN

	var use_crouch_turn: bool = _cat_current_perch_type == PERCH_OBSERVE or _cat_state == CAT_STATE_CROUCH
	if turning_left:
		if use_crouch_turn and not is_180:
			_cat_turn_animation_name = _cat_animation_map.get("crouch_turn_left", _cat_animation_map.get("turn_left_90", _cat_animation_map.get("turn_left", "")))
		elif return_state == CAT_STATE_TROT:
			_cat_turn_animation_name = _cat_animation_map.get("turn_left", _cat_animation_map.get("turn_left_90", ""))
		else:
			_cat_turn_animation_name = _cat_animation_map.get("turn_left_180" if is_180 else "turn_left_90", _cat_animation_map.get("turn_left", ""))
		_enter_cat_state(CAT_STATE_TURN_LEFT)
	else:
		if use_crouch_turn and not is_180:
			_cat_turn_animation_name = _cat_animation_map.get("crouch_turn_right", _cat_animation_map.get("turn_right_90", _cat_animation_map.get("turn_right", "")))
		elif return_state == CAT_STATE_TROT:
			_cat_turn_animation_name = _cat_animation_map.get("turn_right", _cat_animation_map.get("turn_right_90", ""))
		else:
			_cat_turn_animation_name = _cat_animation_map.get("turn_right_180" if is_180 else "turn_right_90", _cat_animation_map.get("turn_right", ""))
		_enter_cat_state(CAT_STATE_TURN_RIGHT)
	return true


func _update_cat_motion(delta: float) -> void:
	if _cat_visual == null:
		return

	if _hand_tap_timer >= 0.0:
		_hand_tap_timer -= delta
		if _hand_tap_timer <= 0.0:
			_hand_tap_timer = -1.0
			if _hand_is_holding and _hand_animation_player != null and _hand_animation_player.has_animation("GrabRelease"):
				_play_hand_animation("GrabRelease", 1.5)
				_hand_is_holding = false
	if _hand_pet_repeat_timer >= 0.0:
		_hand_pet_repeat_timer -= delta
		if _hand_pet_repeat_timer <= 0.0:
			if _hand_pet_strokes_remaining > 0:
				var stroke_index: int = _hand_pet_strokes_remaining
				var offset := Vector2(12.0 if stroke_index % 2 == 0 else -12.0, -8.0 + float(stroke_index % 3) * 4.0)
				_trigger_hand_tap(_hand_pet_base_screen_position + offset, true)
				_hand_pet_strokes_remaining -= 1
				_hand_pet_repeat_timer = HAND_PET_REPEAT_DELAY
			else:
				_hand_pet_repeat_timer = -1.0

	var locomotion_speed := 0.0
	if _cat_state == CAT_STATE_WALK:
		locomotion_speed = CAT_WALK_SPEED
	elif _cat_state == CAT_STATE_TROT:
		locomotion_speed = CAT_TROT_SPEED
	elif _cat_state == CAT_STATE_JUMP:
		locomotion_speed = CAT_JUMP_SPEED

	var current_position := _cat_pivot.position
	var next_position := current_position
	var target_delta := _cat_move_to - current_position
	target_delta.y = 0.0
	var target_distance := target_delta.length()
	var total_path_distance: float = max(_cat_move_from.distance_to(_cat_move_to), 0.001)
	var desired_yaw := _cat_facing_yaw
	if target_distance > 0.001:
		var tangent_preview: Vector3 = _evaluate_cat_path_tangent(clampf(_cat_move_progress + 0.06, 0.0, 1.0))
		tangent_preview.y = 0.0
		if tangent_preview.length() > 0.001:
			desired_yaw = atan2(tangent_preview.x, tangent_preview.z)
		else:
			desired_yaw = atan2(target_delta.x, target_delta.z)

	if (_cat_state == CAT_STATE_WALK or _cat_state == CAT_STATE_TROT) and target_distance > 0.001:
		if _try_start_turn(desired_yaw, _cat_state):
			return
	if _cat_state == CAT_STATE_JUMP:
		var jump_total: float = max(_cat_move_from.distance_to(_cat_move_to), 0.001)
		var jump_step: float = min(jump_total, locomotion_speed * delta)
		_cat_move_progress = clampf(_cat_move_progress + jump_step / jump_total, 0.0, 1.0)
		next_position = _cat_move_from.lerp(_cat_move_to, _cat_move_progress)
	elif _cat_state == CAT_STATE_TURN_LEFT or _cat_state == CAT_STATE_TURN_RIGHT:
		next_position = current_position
	elif locomotion_speed > 0.0 and target_distance > 0.001:
		var slowdown_factor: float = clampf(target_distance / CAT_SLOWDOWN_DISTANCE, 0.32, 1.0)
		var step: float = min(total_path_distance, locomotion_speed * slowdown_factor * delta)
		_cat_move_progress = clampf(_cat_move_progress + step / total_path_distance, 0.0, 1.0)
		next_position = _evaluate_cat_path(_cat_move_progress)
	else:
		_cat_move_progress = 1.0

	if _cat_state != CAT_STATE_JUMP:
		next_position = _clamp_point_to_walk_bounds(next_position)
		next_position = _resolve_cat_collision(current_position, next_position)

	var move_delta := next_position - current_position
	move_delta.y = 0.0
	var yaw := _cat_facing_yaw
	if _cat_state == CAT_STATE_TURN_LEFT or _cat_state == CAT_STATE_TURN_RIGHT:
		yaw = _cat_turn_target_yaw
	elif _cat_state == CAT_STATE_CROUCH and _observe_look_timer > 0.0:
		var observe_delta: Vector3 = _observe_look_target - _cat_pivot.position
		observe_delta.y = 0.0
		if observe_delta.length() > 0.001:
			yaw = atan2(observe_delta.x, observe_delta.z)
	elif move_delta.length() > 0.001:
		var tangent: Vector3 = _evaluate_cat_path_tangent(_cat_move_progress)
		tangent.y = 0.0
		if tangent.length() > 0.001:
			yaw = atan2(tangent.x, tangent.z)
		else:
			yaw = atan2(move_delta.x, move_delta.z)

	if locomotion_speed > 0.0:
		if _cat_state == CAT_STATE_TROT:
			if _cat_animation_map.get("run", "") != "" and _cat_move_progress > 0.45 and _cat_move_from.distance_to(_cat_move_to) > 5.0:
				_play_cat_animation(_cat_animation_map.get("run", ""), 1.08)
			else:
				_play_cat_animation(_cat_animation_map.get("trot", ""), 1.1)
		else:
			_play_cat_animation(_cat_animation_map.get("walk", ""), 1.0)

	var height := _cat_surface_height
	if _cat_state == CAT_STATE_JUMP:
		var t := clampf(_cat_state_time / max(_cat_state_duration, 0.001), 0.0, 1.0)
		height = lerpf(_cat_move_from.y, _cat_move_to.y, _cat_move_progress) + sin(t * PI) * CAT_JUMP_HEIGHT

	_cat_pivot.position = Vector3(next_position.x, height, next_position.z)
	_cat_pivot.rotation.y = rotate_toward(
		_cat_pivot.rotation.y,
		yaw + CAT_FORWARD_YAW_OFFSET,
		CAT_TURN_SPEED * delta
	)

	_cat_turn_hold = max(_cat_turn_hold - delta, 0.0)
	_observe_look_timer = max(_observe_look_timer - delta, -1.0)
	_cat_facing_yaw = yaw


func _pick_new_cat_destination(allow_perch: bool = false) -> void:
	_cat_forced_arrival_state = ""
	if allow_perch and not _cat_perch_points.is_empty():
		var perch_index := _pick_perch_index(_choose_perch_preference())
		if perch_index >= 0:
			_configure_cat_path(_cat_perch_points[perch_index], 0.95)
			_cat_target_perch_type = _cat_perch_types[perch_index]
			_cat_target_perch_index = perch_index
		else:
			_configure_cat_path(_random_floor_point(), 1.0)
			_cat_target_perch_type = PERCH_ANY
			_cat_target_perch_index = -1
	else:
		_configure_cat_path(_random_floor_point(), 1.0)
		_cat_target_perch_type = PERCH_ANY
		_cat_target_perch_index = -1


func _choose_perch_preference(prefer_active: bool = false) -> String:
	var roll := randf()
	if prefer_active:
		if roll < 0.34:
			return PERCH_PLAY
		if roll < 0.58:
			return PERCH_OBSERVE
		if roll < 0.76:
			return PERCH_JUMP
		return PERCH_ANY

	if roll < 0.24:
		return PERCH_SLEEP
	if roll < 0.48:
		return PERCH_SIT
	if roll < 0.66:
		return PERCH_GROOM
	if roll < 0.78:
		return PERCH_OBSERVE
	if roll < 0.88:
		return PERCH_PLAY
	if roll < 0.94:
		return PERCH_FOOD
	if roll < 0.98:
		return PERCH_WATER
	return PERCH_ANY


func _prepare_cat_jump(to_perch: bool, preferred_type: String = PERCH_ANY) -> bool:
	_cat_move_from = _cat_pivot.position
	if to_perch:
		if _cat_perch_points.is_empty():
			return false
		var perch_index := _pick_perch_index(preferred_type)
		if perch_index < 0:
			return false
		_cat_move_to = _cat_perch_points[perch_index]
		_cat_target_perch_type = _cat_perch_types[perch_index]
		_cat_target_perch_index = perch_index
	else:
		_cat_move_to = _random_floor_point()
		_cat_target_perch_type = PERCH_ANY
		_cat_target_perch_index = -1
	_cat_move_progress = 0.0
	return true


func _random_floor_point() -> Vector3:
	var min_x := _room_walk_bounds.position.x + CAT_WALL_MARGIN
	var max_x := _room_walk_bounds.end.x - CAT_WALL_MARGIN
	var min_z := _room_walk_bounds.position.z + CAT_WALL_MARGIN
	var max_z := _room_walk_bounds.end.z - CAT_WALL_MARGIN
	for _i in range(20):
		var point := Vector3(
			randf_range(min_x, max_x),
			_cat_ground_offset,
			randf_range(min_z, max_z)
		)
		if not _is_point_forbidden(point):
			return point
	return Vector3((min_x + max_x) * 0.5, _cat_ground_offset, (min_z + max_z) * 0.5)


func _clamp_point_to_walk_bounds(point: Vector3) -> Vector3:
	point.x = clamp(point.x, _room_walk_bounds.position.x + CAT_WALL_MARGIN, _room_walk_bounds.end.x - CAT_WALL_MARGIN)
	point.z = clamp(point.z, _room_walk_bounds.position.z + CAT_WALL_MARGIN, _room_walk_bounds.end.z - CAT_WALL_MARGIN)
	if _is_point_forbidden(point):
		return _random_floor_point()
	return point


func _update_room_walk_bounds(room_instance: Node3D) -> void:
	var bounds := _compute_merged_aabb(room_instance)
	if bounds.size.x > 0.1 and bounds.size.z > 0.1:
		_room_walk_bounds = bounds
		_rebuild_build_grid()


func _collect_forbidden_zones() -> void:
	_forbidden_zone_boxes.clear()
	if _forbidden_zones_root == null:
		return

	for child in _forbidden_zones_root.get_children():
		if child is Node3D:
			var zone_center := to_local(child.global_position)
			var zone_size := Vector3(max(abs(child.scale.x), 0.5), max(abs(child.scale.y), 0.5), max(abs(child.scale.z), 0.5)) * 2.0
			var zone_box := AABB(zone_center - zone_size * 0.5, zone_size)
			_forbidden_zone_boxes.append(zone_box)


func _collect_room_perch_points(room_instance: Node3D) -> void:
	_cat_perch_points.clear()
	_cat_perch_types.clear()
	_cat_perch_weights.clear()
	_cat_perch_cooldowns_ms.clear()
	_cat_perch_last_used_ms.clear()
	if _collect_manual_perch_points():
		return

	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(room_instance, meshes)
	for mesh in meshes:
		var top_bounds := _mesh_world_aabb(mesh)
		var top_height := top_bounds.end.y
		if top_height < CAT_PERCH_MIN_HEIGHT or top_height > CAT_PERCH_MAX_HEIGHT:
			continue
		if top_bounds.size.x < CAT_PERCH_MIN_SIZE or top_bounds.size.z < CAT_PERCH_MIN_SIZE:
			continue
		var perch := Vector3(top_bounds.position.x + top_bounds.size.x * 0.5, top_height + _cat_ground_offset, top_bounds.position.z + top_bounds.size.z * 0.5)
		perch = _clamp_point_to_walk_bounds(perch)
		if _can_add_perch_point(perch):
			_cat_perch_points.append(perch)
			_cat_perch_types.append(PERCH_ANY)
			_cat_perch_weights.append(1.0)
			_cat_perch_cooldowns_ms.append(DEFAULT_PERCH_COOLDOWN_MS)
			_cat_perch_last_used_ms.append(-DEFAULT_PERCH_COOLDOWN_MS)


func _collect_manual_perch_points() -> bool:
	if _perch_markers_root == null:
		return false

	var found := false
	for child in _perch_markers_root.get_children():
		if child is Marker3D:
			var perch := to_local(child.global_position)
			if _can_add_perch_point(perch):
				_cat_perch_points.append(perch)
				_cat_perch_types.append(_parse_perch_type(child.name))
				_cat_perch_weights.append(_parse_perch_weight(child.name))
				_cat_perch_cooldowns_ms.append(_parse_perch_cooldown(child.name))
				_cat_perch_last_used_ms.append(-DEFAULT_PERCH_COOLDOWN_MS)
				found = true
	return found


func _parse_perch_type(marker_name: String) -> String:
	var lower_name := marker_name.to_lower()
	if lower_name.begins_with("sleep_"):
		return PERCH_SLEEP
	if lower_name.begins_with("sit_"):
		return PERCH_SIT
	if lower_name.begins_with("groom_"):
		return PERCH_GROOM
	if lower_name.begins_with("jump_"):
		return PERCH_JUMP
	if lower_name.begins_with("play_"):
		return PERCH_PLAY
	if lower_name.begins_with("observe_"):
		return PERCH_OBSERVE
	if lower_name.begins_with("food_"):
		return PERCH_FOOD
	if lower_name.begins_with("water_"):
		return PERCH_WATER
	return PERCH_ANY


func _parse_perch_weight(marker_name: String) -> float:
	var parts := marker_name.split("@")
	if parts.size() < 2:
		return 1.0
	var weight_token := parts[1].split("!")[0]
	var parsed := weight_token.to_float()
	return max(parsed, 0.1)


func _parse_perch_cooldown(marker_name: String) -> int:
	var parts := marker_name.split("!")
	if parts.size() < 2:
		return DEFAULT_PERCH_COOLDOWN_MS
	var seconds: float = max(parts[1].to_float(), 1.0)
	return int(seconds * 1000.0)


func _pick_perch_index(preferred_type: String) -> int:
	if _cat_perch_points.is_empty():
		return -1

	var weighted_indices: Array[int] = []
	var now_ms: int = Time.get_ticks_msec()
	for i in range(_cat_perch_points.size()):
		var perch_type := _cat_perch_types[i]
		if preferred_type != PERCH_ANY and perch_type != preferred_type and perch_type != PERCH_ANY:
			continue
		var cooled_down: bool = now_ms - _cat_perch_last_used_ms[i] >= _cat_perch_cooldowns_ms[i]
		if not cooled_down:
			continue
		var weight: int = int(round(_cat_perch_weights[i] * (2.5 if perch_type == preferred_type else 1.0)))
		for _j in range(max(weight, 1)):
			weighted_indices.append(i)

	if weighted_indices.is_empty():
		for i in range(_cat_perch_points.size()):
			weighted_indices.append(i)

	return weighted_indices[randi() % weighted_indices.size()]


func _mesh_world_aabb(mesh: MeshInstance3D) -> AABB:
	var local_aabb := mesh.get_aabb()
	var has_bounds := false
	var merged := AABB()
	for corner in _get_aabb_corners(local_aabb):
		var world_corner: Vector3 = mesh.global_transform * corner
		var root_local_corner: Vector3 = to_local(world_corner)
		if not has_bounds:
			merged = AABB(root_local_corner, Vector3.ZERO)
			has_bounds = true
		else:
			merged = merged.expand(root_local_corner)
	return merged


func _can_add_perch_point(point: Vector3) -> bool:
	if _is_point_forbidden(point):
		return false
	for existing in _cat_perch_points:
		if existing.distance_to(point) < 1.2:
			return false
	return true


func _is_point_forbidden(point: Vector3) -> bool:
	for zone in _forbidden_zone_boxes:
		if zone.has_point(point):
			return true
	return false


func _build_room_collision(room_instance: Node3D) -> void:
	if _room_collision_body != null:
		_room_collision_body.queue_free()

	_room_collision_body = StaticBody3D.new()
	_room_collision_body.name = "RoomCollision"
	_room_collision_body.collision_layer = 1
	_room_collision_body.collision_mask = 1
	_room_root.add_child(_room_collision_body)
	_attach_mesh_colliders(room_instance, _room_collision_body)


func _attach_mesh_colliders(node: Node, body: StaticBody3D) -> void:
	if node is MeshInstance3D and node.mesh != null:
		var shape: ConcavePolygonShape3D = node.mesh.create_trimesh_shape()
		if shape != null:
			var collider := CollisionShape3D.new()
			collider.name = "%s_Collider" % node.name
			collider.shape = shape
			collider.transform = _room_root.global_transform.affine_inverse() * node.global_transform
			body.add_child(collider)

	for child in node.get_children():
		_attach_mesh_colliders(child, body)


func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if _touch_points.is_empty():
			_pending_tap_position = event.position
			_pending_tap_start_ms = Time.get_ticks_msec()
			_pending_tap_active = true
			_pending_tap_moved = false
		_touch_points[event.index] = event.position
	else:
		_touch_points.erase(event.index)
		if _pending_tap_active and not _pending_tap_moved:
			var tap_duration_ms: int = Time.get_ticks_msec() - _pending_tap_start_ms
			if tap_duration_ms >= LONG_TAP_MIN_DURATION_MS and event.position.distance_to(_pending_tap_position) <= TAP_MAX_MOVE:
				_handle_long_press_candidate(event.position, tap_duration_ms)
			elif tap_duration_ms <= TAP_MAX_DURATION_MS and event.position.distance_to(_pending_tap_position) <= TAP_MAX_MOVE:
				_handle_tap_candidate(event.position)
		if _touch_points.is_empty():
			_pending_tap_active = false

	if _touch_points.size() < 2:
		_last_pinch_distance = -1.0
		_last_two_finger_center = Vector2.ZERO


func _handle_tap_candidate(screen_position: Vector2) -> void:
	if build_mode_enabled:
		_update_build_hover(screen_position)
		if not _remove_placed_furniture_at_screen(screen_position):
			_place_build_item()
		return
	_trigger_hand_tap(screen_position)
	var now_ms: int = Time.get_ticks_msec()
	var is_double_tap := (
		now_ms - _last_tap_time_ms <= DOUBLE_TAP_TIMEOUT_MS
		and screen_position.distance_to(_last_tap_position) <= DOUBLE_TAP_MAX_MOVE
	)
	_last_tap_time_ms = now_ms
	_last_tap_position = screen_position

	if _is_tap_on_cat(screen_position):
		_trigger_hand_pet_on_cat(screen_position)
		_trigger_cat_pet_reaction()
		if is_double_tap:
			_focus_camera_on_cat()
		return

	_send_cat_to_screen_point(screen_position)


func _handle_long_press_candidate(screen_position: Vector2, duration_ms: int) -> void:
	if build_mode_enabled:
		_update_build_hover(screen_position)
		_place_build_item()
		return
	var long_press_state: String = _resolve_long_press_state(duration_ms)
	if _is_tap_on_cat(screen_position):
		_trigger_hand_pet_on_cat(screen_position)
		_enter_cat_state(long_press_state)
		return
	_trigger_hand_tap(screen_position)
	var world_point = _screen_to_floor_point(screen_position)
	if world_point != null:
		_show_command_indicator(world_point, long_press_state)
		if long_press_state == CAT_STATE_CROUCH:
			_observe_look_target = world_point
			_observe_look_timer = OBSERVE_LOOK_DURATION
	_send_cat_to_screen_point(screen_position, long_press_state)


func _is_tap_on_cat(screen_position: Vector2) -> bool:
	if _cat_visual == null or _camera == null:
		return false
	if _camera.is_position_behind(_cat_pivot.global_position):
		return false

	var cat_screen_position: Vector2 = _camera.unproject_position(
		_cat_pivot.global_position + Vector3(0.0, CAMERA_FOCUS_HEIGHT, 0.0)
	)
	return cat_screen_position.distance_to(screen_position) <= CAT_TAP_RADIUS


func _focus_camera_on_cat() -> void:
	var cat_focus := _cat_pivot.global_position + Vector3(0.0, CAMERA_FOCUS_HEIGHT, 0.0)
	_camera_target_goal = Vector3(cat_focus.x, cat_focus.y, cat_focus.z)


func _get_cat_pet_world_point(screen_position: Vector2 = Vector2(-10000.0, -10000.0)) -> Vector3:
	var to_camera: Vector3 = (_camera.global_position - _cat_pivot.global_position).normalized()
	var side_dot: float = to_camera.dot(_cat_pivot.global_basis.x)
	var cat_screen_position: Vector2 = _camera.unproject_position(
		_cat_pivot.global_position + Vector3(0.0, CAMERA_FOCUS_HEIGHT, 0.0)
	)
	var pet_head: bool = screen_position.y <= cat_screen_position.y
	if abs(side_dot) > 0.22 and not pet_head:
		return _cat_pivot.global_position + _cat_pivot.global_basis.x * sign(side_dot) * 0.18 + Vector3(0.0, 1.0, 0.0)
	if pet_head:
		return _cat_pivot.global_position + _cat_pivot.global_basis.z * -0.28 + Vector3(0.0, 1.26, 0.0)
	return _cat_pivot.global_position + _cat_pivot.global_basis.z * -0.05 + Vector3(0.0, 1.02, 0.0)


func _trigger_hand_pet_on_cat(screen_position: Vector2) -> void:
	if _camera == null:
		return
	var pet_point: Vector3 = _get_cat_pet_world_point(screen_position)
	if _camera.is_position_behind(pet_point):
		return
	var pet_screen: Vector2 = _camera.unproject_position(pet_point)
	_trigger_hand_pet_sequence(pet_screen, 3)


func _trigger_cat_pet_reaction() -> void:
	if _cat_state == CAT_STATE_JUMP or _cat_state == CAT_STATE_TURN_LEFT or _cat_state == CAT_STATE_TURN_RIGHT:
		return
	if _cat_animation_map.get("groom_sit", "") != "":
		_enter_cat_state(CAT_STATE_GROOM_SIT)
	else:
		_enter_cat_state(CAT_STATE_IDLE)


func _screen_to_floor_point(screen_position: Vector2) -> Variant:
	if _camera == null:
		return null
	var ray_origin: Vector3 = _camera.project_ray_origin(screen_position)
	var ray_direction: Vector3 = _camera.project_ray_normal(screen_position)
	if abs(ray_direction.y) < 0.0001:
		return null
	var t: float = (CAT_HEIGHT_OFFSET - ray_origin.y) / ray_direction.y
	if t <= 0.0:
		return null
	var hit_point: Vector3 = ray_origin + ray_direction * t
	return _clamp_point_to_walk_bounds(hit_point)


func _configure_cat_path(target_point: Vector3, curve_scale: float = 1.0) -> void:
	_cat_move_from = _cat_pivot.position
	_cat_move_to = target_point
	_cat_target_position = _cat_move_to
	_cat_move_progress = 0.0

	var flat_delta: Vector3 = _cat_move_to - _cat_move_from
	flat_delta.y = 0.0
	var distance: float = flat_delta.length()
	var midpoint: Vector3 = _cat_move_from.lerp(_cat_move_to, 0.5)
	if distance <= 0.001:
		_cat_path_control = midpoint
		return
	var side: Vector3 = Vector3(-flat_delta.z, 0.0, flat_delta.x).normalized()
	var signed_curve: float = clamp(distance * 0.22 * curve_scale, 0.35, 1.75)
	if randf() < 0.5:
		signed_curve *= -1.0
	_cat_path_control = midpoint + side * signed_curve
	_cat_path_control = _clamp_point_to_walk_bounds(_cat_path_control)


func _evaluate_cat_path(t: float) -> Vector3:
	var u: float = 1.0 - t
	return _cat_move_from * (u * u) + _cat_path_control * (2.0 * u * t) + _cat_move_to * (t * t)


func _evaluate_cat_path_tangent(t: float) -> Vector3:
	return (_cat_path_control - _cat_move_from) * (2.0 * (1.0 - t)) + (_cat_move_to - _cat_path_control) * (2.0 * t)


func _send_cat_to_screen_point(screen_position: Vector2, arrival_command: String = "") -> bool:
	var floor_point = _screen_to_floor_point(screen_position)
	if floor_point == null:
		return false
	_cat_forced_arrival_state = arrival_command
	if _cat_is_on_perch:
		_cat_move_to = Vector3(floor_point.x, _cat_ground_offset, floor_point.z)
		_cat_target_perch_type = PERCH_ANY
		_cat_target_perch_index = -1
		_cat_move_progress = 0.0
		_enter_cat_state(CAT_STATE_JUMP)
		return true
	_configure_cat_path(floor_point, 1.2)
	_cat_target_perch_type = PERCH_ANY
	_cat_target_perch_index = -1
	_enter_cat_state(CAT_STATE_TROT)
	return true


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_LEFT:
		_mouse_pan_active = event.pressed
		if event.pressed:
			_mouse_press_position = event.position
			_mouse_press_start_ms = Time.get_ticks_msec()
			_mouse_click_candidate = true
		elif _mouse_click_candidate:
			var click_duration_ms: int = Time.get_ticks_msec() - _mouse_press_start_ms
			if click_duration_ms >= LONG_TAP_MIN_DURATION_MS and event.position.distance_to(_mouse_press_position) <= TAP_MAX_MOVE:
				_handle_long_press_candidate(event.position, click_duration_ms)
			elif click_duration_ms <= TAP_MAX_DURATION_MS and event.position.distance_to(_mouse_press_position) <= TAP_MAX_MOVE:
				_handle_tap_candidate(event.position)
			_mouse_click_candidate = false
		if event.double_click and _is_tap_on_cat(event.position):
			_focus_camera_on_cat()
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		if build_mode_enabled and event.pressed:
			_remove_placed_furniture_at_screen(event.position)
		_mouse_rotate_active = event.pressed
	elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
		_camera_distance_target = clamp(
			_camera_distance_target - MOUSE_ZOOM_STEP,
			CAMERA_DISTANCE_MIN,
			CAMERA_DISTANCE_MAX
		)
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
		_camera_distance_target = clamp(
			_camera_distance_target + MOUSE_ZOOM_STEP,
			CAMERA_DISTANCE_MIN,
			CAMERA_DISTANCE_MAX
		)


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if build_mode_enabled:
		_update_build_hover(event.position)
	if _mouse_click_candidate and event.position.distance_to(_mouse_press_position) > TAP_MAX_MOVE:
		_mouse_click_candidate = false
	if _mouse_pan_active:
		_apply_camera_pan(event.relative)
	elif _mouse_rotate_active:
		_camera_yaw_target -= event.relative.x * 0.008
		_camera_elevation_target = clamp(
			_camera_elevation_target - event.relative.y * 0.006,
			CAMERA_ELEVATION_MIN,
			CAMERA_ELEVATION_MAX
		)


func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	_touch_points[event.index] = event.position
	if build_mode_enabled:
		_update_build_hover(event.position)
	if _pending_tap_active and event.position.distance_to(_pending_tap_position) > TAP_MAX_MOVE:
		_pending_tap_moved = true

	if _touch_points.size() >= 2:
		var positions: Array = _touch_points.values()
		var first: Vector2 = positions[0]
		var second: Vector2 = positions[1]
		var current_distance: float = first.distance_to(second)
		var current_angle: float = (second - first).angle()
		var current_center: Vector2 = (first + second) * 0.5

		if _last_pinch_distance > 0.0:
			var pinch_delta: float = current_distance - _last_pinch_distance
			_camera_distance_target = clamp(
				_camera_distance_target - pinch_delta * CAMERA_PINCH_SPEED,
				CAMERA_DISTANCE_MIN,
				CAMERA_DISTANCE_MAX
			)

			var twist_delta := wrapf(current_angle - _last_twist_angle, -PI, PI)
			_camera_yaw_target -= twist_delta * CAMERA_ROTATE_SPEED

			var center_delta: Vector2 = current_center - _last_two_finger_center
			_camera_elevation_target = clamp(
				_camera_elevation_target - center_delta.y * CAMERA_TILT_SPEED,
				CAMERA_ELEVATION_MIN,
				CAMERA_ELEVATION_MAX
			)

		_last_pinch_distance = current_distance
		_last_twist_angle = current_angle
		_last_two_finger_center = current_center
		return

	var right := _camera.global_basis.x
	var forward := -_camera.global_basis.z
	right.y = 0.0
	forward.y = 0.0
	right = right.normalized()
	forward = forward.normalized()
	_apply_camera_pan(event.relative)


func _apply_camera_pan(relative: Vector2) -> void:
	var right := _camera.global_basis.x
	var forward := -_camera.global_basis.z
	right.y = 0.0
	forward.y = 0.0
	right = right.normalized()
	forward = forward.normalized()

	var pan_scale := _camera_distance_target * CAMERA_PAN_SPEED
	_camera_target_goal += (-right * relative.x + forward * relative.y) * pan_scale
	_camera_target_goal.x = clamp(_camera_target_goal.x, -10.0, 10.0)
	_camera_target_goal.z = clamp(_camera_target_goal.z, -10.0, 10.0)


func _update_camera_transform(delta: float) -> void:
	var blend: float = clamp(delta * CAMERA_SMOOTH_SPEED, 0.0, 1.0)
	_camera_distance = lerpf(_camera_distance, _camera_distance_target, blend)
	_camera_elevation = lerpf(_camera_elevation, _camera_elevation_target, blend)
	_camera_yaw = lerp_angle(_camera_yaw, _camera_yaw_target, blend)
	_camera_target = _camera_target.lerp(_camera_target_goal, blend)

	var horizontal_distance := _camera_distance * cos(_camera_elevation)
	var vertical_distance := _camera_distance * sin(_camera_elevation)

	var offset := Vector3(
		sin(_camera_yaw) * horizontal_distance,
		vertical_distance,
		cos(_camera_yaw) * horizontal_distance
	)

	_camera.global_position = _camera_target + offset
	_camera.look_at(_camera_target, Vector3.UP)

	if _hand_root != null:
		if _hand_visible_timer >= 0.0:
			_hand_visible_timer -= delta
			if _hand_visible_timer <= 0.0:
				_hand_visible_timer = -1.0
				_hand_root.visible = false
		_hand_current_screen_position = _hand_current_screen_position.lerp(
			_hand_target_screen_position,
			clampf(delta * HAND_MOVE_SPEED, 0.0, 1.0)
		)
		_hand_root.global_transform = _camera.global_transform
		var viewport_size: Vector2 = get_viewport().get_visible_rect().size
		var normalized_x: float = (_hand_current_screen_position.x / max(viewport_size.x, 1.0)) - 0.5
		var normalized_y: float = (_hand_current_screen_position.y / max(viewport_size.y, 1.0)) - 0.5
		_hand_root.translate_object_local(
			Vector3(
				normalized_x * 1.8,
				-normalized_y * 1.15 - 0.15,
				-1.35
			)
		)
	if _command_indicator_root != null and _command_indicator_root.visible:
		if _command_indicator_timer >= 0.0:
			_command_indicator_timer -= delta
			_command_indicator_root.position.y += delta * 0.24
			var indicator_scale: float = 0.78 + sin((1.0 - _command_indicator_timer / COMMAND_INDICATOR_DURATION) * PI) * 0.34
			_command_indicator_root.scale = Vector3.ONE * indicator_scale
			if _command_indicator_timer <= 0.0:
				_command_indicator_root.visible = false
