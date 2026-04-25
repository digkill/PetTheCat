extends Node3D

@export var build_mode_enabled := false
@export var furniture_catalog_paths: Array[String] = []
@export var current_furniture_index := 0
## По умолчанию из инспектора; при старте перезаписывается из res://data/game_config.json (is_dev_mode).
@export var isDevMode := true

const ROOM_SCENE_PATH := "res://assets/models/rooms/room_blank.glb"
## Подстроки в имени узла room_blank.glb — убрать встроенную мебель (стол и т.п.) до коллизий.
const _ROOM_STRIP_NAME_TOKENS: Array[String] = ["table", "antique", "desk"]
const SKYBOX_SCENE_PATH := "res://assets/models/env/skybox.glb"
const CAT_SCENE_PATH := "res://assets/models/cats/cat.glb"
const HAND_SCENE_PATH := "res://assets/models/the_hand.glb"
const BOWL_SCENE_PATH := "res://assets/models/objects/bowl.glb"
const WATER_BOWL_SCENE_PATH := "res://assets/models/objects/Waterbowl Cat.glb"
const CAT_LITTER_BOX_SCENE_PATH := "res://assets/models/objects/cat_litter_box.glb"
const CARTON_BOX_SCENE_PATH := "res://assets/models/objects/carton_box.glb"
## Выше обычного — кот чаще выбирает коробку как «play»-насест.
const CARTON_BOX_PERCH_WEIGHT := 3.6
const HAND_VISUAL_SCALE := 0.00085
const BOWL_VISUAL_SCALE := 1.0 / 150.0
const SAVE_PATH := "user://save.json"
const OBJECT_3D_SETTINGS_PATH := "res://data/object_3d_settings.json"
const GAME_CONFIG_PATH := "res://data/game_config.json"
const AUTOSAVE_INTERVAL := 5.0
const TABLE_SCENE_PATH  := "res://assets/models/objects/antique_cat_table.glb"
const TABLE_VISUAL_SCALE := 6.0
const COUCH_SCENE_PATH := "res://assets/models/objects/couch.glb"
const DONUT_PET_BED_SCENE_PATH := "res://assets/models/objects/donut_pet_bed.glb"
const ORGANIC_WOOD_BOOKCASE_SCENE_PATH := "res://assets/models/objects/organic_wood_bookcase.glb"
const SCRATCHING_POST_SCENE_PATH := "res://assets/models/objects/scratching_post_for_cats.glb"
const SCRATCHED_CAT_TOWER_SCENE_PATH := "res://assets/models/objects/scratched_up_cat_tower.glb"
const TOY_BLACK_CAT_SCENE_PATH := "res://assets/models/objects/toy_black_cat_lowpoly.glb"
const CAT_TOY_FISH_SCENE_PATH := "res://assets/models/objects/cat_toy_-_fish.glb"
const CAT_TOY_ROLLER_TURNTABLE_SCENE_PATH := "res://assets/models/objects/Cat Toy Roller Turntable.glb"
const DENIM_WHALE_PLUSH_SCENE_PATH := "res://assets/models/objects/denim_whale_plush.glb"
const LAWN_SCENE_PATH  := "res://assets/models/lawn.glb"
const CAT_FOOD_CAN_SCENE_PATH := "res://assets/models/objects/cat_food_can.glb"
const FISH_SCENE_PATH := "res://assets/models/objects/fish.glb"
const POO_SCENE_PATH := "res://assets/models/objects/poo.glb"
const POO_VISUAL_MAX_EXTENT := 0.38
const FISH_BOWL_SCALE := 0.22
const BOWL_CONTENT_KIBBLE := "kibble"
const BOWL_CONTENT_FISH := "fish"
const BOWL_CONTENT_WATER := "water"

const ROOM_SCALE := 8.0
const SKYBOX_SCALE := 48.0

const CAMERA_DISTANCE_MIN := 19.0
const CAMERA_DISTANCE_MAX := 90.0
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
## Дистанция до точки у миски, на которой считаем «дошёл» (обход коллизии StaticBody мебели).
const CAT_FEED_ARRIVAL_RADIUS := 1.35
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
## Газон вокруг комнаты: насколько далеко от AABB комнаты класть плитки (метры).
const SURROUNDING_LAWN_OUTER_EXTENT := 20.0
const BUILD_PREVIEW_PLACEHOLDER_COLOR := Color(0.9, 1.0, 1.0, 0.28)
const BUILD_PREVIEW_INVALID_COLOR := Color(1.0, 0.35, 0.3, 0.24)
const FURNITURE_CONTEXT_BOB_LIFT := 0.09
const FURNITURE_CONTEXT_BOB_SPEED := 5.5
const FURNITURE_CONTEXT_BOB_AMP := 0.03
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

const CAT_STATE_YELL := "yell"

const AI_HUNGER_URGENT  := 22.0
const AI_HUNGER_LOW     := 45.0
const AI_ENERGY_URGENT  := 18.0
const AI_ENERGY_LOW     := 38.0
const AI_HAPPY_LOW      := 28.0
const AI_CLEAN_LOW      := 32.0
const AI_NEED_POLL_MIN  := 10.0
const AI_NEED_POLL_MAX  := 22.0
const AI_OBJ_POLL_MIN   := 28.0
const AI_OBJ_POLL_MAX   := 55.0
const AI_AUTO_EAT_RATE     := 9.0
const AI_AUTO_SLEEP_RATE   := 7.0
const AI_AUTO_GROOM_RATE   := 8.0
const AI_AUTO_PLAY_RATE    := 5.0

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
const CAT_STATE_PEE := "pee"
const CAT_STATE_POOP := "poop"
const MESS_TYPE_PEE := "pee"
const MESS_TYPE_POOP := "poop"
const CAT_ACCIDENT_TIMER_MIN := 32.0
const CAT_ACCIDENT_TIMER_MAX := 58.0
const CAT_ACCIDENT_DEV_TIMER_MIN := 12.0
const CAT_ACCIDENT_DEV_TIMER_MAX := 24.0
const CAT_ACCIDENT_CLEANLINESS_LOSS := 14.0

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
var _furniture_collider_debug_root: Node3D
## Подавление обновления отладочных коллайдеров при пакетном восстановлении сейва.
var _furniture_collider_debug_refresh_suspended := false
var _surrounding_lawn_root: Node3D
var _mess_root: Node3D
var _build_hover_cell_valid := false
var _build_hover_cell := Vector3.ZERO
var _build_hover_rotation_index := 0
var _build_hover_occupied := false
## После покупки мебели: только кнопка Place ставит предмет (как Sims Mobile).
var _pick_placement_after_shop_active := false
var _build_furniture_catalog: Array[Dictionary] = []
var _placed_furniture_entries: Array[Dictionary] = []
var _mess_entries: Array[Dictionary] = []
var _fed_bowl_cells: Array[String] = []
var _bowl_food_amounts := {}
var _bowl_food_types := {}
var _placed_furniture_restored := false
var _pending_delete_cell_valid := false
var _pending_delete_cell := Vector3.ZERO
var _furniture_context_active := false
var _furniture_context_entry_index := -1
var _furniture_context_base_y := 0.0
var _furniture_context_bob_phase := 0.0
var _reposition_source_entry_index := -1
var _reposition_bowl_snapshot: Dictionary = {}
var _active_feed_bowl_cell := ""
var _active_feed_start_amount := 1.0
var _shop_catalog: Array[Dictionary] = []
## Ключ — res://... или имя файла.glb → Dictionary с полями position, rotation_degrees, scale
var _object_3d_settings: Dictionary = {}
## Масштаб 3D-руки на экране (из object_3d_settings.json → hand.scale, иначе HAND_VISUAL_SCALE).
var _hand_screen_scale: float = HAND_VISUAL_SCALE
var _owned_shop_item_ids: Array[String] = []
var _save_exists_on_start := false
var _autosave_timer := AUTOSAVE_INTERVAL
var _cat_accident_timer := CAT_ACCIDENT_TIMER_MAX
var _ai_need_timer      := 22.0
var _ai_obj_timer       := 35.0
var _cat_accident_spawned := false
var _cat_pending_accident_type := ""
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

# --- Sims Mobile style systems ---

const STAT_DECAY_HUNGER    := 0.55
const STAT_DECAY_HAPPINESS := 0.38
const STAT_DECAY_ENERGY    := 0.28
const STAT_DECAY_CLEANLINESS := 0.22
const XP_PER_LEVEL := 100

const ACTIONS := {
	"feed":  {"duration": 6.0,  "stat": "hunger",      "gain": 35.0, "coins": 5, "xp": 10, "cat_state": "eat"},
	"drink": {"duration": 5.0,  "stat": "energy",      "gain": 24.0, "coins": 4, "xp":  8, "cat_state": "drink"},
	"play":  {"duration": 8.0,  "stat": "happiness",   "gain": 30.0, "coins": 8, "xp": 15, "cat_state": "play"},
	"pet":   {"duration": 5.0,  "stat": "happiness",   "gain": 20.0, "coins": 3, "xp":  8, "cat_state": "groom_sit"},
	"groom": {"duration": 7.0,  "stat": "cleanliness", "gain": 40.0, "coins": 6, "xp": 12, "cat_state": "groom_sit"},
	"rest":  {"duration": 10.0, "stat": "energy",      "gain": 50.0, "coins": 4, "xp": 10, "cat_state": "sleep"},
}

var _pet_hunger      := 75.0
var _pet_happiness   := 75.0
var _pet_energy      := 75.0
var _pet_cleanliness := 75.0

var _coins := 50
var _xp    := 0
var _level := 1

var _action_active      := false
var _action_name        := ""
var _action_timer       := 0.0
var _action_duration    := 0.0
var _action_stat        := ""
var _action_stat_gain   := 0.0
var _action_coin_reward := 0
var _action_xp_reward   := 0
var _item_scales        := {}

var _hud: CanvasLayer = null


func _ready() -> void:
	randomize()
	_world_environment = get_node_or_null("WorldEnvironment")
	if _world_environment == null:
		_world_environment = WorldEnvironment.new()
		_world_environment.name = "WorldEnvironment"
		add_child(_world_environment)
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
	_furniture_collider_debug_root = get_node_or_null("FurnitureColliderDebug")
	if _furniture_collider_debug_root == null:
		_furniture_collider_debug_root = Node3D.new()
		_furniture_collider_debug_root.name = "FurnitureColliderDebug"
		add_child(_furniture_collider_debug_root)
	_mess_root = get_node_or_null("MessRoot")
	if _mess_root == null:
		_mess_root = Node3D.new()
		_mess_root.name = "MessRoot"
		add_child(_mess_root)

	_surrounding_lawn_root = get_node_or_null("SurroundingLawnRoot")
	if _surrounding_lawn_root == null:
		_surrounding_lawn_root = Node3D.new()
		_surrounding_lawn_root.name = "SurroundingLawnRoot"
		add_child(_surrounding_lawn_root)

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
	_reset_cat_accident_timer()
	_save_exists_on_start = FileAccess.file_exists(SAVE_PATH)
	_load_game_config()
	_load_object_3d_settings()
	_load_game_data()
	_shop_catalog = _build_shop_catalog()
	_build_surrounding_lawn()
	_build_furniture_catalog = _discover_furniture_catalog()
	_apply_saved_scales()
	if not _build_furniture_catalog.is_empty():
		current_furniture_index = clamp(current_furniture_index, 0, _build_furniture_catalog.size() - 1)
	_setup_build_grid()
	_setup_build_preview()
	_setup_command_indicator()
	_collect_forbidden_zones()
	_setup_hud()
	_pick_new_cat_destination()
	_update_camera_transform(0.0)


func _process(delta: float) -> void:
	_update_pet_stats(delta)
	_update_active_action(delta)
	_update_cat_ai(delta)
	_update_cat_object_ai(delta)
	_update_autosave(delta)
	_update_cat_accident_behavior(delta)
	_update_cat_state(delta)
	_update_cat_motion(delta)
	_update_camera_transform(delta)
	_update_furniture_context_bob(delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game_data()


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
			_apply_build_mode_enabled(not build_mode_enabled)
		elif build_mode_enabled and event.keycode == KEY_R:
			_build_hover_rotation_index = (_build_hover_rotation_index + 1) % 4
			_clamp_build_hover_to_valid_fit(_reposition_source_entry_index)
			_refresh_build_preview_state()
		elif build_mode_enabled and event.keycode == KEY_BRACKETRIGHT and not _build_furniture_catalog.is_empty():
			current_furniture_index = (current_furniture_index + 1) % _build_furniture_catalog.size()
			_rebuild_build_preview_content()
			_refresh_build_preview_state()
		elif build_mode_enabled and event.keycode == KEY_BRACKETLEFT and not _build_furniture_catalog.is_empty():
			current_furniture_index = posmod(current_furniture_index - 1, _build_furniture_catalog.size())
			_rebuild_build_preview_content()
			_refresh_build_preview_state()
		elif build_mode_enabled and event.keycode in [KEY_DELETE, KEY_BACKSPACE]:
			_on_build_delete_pressed()


func _setup_viewport() -> void:
	var viewport := get_viewport()
	var rendering_method: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "mobile"))
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	viewport.use_taa = rendering_method == "forward_plus"
	viewport.use_debanding = true


func _build_environment() -> Environment:
	## Без направленных источников: только равномерный ambient + линейный тонмап (без «киношного» контраста).
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.62, 0.65, 0.72, 1.0)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(1.0, 1.0, 1.0)
	environment.ambient_light_energy = 1.0
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	environment.tonemap_exposure = 0.78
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
	_strip_all_lights_recursive(instance)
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
	_strip_all_lights_recursive(instance)
	_strip_embedded_room_furniture_by_name(instance)
	_strip_room_blank_sketchfab_center_table(instance)
	_build_room_collision(instance)
	_update_room_walk_bounds(instance)
	_collect_room_perch_points(instance)


func _point_in_xz_aabb(x: float, z: float, x0: float, x1: float, z0: float, z1: float) -> bool:
	return x >= x0 and x <= x1 and z >= z0 and z <= z1


func _build_surrounding_lawn() -> void:
	if _surrounding_lawn_root == null or not FileAccess.file_exists(LAWN_SCENE_PATH):
		return
	var def := _create_furniture_definition(LAWN_SCENE_PATH)
	if def.is_empty():
		return
	var visual_scale: float = float(def.get("visual_scale", 1.0))
	for item in _shop_catalog:
		if str(item.get("id", "")) == "lawn":
			visual_scale = float(_item_scales.get("lawn", item.get("visual_scale", visual_scale)))
			break
	var sw := Vector3(4.0, 1.0, 4.0)
	var saved_size_world = def.get("size_world", sw)
	if saved_size_world is Vector3:
		sw = saved_size_world
	var tile_w: float = maxf(sw.x, 0.25)
	var tile_d: float = maxf(sw.z, 0.25)
	for c in _surrounding_lawn_root.get_children():
		c.queue_free()
	var b := _room_walk_bounds
	var ext := SURROUNDING_LAWN_OUTER_EXTENT
	var outer_x0 := b.position.x - ext
	var outer_x1 := b.end.x + ext
	var outer_z0 := b.position.z - ext
	var outer_z1 := b.end.z + ext
	var floor_y := b.position.y
	var cx := outer_x0 + tile_w * 0.5
	var idx := 0
	while cx <= outer_x1 - 0.01:
		var cz := outer_z0 + tile_d * 0.5
		while cz <= outer_z1 - 0.01:
			if not _point_in_xz_aabb(cx, cz, b.position.x, b.end.x, b.position.z, b.end.z):
				_add_surrounding_lawn_tile(cx, cz, floor_y, visual_scale, idx)
				idx += 1
			cz += tile_d
		cx += tile_w


func _add_surrounding_lawn_tile(cx: float, cz: float, floor_y: float, visual_scale: float, index: int) -> void:
	var vis := _instantiate_scene(LAWN_SCENE_PATH)
	if vis == null:
		return
	_remove_embedded_gameplay_nodes(vis)
	_disable_shadows(vis)
	vis.scale *= visual_scale
	var tile := Node3D.new()
	tile.name = "LawnTile_%d" % index
	tile.position = Vector3(cx, 0.0, cz)
	_surrounding_lawn_root.add_child(tile)
	tile.add_child(vis)
	var ab := _compute_merged_aabb(vis)
	tile.position.y = floor_y - ab.position.y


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


func _is_build_cells_available(cells: Array[Vector2i], exclude_entry_index: int = -1) -> bool:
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
	for ei in range(_placed_furniture_entries.size()):
		if ei == exclude_entry_index:
			continue
		var occupied: Dictionary = _placed_furniture_entries[ei].get("occupied", {})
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
	var path: String = str(definition.get("path", ""))
	if path != "":
		var instance := _instantiate_scene(path)
		if instance != null:
			instance.name = "BuildPreviewInstance"
			_remove_embedded_gameplay_nodes(instance)
			_disable_shadows(instance)
			_apply_stored_model_overrides(instance, definition)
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
	if _build_furniture_catalog.is_empty() or not _build_hover_cell_valid or not build_mode_enabled:
		_build_preview_root.visible = false
		if _pick_placement_after_shop_active and _hud != null:
			_hud.set_pick_placement_confirm_enabled(false)
		return
	if _furniture_context_active:
		_build_preview_root.visible = false
		if _pick_placement_after_shop_active and _hud != null:
			_hud.set_pick_placement_confirm_enabled(false)
		return
	var definition := _current_furniture_definition()
	var size_cells: Vector2i = definition.get("size_cells", Vector2i(1, 1))
	var occupied_cells := _compute_build_cells(_build_hover_cell, size_cells, _build_hover_rotation_index)
	var exclude_idx := _reposition_source_entry_index
	_build_hover_occupied = not _is_build_cells_available(occupied_cells, exclude_idx)
	_build_preview_root.visible = true
	_build_preview_root.position = _build_hover_cell + Vector3(0.0, BUILD_PREVIEW_HEIGHT * 0.5, 0.0)
	_build_preview_root.rotation.y = _build_hover_rotation_index * PI * 0.5
	_set_preview_valid_state(not _build_hover_occupied)
	if _pick_placement_after_shop_active and _hud != null:
		_hud.set_pick_placement_confirm_enabled(
			_build_hover_cell_valid and not _build_hover_occupied)


func _discover_furniture_catalog() -> Array[Dictionary]:
	var catalog: Array[Dictionary] = []
	var candidate_paths: Array[String] = []
	for path in furniture_catalog_paths:
		candidate_paths.append(path)
	for item in _shop_catalog:
		var item_id: String = str(item.get("id", ""))
		var item_path: String = str(item.get("path", ""))
		if item_path == "":
			continue
		if _is_consumable_shop_item(item_id):
			continue
		if isDevMode or _owns_shop_item(item_id):
			candidate_paths.append(item_path)
	var added: Dictionary = {}
	for path in candidate_paths:
		if added.has(path):
			continue
		var definition := _create_furniture_definition(path)
		if definition.is_empty():
			continue
		added[path] = true
		catalog.append(definition)
	return catalog


func _build_shop_catalog() -> Array[Dictionary]:
	var catalog: Array[Dictionary] = []
	if FileAccess.file_exists(BOWL_SCENE_PATH):
		var bowl := _create_furniture_definition(BOWL_SCENE_PATH, BOWL_VISUAL_SCALE)
		if not bowl.is_empty():
			bowl["id"] = "bowl"
			bowl["name"] = "Bowl"
			bowl["category"] = "Items"
			bowl["price"] = 25
			catalog.append(bowl)
	if FileAccess.file_exists(WATER_BOWL_SCENE_PATH):
		var wbowl := _create_furniture_definition(WATER_BOWL_SCENE_PATH, BOWL_VISUAL_SCALE)
		if not wbowl.is_empty():
			wbowl["id"] = "water_bowl"
			wbowl["name"] = "Water Bowl"
			wbowl["category"] = "Items"
			wbowl["price"] = 28
			catalog.append(wbowl)
	if FileAccess.file_exists(CAT_LITTER_BOX_SCENE_PATH):
		var litter := _create_furniture_definition(CAT_LITTER_BOX_SCENE_PATH, BOWL_VISUAL_SCALE)
		if not litter.is_empty():
			litter["id"] = "cat_litter_box"
			litter["name"] = "Cat Litter Box"
			litter["category"] = "Items"
			litter["price"] = 32
			catalog.append(litter)
	if FileAccess.file_exists(CARTON_BOX_SCENE_PATH):
		var carton := _create_furniture_definition(CARTON_BOX_SCENE_PATH, BOWL_VISUAL_SCALE)
		if not carton.is_empty():
			carton["id"] = "carton_box"
			carton["name"] = "Cardboard Box"
			carton["category"] = "Items"
			carton["price"] = 18
			catalog.append(carton)
	if FileAccess.file_exists(TABLE_SCENE_PATH):
		var table := _create_furniture_definition(TABLE_SCENE_PATH, TABLE_VISUAL_SCALE)
		if not table.is_empty():
			table["id"] = "antique_cat_table"
			table["name"] = "Antique Cat Table"
			table["category"] = "Furniture"
			table["price"] = 80
			catalog.append(table)
	if FileAccess.file_exists(COUCH_SCENE_PATH):
		var couch := _create_furniture_definition(COUCH_SCENE_PATH)
		if not couch.is_empty():
			couch["id"] = "couch"
			couch["name"] = "Couch"
			couch["category"] = "Furniture"
			couch["price"] = 120
			catalog.append(couch)
	if FileAccess.file_exists(DONUT_PET_BED_SCENE_PATH):
		var donut_bed := _create_furniture_definition(DONUT_PET_BED_SCENE_PATH)
		if not donut_bed.is_empty():
			donut_bed["id"] = "donut_pet_bed"
			donut_bed["name"] = "Donut Pet Bed"
			donut_bed["category"] = "Furniture"
			donut_bed["price"] = 85
			catalog.append(donut_bed)
	if FileAccess.file_exists(ORGANIC_WOOD_BOOKCASE_SCENE_PATH):
		var bookcase := _create_furniture_definition(ORGANIC_WOOD_BOOKCASE_SCENE_PATH)
		if not bookcase.is_empty():
			bookcase["id"] = "organic_wood_bookcase"
			bookcase["name"] = "Organic Wood Bookcase"
			bookcase["category"] = "Furniture"
			bookcase["price"] = 95
			catalog.append(bookcase)
	if FileAccess.file_exists(SCRATCHING_POST_SCENE_PATH):
		var scratch := _create_furniture_definition(SCRATCHING_POST_SCENE_PATH)
		if not scratch.is_empty():
			scratch["id"] = "scratching_post"
			scratch["name"] = "Scratching Post"
			scratch["category"] = "Furniture"
			scratch["price"] = 55
			catalog.append(scratch)
	if FileAccess.file_exists(SCRATCHED_CAT_TOWER_SCENE_PATH):
		var tower := _create_furniture_definition(SCRATCHED_CAT_TOWER_SCENE_PATH)
		if not tower.is_empty():
			tower["id"] = "scratched_cat_tower"
			tower["name"] = "Scratched-Up Cat Tower"
			tower["category"] = "Furniture"
			tower["price"] = 70
			catalog.append(tower)
	if FileAccess.file_exists(TOY_BLACK_CAT_SCENE_PATH):
		var toy_cat := _create_furniture_definition(TOY_BLACK_CAT_SCENE_PATH)
		if not toy_cat.is_empty():
			toy_cat["id"] = "toy_black_cat"
			toy_cat["name"] = "Toy Black Cat"
			toy_cat["category"] = "Furniture"
			toy_cat["price"] = 35
			catalog.append(toy_cat)
	if FileAccess.file_exists(CAT_TOY_FISH_SCENE_PATH):
		var toy_fish := _create_furniture_definition(CAT_TOY_FISH_SCENE_PATH, BOWL_VISUAL_SCALE)
		if not toy_fish.is_empty():
			toy_fish["id"] = "cat_toy_fish"
			toy_fish["name"] = "Toy Fish"
			toy_fish["category"] = "Furniture"
			toy_fish["price"] = 30
			catalog.append(toy_fish)
	if FileAccess.file_exists(CAT_TOY_ROLLER_TURNTABLE_SCENE_PATH):
		var roller := _create_furniture_definition(CAT_TOY_ROLLER_TURNTABLE_SCENE_PATH, BOWL_VISUAL_SCALE)
		if not roller.is_empty():
			roller["id"] = "cat_toy_roller_turntable"
			roller["name"] = "Roller Ball Turntable"
			roller["category"] = "Furniture"
			roller["price"] = 45
			catalog.append(roller)
	if FileAccess.file_exists(DENIM_WHALE_PLUSH_SCENE_PATH):
		var whale := _create_furniture_definition(DENIM_WHALE_PLUSH_SCENE_PATH)
		if not whale.is_empty():
			whale["id"] = "denim_whale_plush"
			whale["name"] = "Denim Whale Plush"
			whale["category"] = "Toys"
			whale["price"] = 32
			catalog.append(whale)
	if FileAccess.file_exists(CAT_FOOD_CAN_SCENE_PATH):
		var food_can := _create_furniture_definition(CAT_FOOD_CAN_SCENE_PATH)
		if not food_can.is_empty():
			food_can["id"] = "cat_food_can"
			food_can["name"] = "Cat Food Can"
			food_can["category"] = "Food"
			food_can["price"] = 15
			catalog.append(food_can)
	if FileAccess.file_exists(FISH_SCENE_PATH):
		var fish := _create_furniture_definition(FISH_SCENE_PATH, FISH_BOWL_SCALE)
		if not fish.is_empty():
			fish["id"] = "fish"
			fish["name"] = "Fish"
			fish["category"] = "Food"
			fish["price"] = 35
			catalog.append(fish)
	if FileAccess.file_exists(LAWN_SCENE_PATH):
		var lawn := _create_furniture_definition(LAWN_SCENE_PATH)
		if not lawn.is_empty():
			lawn["id"] = "lawn"
			lawn["name"] = "Lawn Tile"
			lawn["category"] = "Outdoor"
			lawn["price"] = 40
			catalog.append(lawn)
	return catalog


func _owns_shop_item(item_id: String) -> bool:
	return item_id != "" and _owned_shop_item_ids.has(item_id)


func _is_consumable_shop_item(item_id: String) -> bool:
	return item_id == "cat_food_can" or item_id == "fish"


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


func _load_game_config() -> void:
	if not FileAccess.file_exists(GAME_CONFIG_PATH):
		return
	var file := FileAccess.open(GAME_CONFIG_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_warning("game_config.json: %s" % json.get_error_message())
		return
	var root: Variant = json.data
	if not root is Dictionary:
		return
	var cfg: Dictionary = root
	if cfg.has("is_dev_mode"):
		isDevMode = bool(cfg["is_dev_mode"])
	elif cfg.has("isDevMode"):
		isDevMode = bool(cfg["isDevMode"])


func _load_object_3d_settings() -> void:
	_object_3d_settings.clear()
	_hand_screen_scale = HAND_VISUAL_SCALE
	if not FileAccess.file_exists(OBJECT_3D_SETTINGS_PATH):
		return
	var file := FileAccess.open(OBJECT_3D_SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		return
	var doc: Dictionary = parsed
	var hand_cfg: Variant = doc.get("hand", null)
	if hand_cfg is Dictionary:
		var hs: Variant = (hand_cfg as Dictionary).get("scale", null)
		if hs != null:
			var ht := typeof(hs)
			if ht == TYPE_FLOAT or ht == TYPE_INT:
				_hand_screen_scale = clampf(float(hs), 0.00001, 0.5)
	var objects_block: Variant = doc.get("objects", null)
	var iter: Dictionary
	if objects_block is Dictionary:
		iter = objects_block
	else:
		iter = doc.duplicate()
		iter.erase("hand")
	for key in iter:
		var cfg: Variant = iter[key]
		if not (cfg is Dictionary):
			continue
		_object_3d_settings[str(key)] = cfg


func _model_settings_for_path(path: String) -> Dictionary:
	var cfg: Variant = _object_3d_settings.get(path, null)
	if cfg is Dictionary:
		return cfg
	var fname := path.get_file()
	cfg = _object_3d_settings.get(fname, null)
	if cfg is Dictionary:
		return cfg
	return {}


func _vec3_from_json(v: Variant, default_v: Vector3 = Vector3.ZERO) -> Vector3:
	if v == null:
		return default_v
	if v is Array and v.size() >= 3:
		return Vector3(float(v[0]), float(v[1]), float(v[2]))
	return default_v


func _scale_mult_from_json(v: Variant) -> Vector3:
	if v == null:
		return Vector3.ONE
	var t := typeof(v)
	if t == TYPE_FLOAT or t == TYPE_INT:
		var s := float(v)
		return Vector3(s, s, s)
	if v is Array:
		if v.size() >= 3:
			return Vector3(float(v[0]), float(v[1]), float(v[2]))
		if v.size() >= 1:
			var s2 := float(v[0])
			return Vector3(s2, s2, s2)
	return Vector3.ONE


func _read_model_overrides_for_path(path: String) -> Dictionary:
	var cfg := _model_settings_for_path(path)
	return {
		"model_offset": _vec3_from_json(cfg.get("position", cfg.get("offset", null))),
		"model_rotation_degrees": _vec3_from_json(cfg.get("rotation_degrees", cfg.get("rotation", null))),
		"model_scale_mult": _scale_mult_from_json(cfg.get("scale", null)),
	}


func _apply_model_overrides_to_instance(instance: Node3D, path: String, visual_scale: float) -> Dictionary:
	var o := _read_model_overrides_for_path(path)
	instance.scale *= visual_scale
	instance.scale *= o["model_scale_mult"] as Vector3
	instance.rotation_degrees += o["model_rotation_degrees"] as Vector3
	instance.position += o["model_offset"] as Vector3
	return o


func _apply_stored_model_overrides(instance: Node3D, definition: Dictionary) -> void:
	instance.scale *= float(definition.get("visual_scale", 1.0))
	var sm: Variant = definition.get("model_scale_mult", Vector3.ONE)
	if sm is Vector3:
		instance.scale *= sm
	var off: Variant = definition.get("model_offset", Vector3.ZERO)
	if off is Vector3:
		instance.position += off
	var rot: Variant = definition.get("model_rotation_degrees", Vector3.ZERO)
	if rot is Vector3:
		instance.rotation_degrees += rot


func _get_room_build_grid_counts() -> Vector2i:
	var min_x: float = floor(_room_walk_bounds.position.x / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE
	var max_x: float = ceil(_room_walk_bounds.end.x / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE
	var min_z: float = floor(_room_walk_bounds.position.z / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE
	var max_z: float = ceil(_room_walk_bounds.end.z / BUILD_GRID_CELL_SIZE) * BUILD_GRID_CELL_SIZE
	var count_x: int = max(int(round((max_x - min_x) / BUILD_GRID_CELL_SIZE)), 1)
	var count_z: int = max(int(round((max_z - min_z) / BUILD_GRID_CELL_SIZE)), 1)
	return Vector2i(count_x, count_z)


func _create_furniture_definition(path: String, visual_scale: float = 1.0) -> Dictionary:
	if path == "" or path == ROOM_SCENE_PATH or path == SKYBOX_SCENE_PATH or path == CAT_SCENE_PATH or path == HAND_SCENE_PATH:
		return {}
	var instance := _instantiate_scene(path)
	if instance == null:
		return {}
	_remove_embedded_gameplay_nodes(instance)
	var model_o := _apply_model_overrides_to_instance(instance, path, visual_scale)
	var bounds := _compute_merged_aabb(instance)
	instance.queue_free()
	if bounds.size.x <= 0.001 or bounds.size.z <= 0.001:
		return {}
	var size_cells := Vector2i(
		max(int(ceil(bounds.size.x / BUILD_GRID_CELL_SIZE)), 1),
		max(int(ceil(bounds.size.z / BUILD_GRID_CELL_SIZE)), 1)
	)
	var grid_dims := _get_room_build_grid_counts()
	size_cells = Vector2i(
		clampi(size_cells.x, 1, grid_dims.x),
		clampi(size_cells.y, 1, grid_dims.y)
	)
	return {
		"name": path.get_file().get_basename(),
		"path": path,
		"visual_scale": visual_scale,
		"size_cells": size_cells,
		"size_world": bounds.size,
		"model_offset": model_o["model_offset"],
		"model_rotation_degrees": model_o["model_rotation_degrees"],
		"model_scale_mult": model_o["model_scale_mult"],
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
	if _build_furniture_catalog.is_empty() or not _build_hover_cell_valid or _placed_furniture_root == null or _build_hover_occupied:
		return
	var ex := _reposition_source_entry_index
	var was_reposition := ex >= 0
	var bowl_snap: Dictionary = {}
	if was_reposition:
		bowl_snap = _reposition_bowl_snapshot.duplicate()
	var definition := _current_furniture_definition()
	var size_cells: Vector2i = definition.get("size_cells", Vector2i(1, 1))
	var occupied_cells := _compute_build_cells(_build_hover_cell, size_cells, _build_hover_rotation_index)
	if not _is_build_cells_available(occupied_cells, ex):
		_build_hover_occupied = true
		_refresh_build_preview_state()
		return
	if was_reposition:
		_reposition_source_entry_index = -1
		_reposition_bowl_snapshot.clear()
		_purge_placed_furniture_entry_at_index(ex)
		if not bowl_snap.is_empty():
			var n_coords := _world_to_grid_coords(_build_hover_cell)
			var nk := _grid_cell_key(n_coords.x, n_coords.y)
			_bowl_food_amounts[nk] = float(bowl_snap.get("amount", 1.0))
			_bowl_food_types[nk] = str(bowl_snap.get("ftype", BOWL_CONTENT_KIBBLE))
			if bool(bowl_snap.get("fed", false)) and not _fed_bowl_cells.has(nk):
				_fed_bowl_cells.append(nk)
	_create_placed_furniture(definition, _build_hover_cell, _build_hover_rotation_index, occupied_cells)
	_refresh_build_preview_state()
	_save_game_data()
	if was_reposition:
		_apply_build_mode_enabled(false)


func _center_build_hover_for_placement() -> void:
	var c: Vector3 = _room_walk_bounds.position + _room_walk_bounds.size * 0.5
	c.y = _room_walk_bounds.position.y
	_build_hover_cell = _snap_world_point_to_grid(c)
	_build_hover_cell_valid = true
	_clamp_build_hover_to_valid_fit(_reposition_source_entry_index)


## Крупные предметы (диван и т.д.) при привязке к центру комнаты вылезают за сетку — ищем ближайшую допустимую клетку.
func _clamp_build_hover_to_valid_fit(exclude_entry_index: int = -1) -> void:
	if _build_furniture_catalog.is_empty():
		return
	var def := _current_furniture_definition()
	var size_cells: Vector2i = def.get("size_cells", Vector2i(1, 1))
	var rs: Vector2i = _get_rotated_size_cells(size_cells, _build_hover_rotation_index)
	var min_ix := int(floor(_room_walk_bounds.position.x / BUILD_GRID_CELL_SIZE))
	var max_ix := int(ceil(_room_walk_bounds.end.x / BUILD_GRID_CELL_SIZE)) - 1
	var min_iz := int(floor(_room_walk_bounds.position.z / BUILD_GRID_CELL_SIZE))
	var max_iz := int(ceil(_room_walk_bounds.end.z / BUILD_GRID_CELL_SIZE)) - 1
	if rs.x > max_ix - min_ix + 1 or rs.y > max_iz - min_iz + 1:
		return
	var start := _world_to_grid_coords(_build_hover_cell)
	var best_dist: float = INF
	var best_cell: Vector3 = _build_hover_cell
	var found := false
	for ogx in range(min_ix, max_ix - rs.x + 2):
		for ogz in range(min_iz, max_iz - rs.y + 2):
			var hover := Vector3(
				(float(ogx) + 0.5) * BUILD_GRID_CELL_SIZE,
				_room_walk_bounds.position.y,
				(float(ogz) + 0.5) * BUILD_GRID_CELL_SIZE
			)
			var cells := _compute_build_cells(hover, size_cells, _build_hover_rotation_index)
			if not _is_build_cells_available(cells, exclude_entry_index):
				continue
			found = true
			var d: float = Vector2(float(ogx - start.x), float(ogz - start.y)).length()
			if d < best_dist:
				best_dist = d
				best_cell = hover
	if found:
		_build_hover_cell = best_cell
		_build_hover_cell_valid = true


func _create_placed_furniture(definition: Dictionary, build_cell: Vector3, rotation_index: int, occupied_cells: Array[Vector2i]) -> Node3D:
	var furniture := Node3D.new()
	furniture.name = "Furniture_%d_%s" % [_placed_furniture_root.get_child_count(), definition.get("name", "item")]
	var path: String = str(definition.get("path", ""))
	_placed_furniture_root.add_child(furniture)

	var visual_root: Node3D = null
	if path != "":
		var instance := _instantiate_scene(path)
		if instance != null:
			instance.name = "Visual"
			_remove_embedded_gameplay_nodes(instance)
			_apply_stored_model_overrides(instance, definition)
			furniture.add_child(instance)
			visual_root = instance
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
		visual_root = mesh_instance

	var sw_fallback := Vector3(BUILD_GRID_CELL_SIZE * 0.92, BUILD_PREVIEW_HEIGHT, BUILD_GRID_CELL_SIZE * 0.92)
	var ssv: Variant = definition.get("size_world", sw_fallback)
	if ssv is Vector3:
		sw_fallback = ssv

	var mb: AABB
	if visual_root != null:
		mb = _merged_visual_aabb_in_furniture_space(furniture, visual_root)
		if mb.size.length() < 0.001:
			mb = AABB(-sw_fallback * 0.5, sw_fallback)
	else:
		mb = AABB(-sw_fallback * 0.5, sw_fallback)

	var body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(
		maxf(mb.size.x, 0.04),
		maxf(mb.size.y, 0.04),
		maxf(mb.size.z, 0.04)
	)
	collision.shape = shape
	collision.position = mb.get_center()
	body.add_child(collision)
	furniture.add_child(body)

	var yaw := float(rotation_index) * PI * 0.5
	var y_min := _aabb_min_y_after_y_rotation(mb, yaw)
	furniture.position = Vector3(build_cell.x, build_cell.y - y_min, build_cell.z)
	furniture.rotation.y = yaw
	var occupied: Dictionary = {}
	for cell in occupied_cells:
		occupied[_grid_cell_key(cell.x, cell.y)] = true
	_placed_furniture_entries.append({
		"node": furniture,
		"occupied": occupied,
		"path": path,
		"cell": build_cell,
		"rotation_index": rotation_index
	})
	if not _furniture_collider_debug_refresh_suspended:
		_refresh_furniture_collider_debug()
		_refresh_cat_perch_points()
	var build_coords := _world_to_grid_coords(build_cell)
	var build_cell_key := _grid_cell_key(build_coords.x, build_coords.y)
	if path == WATER_BOWL_SCENE_PATH:
		if not _bowl_food_amounts.has(build_cell_key):
			_bowl_food_amounts[build_cell_key] = 1.0
		_bowl_food_types[build_cell_key] = BOWL_CONTENT_WATER
		if not _fed_bowl_cells.has(build_cell_key):
			_fed_bowl_cells.append(build_cell_key)
		_add_water_to_bowl(furniture, float(_bowl_food_amounts.get(build_cell_key, 1.0)))
	elif path == BOWL_SCENE_PATH and (_fed_bowl_cells.has(build_cell_key) or _bowl_food_amounts.has(build_cell_key)):
		var ctype := str(_bowl_food_types.get(build_cell_key, BOWL_CONTENT_KIBBLE))
		if ctype != BOWL_CONTENT_WATER:
			_add_food_to_bowl(
				furniture,
				float(_bowl_food_amounts.get(build_cell_key, 1.0)),
				ctype
			)
	return furniture


func _begin_shop_furniture_placement(item_id: String, message: String) -> void:
	var item := _get_shop_item(item_id)
	if item.is_empty():
		return
	var purchase_path := str(item.get("path", ""))
	if purchase_path == "":
		if _hud != null:
			_hud.show_shop_message("Nothing to place")
		return
	for i in range(_build_furniture_catalog.size()):
		if str(_build_furniture_catalog[i].get("path", "")) == purchase_path:
			current_furniture_index = i
			break
	_pick_placement_after_shop_active = true
	_apply_build_mode_enabled(true)
	_center_build_hover_for_placement()
	_rebuild_build_preview_content()
	_refresh_build_preview_state()
	if _hud != null:
		_hud.set_pick_placement_bar_visible(true)
		_hud.show_shop_message(message)
		_hud.update_build_item(_current_build_item_name())
		_hud.update_inventory(_build_furniture_catalog, current_furniture_index)
		_hud.update_build_scale(_current_item_scale())
		if not _is_consumable_shop_item(item_id):
			_hud.close_shop()


func _refresh_furniture_collider_debug() -> void:
	if _furniture_collider_debug_root == null:
		return
	for c in _furniture_collider_debug_root.get_children():
		c.queue_free()
	if not isDevMode:
		_furniture_collider_debug_root.visible = false
		return
	_furniture_collider_debug_root.visible = true
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.2, 1.0, 0.45, 0.2)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	mat.wireframe = true
	var idx := 0
	for entry in _placed_furniture_entries:
		var furniture: Node3D = entry.get("node") as Node3D
		if furniture == null:
			continue
		for child in furniture.get_children():
			if not (child is StaticBody3D):
				continue
			for col_node in child.get_children():
				if not (col_node is CollisionShape3D):
					continue
				var col := col_node as CollisionShape3D
				var box := col.shape as BoxShape3D
				if box == null:
					continue
				var viz := MeshInstance3D.new()
				viz.name = "DbgCollider_%d" % idx
				idx += 1
				var mesh := BoxMesh.new()
				mesh.size = box.size
				viz.mesh = mesh
				viz.material_override = mat
				_furniture_collider_debug_root.add_child(viz)
				viz.global_transform = col.global_transform


func _fill_nearest_bowl_with_food(content_type: String = BOWL_CONTENT_KIBBLE) -> bool:
	var best_entry: Dictionary = {}
	var best_distance := INF
	for entry in _placed_furniture_entries:
		if not _is_food_bowl_entry(entry):
			continue
		var node := entry.get("node") as Node3D
		if node == null:
			continue
		var distance := node.global_position.distance_to(_cat_pivot.global_position)
		if distance < best_distance:
			best_distance = distance
			best_entry = entry
	if best_entry.is_empty():
		return false
	var bowl_node := best_entry.get("node") as Node3D
	if bowl_node == null:
		return false
	_add_food_to_bowl(bowl_node, 1.0, content_type)
	var cell := Vector3.ZERO
	var saved_cell = best_entry.get("cell", Vector3.ZERO)
	if saved_cell is Vector3:
		cell = saved_cell
	var coords := _world_to_grid_coords(cell)
	var cell_key := _grid_cell_key(coords.x, coords.y)
	if not _fed_bowl_cells.has(cell_key):
		_fed_bowl_cells.append(cell_key)
	_bowl_food_amounts[cell_key] = 1.0
	_bowl_food_types[cell_key] = content_type
	_set_bowl_food_amount(bowl_node, 1.0)
	return true


func _is_food_bowl_entry(entry: Dictionary) -> bool:
	return str(entry.get("path", "")) == BOWL_SCENE_PATH


func _is_water_bowl_entry(entry: Dictionary) -> bool:
	return str(entry.get("path", "")) == WATER_BOWL_SCENE_PATH


func _is_any_bowl_entry(entry: Dictionary) -> bool:
	return _is_food_bowl_entry(entry) or _is_water_bowl_entry(entry)


func _add_food_to_bowl(bowl_node: Node3D, amount: float = 1.0, content_type: String = BOWL_CONTENT_KIBBLE) -> void:
	var existing := bowl_node.get_node_or_null("FoodFill")
	if existing != null:
		existing.queue_free()
	var existing_fish := bowl_node.get_node_or_null("FishFill")
	if existing_fish != null:
		existing_fish.queue_free()
	if content_type == BOWL_CONTENT_FISH:
		_add_fish_to_bowl(bowl_node, amount)
		return
	var food := MeshInstance3D.new()
	food.name = "FoodFill"
	var disk := CylinderMesh.new()
	disk.top_radius = 0.46
	disk.bottom_radius = 0.5
	disk.height = 0.12
	disk.radial_segments = 32
	food.mesh = disk
	food.position = Vector3(0.0, 0.28, 0.0)
	food.material_override = _make_cat_food_shader_material()
	bowl_node.add_child(food)
	_set_bowl_food_amount(bowl_node, amount)


func _add_water_to_bowl(bowl_node: Node3D, amount: float = 1.0) -> void:
	var existing := bowl_node.get_node_or_null("WaterFill")
	if existing != null:
		existing.queue_free()
	var w := MeshInstance3D.new()
	w.name = "WaterFill"
	var disk := CylinderMesh.new()
	disk.top_radius = 0.42
	disk.bottom_radius = 0.42
	disk.height = 0.085
	disk.radial_segments = 48
	w.mesh = disk
	w.position = Vector3(0.0, 0.22, 0.0)
	w.material_override = _make_bowl_water_shader_material()
	bowl_node.add_child(w)
	_set_bowl_food_amount(bowl_node, amount)


func _make_bowl_water_shader_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

uniform float fill_level : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float fres = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 2.2);
	float w1 = sin(UV.x * 24.0 + TIME * 2.1) * 0.5 + 0.5;
	float w2 = sin(UV.y * 20.0 - TIME * 1.65 + UV.x * 6.0) * 0.5 + 0.5;
	float rip = (w1 + w2) * 0.08;
	vec3 deep = vec3(0.05, 0.22, 0.38);
	vec3 shallow = vec3(0.2, 0.55, 0.68);
	vec3 col = mix(deep, shallow, fres * 0.85 + rip + fill_level * 0.12);
	col += vec3(0.12, 0.18, 0.22) * fres;
	float a = (0.52 + 0.28 * fres) * smoothstep(0.03, 0.2, fill_level);
	a = clamp(a + rip * 0.15, 0.38, 0.88);
	ALBEDO = col;
	ALPHA = a;
	ROUGHNESS = 0.06;
	METALLIC = 0.12;
	SPECULAR = 0.65;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("fill_level", 1.0)
	return material


func _add_fish_to_bowl(bowl_node: Node3D, amount: float = 1.0) -> void:
	var fish := _instantiate_scene(FISH_SCENE_PATH)
	if fish == null:
		return
	fish.name = "FishFill"
	_remove_embedded_gameplay_nodes(fish)
	_disable_shadows(fish)
	_normalize_fill_model_scale(fish, 0.9)
	fish.scale *= FISH_BOWL_SCALE
	fish.set_meta("base_scale", fish.scale)
	fish.position = Vector3(0.0, 0.34, 0.0)
	fish.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	bowl_node.add_child(fish)
	_set_bowl_food_amount(bowl_node, amount)


func _normalize_fill_model_scale(model: Node3D, target_max_size: float) -> void:
	var bounds := _compute_merged_aabb(model)
	var max_axis: float = max(bounds.size.x, max(bounds.size.y, bounds.size.z))
	if max_axis <= 0.001:
		return
	model.scale *= target_max_size / max_axis


func _set_bowl_food_amount(bowl_node: Node3D, amount: float) -> void:
	var water := bowl_node.get_node_or_null("WaterFill") as MeshInstance3D
	if water != null:
		amount = clampf(amount, 0.0, 1.0)
		if amount <= 0.001:
			water.queue_free()
			return
		var h := 0.045 + amount * 0.055
		water.scale = Vector3(0.38 + amount * 0.62, h / 0.085, 0.38 + amount * 0.62)
		water.position.y = 0.17 + amount * 0.05
		var wmat := water.material_override as ShaderMaterial
		if wmat != null:
			wmat.set_shader_parameter("fill_level", amount)
		return
	var fish := bowl_node.get_node_or_null("FishFill") as Node3D
	if fish != null:
		amount = clampf(amount, 0.0, 1.0)
		if amount <= 0.001:
			fish.queue_free()
		else:
			var base_scale := Vector3.ONE * FISH_BOWL_SCALE
			var saved_base_scale = fish.get_meta("base_scale", base_scale)
			if saved_base_scale is Vector3:
				base_scale = saved_base_scale
			fish.scale = base_scale * (0.35 + amount * 0.65)
		return
	var food := bowl_node.get_node_or_null("FoodFill") as MeshInstance3D
	if food == null:
		return
	amount = clampf(amount, 0.0, 1.0)
	if amount <= 0.001:
		food.queue_free()
		return
	food.scale = Vector3(0.35 + amount * 0.65, 0.55 + amount * 0.45, 0.35 + amount * 0.65)
	var material := food.material_override as ShaderMaterial
	if material != null:
		material.set_shader_parameter("fill_amount", amount)


func _make_cat_food_shader_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_mix;

uniform float fill_amount = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec2 cell = floor(UV * 18.0);
	float n = hash(cell);
	vec3 kibble_a = vec3(0.42, 0.22, 0.08);
	vec3 kibble_b = vec3(0.76, 0.45, 0.16);
	float bite_mask = smoothstep(fill_amount + 0.08, fill_amount - 0.08, UV.y);
	ALBEDO = mix(kibble_a, kibble_b, n) * (0.72 + 0.28 * fill_amount);
	ALPHA = bite_mask;
	ROUGHNESS = 0.88;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _find_placed_furniture_at_cell(world_point: Vector3) -> Node3D:
	var cell_coords := _world_to_grid_coords(_snap_world_point_to_grid(world_point))
	var key := _grid_cell_key(cell_coords.x, cell_coords.y)
	for entry in _placed_furniture_entries:
		if entry.get("occupied", {}).has(key):
			return entry.get("node")
	return null


func _find_furniture_at_current_hover() -> Node3D:
	if not build_mode_enabled or not _build_hover_cell_valid:
		return null
	return _find_placed_furniture_at_cell(_build_hover_cell)


func _request_remove_furniture_at_point(world_floor_point: Vector3) -> bool:
	var target := _find_placed_furniture_at_cell(world_floor_point)
	if target == null:
		return false
	_pending_delete_cell = _snap_world_point_to_grid(world_floor_point)
	_pending_delete_cell_valid = true
	if _hud != null:
		_hud.show_delete_confirmation()
	return true


func _remove_furniture_at_current_hover() -> void:
	if not build_mode_enabled or not _build_hover_cell_valid:
		return
	if _remove_placed_furniture_at_point(_build_hover_cell) and _hud != null:
		_hud.show_shop_message("Removed")


func _remove_placed_furniture_at_point(world_floor_point: Vector3) -> bool:
	var target := _find_placed_furniture_at_cell(world_floor_point)
	if target == null:
		return false
	for i in range(_placed_furniture_entries.size() - 1, -1, -1):
		if _placed_furniture_entries[i].get("node") == target:
			if _is_any_bowl_entry(_placed_furniture_entries[i]):
				_remove_fed_bowl_cell(_placed_furniture_entries[i])
			_placed_furniture_entries.remove_at(i)
			break
	target.queue_free()
	_refresh_build_preview_state()
	_refresh_furniture_collider_debug()
	_refresh_cat_perch_points()
	_save_game_data()
	return true


func _remove_fed_bowl_cell(entry: Dictionary) -> void:
	var cell := Vector3.ZERO
	var saved_cell = entry.get("cell", Vector3.ZERO)
	if saved_cell is Vector3:
		cell = saved_cell
	var coords := _world_to_grid_coords(cell)
	var cell_key := _grid_cell_key(coords.x, coords.y)
	_fed_bowl_cells.erase(cell_key)
	_bowl_food_amounts.erase(cell_key)
	_bowl_food_types.erase(cell_key)


func _remove_placed_furniture_at_screen(screen_position: Vector2) -> bool:
	var floor_point = _screen_to_floor_point(screen_position)
	if floor_point == null:
		return false
	return _remove_placed_furniture_at_point(floor_point)


func _purge_placed_furniture_entry_at_index(i: int) -> void:
	if i < 0 or i >= _placed_furniture_entries.size():
		return
	var entry: Dictionary = _placed_furniture_entries[i]
	if _is_any_bowl_entry(entry):
		_remove_fed_bowl_cell(entry)
	var target: Node3D = entry.get("node")
	_placed_furniture_entries.remove_at(i)
	if target != null and is_instance_valid(target):
		target.queue_free()
	_refresh_furniture_collider_debug()
	_refresh_cat_perch_points()


func _catalog_index_for_furniture_path(path: String) -> int:
	for j in range(_build_furniture_catalog.size()):
		if str(_build_furniture_catalog[j].get("path", "")) == path:
			return j
	return -1


func _catalog_definition_for_furniture_path(path: String) -> Dictionary:
	var ci := _catalog_index_for_furniture_path(path)
	if ci >= 0:
		return _build_furniture_catalog[ci]
	return {}


func _furniture_primary_visual(furniture: Node3D) -> Node3D:
	for c in furniture.get_children():
		if c is StaticBody3D:
			continue
		if c is Node3D:
			return c
	return null


func _end_furniture_context() -> void:
	if _furniture_context_active:
		var n: Node3D = null
		if _furniture_context_entry_index >= 0 and _furniture_context_entry_index < _placed_furniture_entries.size():
			n = _placed_furniture_entries[_furniture_context_entry_index].get("node") as Node3D
		if n != null and is_instance_valid(n):
			n.position.y = _furniture_context_base_y
		_furniture_context_active = false
		_furniture_context_entry_index = -1
		_furniture_context_bob_phase = 0.0
	if _hud != null:
		_hud.hide_furniture_context_menu()
	_refresh_build_preview_state()


func _begin_furniture_context_at_node(node: Node3D) -> void:
	_end_furniture_context()
	var idx := -1
	for i in range(_placed_furniture_entries.size()):
		if _placed_furniture_entries[i].get("node") == node:
			idx = i
			break
	if idx < 0 or node == null or not is_instance_valid(node):
		return
	_furniture_context_active = true
	_furniture_context_entry_index = idx
	_furniture_context_base_y = node.position.y
	_furniture_context_bob_phase = 0.0
	if _hud != null:
		_hud.show_furniture_context_menu()
	_refresh_build_preview_state()


func _try_begin_furniture_context_at_screen(screen_position: Vector2) -> bool:
	if _is_tap_on_cat(screen_position):
		return false
	var floor_point = _screen_to_floor_point(screen_position)
	if floor_point == null:
		return false
	var fnode := _find_placed_furniture_at_cell(floor_point)
	if fnode == null:
		return false
	_begin_furniture_context_at_node(fnode)
	return true


func _update_furniture_context_bob(delta: float) -> void:
	if not _furniture_context_active or _furniture_context_entry_index < 0:
		return
	if _furniture_context_entry_index >= _placed_furniture_entries.size():
		_end_furniture_context()
		return
	var furniture: Node3D = _placed_furniture_entries[_furniture_context_entry_index].get("node") as Node3D
	if furniture == null or not is_instance_valid(furniture):
		_end_furniture_context()
		return
	_furniture_context_bob_phase += delta
	var bob: float = sin(_furniture_context_bob_phase * FURNITURE_CONTEXT_BOB_SPEED) * FURNITURE_CONTEXT_BOB_AMP
	furniture.position.y = _furniture_context_base_y + FURNITURE_CONTEXT_BOB_LIFT + bob


func _rotate_placed_furniture_entry_at_index(entry_index: int) -> bool:
	if entry_index < 0 or entry_index >= _placed_furniture_entries.size():
		return false
	var entry: Dictionary = _placed_furniture_entries[entry_index]
	var furniture: Node3D = entry.get("node") as Node3D
	if furniture == null or not is_instance_valid(furniture):
		return false
	var path: String = str(entry.get("path", ""))
	var def := _catalog_definition_for_furniture_path(path)
	var size_cells: Vector2i = def.get("size_cells", Vector2i(1, 1)) if not def.is_empty() else Vector2i(1, 1)
	var cell_v = entry.get("cell", Vector3.ZERO)
	if not cell_v is Vector3:
		return false
	var build_cell: Vector3 = cell_v
	var old_rot: int = int(entry.get("rotation_index", 0))
	var new_rot: int = (old_rot + 1) % 4
	var new_occupied := _compute_build_cells(build_cell, size_cells, new_rot)
	if not _is_build_cells_available(new_occupied, entry_index):
		if _hud != null:
			_hud.show_shop_message("Некуда повернуть")
		return false
	var visual := _furniture_primary_visual(furniture)
	var sw_fallback := Vector3(BUILD_GRID_CELL_SIZE * 0.92, BUILD_PREVIEW_HEIGHT, BUILD_GRID_CELL_SIZE * 0.92)
	if not def.is_empty():
		var ssv: Variant = def.get("size_world", sw_fallback)
		if ssv is Vector3:
			sw_fallback = ssv
	var mb: AABB
	if visual != null:
		mb = _merged_visual_aabb_in_furniture_space(furniture, visual)
		if mb.size.length() < 0.001:
			mb = AABB(-sw_fallback * 0.5, sw_fallback)
	else:
		mb = AABB(-sw_fallback * 0.5, sw_fallback)
	var yaw := float(new_rot) * PI * 0.5
	var y_min := _aabb_min_y_after_y_rotation(mb, yaw)
	furniture.position = Vector3(build_cell.x, build_cell.y - y_min, build_cell.z)
	furniture.rotation.y = yaw
	var occupied: Dictionary = {}
	for c in new_occupied:
		occupied[_grid_cell_key(c.x, c.y)] = true
	entry["occupied"] = occupied
	entry["rotation_index"] = new_rot
	_refresh_furniture_collider_debug()
	_refresh_cat_perch_points()
	return true


func _begin_furniture_reposition(entry_index: int) -> void:
	if entry_index < 0 or entry_index >= _placed_furniture_entries.size():
		return
	var entry: Dictionary = _placed_furniture_entries[entry_index]
	var path: String = str(entry.get("path", ""))
	var ci := _catalog_index_for_furniture_path(path)
	if ci < 0:
		if _hud != null:
			_hud.show_shop_message("Этот предмет нельзя переместить")
		return
	var fnode: Node3D = entry.get("node") as Node3D
	if fnode != null and is_instance_valid(fnode):
		fnode.visible = false
	_reposition_source_entry_index = entry_index
	_reposition_bowl_snapshot.clear()
	if _is_any_bowl_entry(entry):
		var sc = entry.get("cell", Vector3.ZERO)
		if sc is Vector3:
			var coords := _world_to_grid_coords(sc)
			var ok := _grid_cell_key(coords.x, coords.y)
			_reposition_bowl_snapshot = {
				"amount": float(_bowl_food_amounts.get(ok, 1.0)),
				"ftype": str(_bowl_food_types.get(ok, BOWL_CONTENT_KIBBLE)),
				"fed": _fed_bowl_cells.has(ok)
			}
	current_furniture_index = ci
	var cell_v2 = entry.get("cell", Vector3.ZERO)
	_build_hover_cell = cell_v2 if cell_v2 is Vector3 else Vector3.ZERO
	_build_hover_rotation_index = int(entry.get("rotation_index", 0))
	_build_hover_cell_valid = true
	_apply_build_mode_enabled(true)
	_rebuild_build_preview_content()
	_refresh_build_preview_state()
	if _hud != null:
		_hud.update_build_item(_current_build_item_name())
		_hud.update_inventory(_build_furniture_catalog, current_furniture_index)
		_hud.update_build_scale(_current_item_scale())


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


func _strip_all_lights_recursive(node: Node) -> void:
	for child in node.get_children():
		_strip_all_lights_recursive(child)
	if node is Light3D:
		node.queue_free()


func _room_node_matches_strip_token(node: Node) -> bool:
	var nm := String(node.name).to_lower()
	for token in _ROOM_STRIP_NAME_TOKENS:
		if token.is_empty():
			continue
		if token.to_lower() in nm:
			return true
	return false


func _collect_room_strip_candidates(node: Node, out: Array[Node]) -> void:
	for child in node.get_children():
		_collect_room_strip_candidates(child, out)
	if _room_node_matches_strip_token(node):
		out.append(node)


func _node_depth_from_root(n: Node, root: Node) -> int:
	var d := 0
	var p: Node = n
	while p != null and p != root:
		d += 1
		p = p.get_parent()
	return d


func _strip_embedded_room_furniture_by_name(room_instance: Node3D) -> void:
	if room_instance == null or _ROOM_STRIP_NAME_TOKENS.is_empty():
		return
	var found: Array[Node] = []
	_collect_room_strip_candidates(room_instance, found)
	if found.is_empty():
		return
	found.sort_custom(func(a: Node, b: Node) -> bool:
		return _node_depth_from_root(a, room_instance) > _node_depth_from_root(b, room_instance)
	)
	for n in found:
		if is_instance_valid(n) and is_instance_valid(n.get_parent()):
			n.queue_free()


## room_blank.glb (Sketchfab): узел Window1_1 + Object_6 — плоская сетка в центре комнаты (стол), в glTF ошибочно как «окно».
func _strip_room_blank_sketchfab_center_table(room_instance: Node3D) -> void:
	if room_instance == null:
		return
	var victim: Node = room_instance.find_child("Window1_1", true, false)
	if victim != null and is_instance_valid(victim.get_parent()):
		victim.queue_free()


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


## AABB всех мешей визуала в локальных координатах furniture (после scale из настроек).
func _merged_visual_aabb_in_furniture_space(furniture: Node3D, visual_root: Node3D) -> AABB:
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(visual_root, meshes)
	var has_bounds := false
	var merged := AABB()
	for mesh in meshes:
		for corner in _get_aabb_corners(mesh.get_aabb()):
			var p: Vector3 = furniture.to_local(mesh.global_transform * corner)
			if not has_bounds:
				merged = AABB(p, Vector3.ZERO)
				has_bounds = true
			else:
				merged = merged.expand(p)
	if has_bounds:
		return merged
	return AABB()


func _aabb_min_y_after_y_rotation(aabb: AABB, yaw: float) -> float:
	var b := Basis.from_euler(Vector3(0.0, yaw, 0.0))
	var lo := INF
	for cx in [aabb.position.x, aabb.end.x]:
		for cy in [aabb.position.y, aabb.end.y]:
			for cz in [aabb.position.z, aabb.end.z]:
				var r: Vector3 = b * Vector3(cx, cy, cz)
				lo = minf(lo, r.y)
	return lo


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
		"yell": _pick_first_animation(["Agression_astart", "Agression", "Fear_IP", "Fear_RM", "Idle_4"]),
		"scratch": _pick_first_animation(["Scratch", "Caress_sit", "Caress_idle"]),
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


func _reset_cat_accident_timer() -> void:
	var min_time := CAT_ACCIDENT_DEV_TIMER_MIN if isDevMode else CAT_ACCIDENT_TIMER_MIN
	var max_time := CAT_ACCIDENT_DEV_TIMER_MAX if isDevMode else CAT_ACCIDENT_TIMER_MAX
	_cat_accident_timer = randf_range(min_time, max_time)


func _update_cat_accident_behavior(delta: float) -> void:
	if _action_active or build_mode_enabled or _cat_is_on_perch:
		return
	if _cat_state == CAT_STATE_PEE or _cat_state == CAT_STATE_POOP:
		return
	if _cat_state == CAT_STATE_JUMP or _cat_state == CAT_STATE_TURN_LEFT or _cat_state == CAT_STATE_TURN_RIGHT:
		return
	_cat_accident_timer -= delta
	if _cat_accident_timer > 0.0:
		return
	var cleanliness_pressure: float = clampf((100.0 - _pet_cleanliness) / 100.0, 0.0, 1.0)
	var chance: float = 0.35 + cleanliness_pressure * 0.45
	if isDevMode:
		chance = 1.0
	_reset_cat_accident_timer()
	if randf() > chance:
		return
	_begin_cat_accident(MESS_TYPE_POOP if randf() < 0.42 else MESS_TYPE_PEE)


func _begin_cat_accident(mess_type: String) -> void:
	var point := _random_floor_point()
	_enter_cat_state(CAT_STATE_TROT if _cat_animation_map.get("trot", "") != "" else CAT_STATE_WALK)
	_cat_pending_accident_type = mess_type
	_cat_forced_arrival_state = CAT_STATE_POOP if mess_type == MESS_TYPE_POOP else CAT_STATE_PEE
	_configure_cat_path(point, 1.0)


func _spawn_cat_accident_result(state_name: String) -> void:
	var mess_type := MESS_TYPE_POOP if state_name == CAT_STATE_POOP else MESS_TYPE_PEE
	var offset := _cat_pivot.global_basis.z * 0.34
	var world_position := _cat_pivot.global_position + offset
	world_position.y = _room_walk_bounds.position.y + BUILD_GRID_HEIGHT + 0.01
	_create_mess(mess_type, to_local(world_position), _cat_pivot.rotation.y, true)
	_pet_cleanliness = maxf(0.0, _pet_cleanliness - CAT_ACCIDENT_CLEANLINESS_LOSS)
	if _hud != null:
		_hud.update_stats(_pet_hunger, _pet_happiness, _pet_energy, _pet_cleanliness)
	_save_game_data()


func _create_mess(mess_type: String, local_position: Vector3, rotation_y: float, save_entry: bool) -> Node3D:
	if _mess_root == null:
		return null
	var mess := Node3D.new()
	mess.name = "Mess_%s_%d" % [mess_type, _mess_root.get_child_count()]
	mess.position = local_position
	mess.rotation.y = rotation_y
	_mess_root.add_child(mess)
	if mess_type == MESS_TYPE_POOP:
		_build_poop_mess(mess)
	else:
		_build_pee_mess(mess)
	if save_entry:
		_mess_entries.append({
			"type": mess_type,
			"position": local_position,
			"rotation_y": rotation_y
		})
	return mess


func _build_pee_mess(root: Node3D) -> void:
	var puddle := MeshInstance3D.new()
	puddle.name = "PeePuddle"
	var mesh := QuadMesh.new()
	mesh.size = Vector2(randf_range(0.72, 1.08), randf_range(0.42, 0.68))
	puddle.mesh = mesh
	puddle.rotation.x = -PI * 0.5
	puddle.material_override = _make_pee_shader_material()
	root.add_child(puddle)


func _build_poop_mess(root: Node3D) -> void:
	if FileAccess.file_exists(POO_SCENE_PATH):
		var poo: Node3D = _instantiate_scene(POO_SCENE_PATH)
		if poo != null:
			poo.name = "PooModel"
			_remove_embedded_gameplay_nodes(poo)
			_disable_shadows(poo)
			root.add_child(poo)
			var o := _read_model_overrides_for_path(POO_SCENE_PATH)
			poo.scale *= o["model_scale_mult"] as Vector3
			poo.rotation_degrees += o["model_rotation_degrees"] as Vector3
			poo.position += o["model_offset"] as Vector3
			poo.rotation_degrees.y += randf_range(-22.0, 22.0)
			_normalize_fill_model_scale(poo, POO_VISUAL_MAX_EXTENT)
			_apply_poop_stink_vfx(root)
			return
	var material := _make_poop_shader_material()
	for i in range(3):
		var blob := MeshInstance3D.new()
		blob.name = "PoopBlob%d" % i
		var sphere := SphereMesh.new()
		sphere.radius = 0.11 + float(i) * 0.025
		sphere.height = 0.16 + float(i) * 0.035
		blob.mesh = sphere
		blob.position = Vector3(randf_range(-0.13, 0.13), 0.08, randf_range(-0.1, 0.12))
		blob.scale = Vector3(1.2, 0.55, 0.9)
		blob.material_override = material
		root.add_child(blob)
	_apply_poop_stink_vfx(root)


func _make_pee_shader_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

void fragment() {
	vec2 p = UV - vec2(0.5);
	float edge = smoothstep(0.5, 0.18, length(p * vec2(1.0, 1.45)));
	float ripple = 0.08 * sin((p.x + p.y + TIME * 0.35) * 24.0);
	ALBEDO = vec3(0.82, 0.66, 0.18);
	ALPHA = clamp(edge * (0.42 + ripple), 0.0, 0.48);
	ROUGHNESS = 0.08;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _make_poop_shader_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_mix;

void fragment() {
	float bands = sin((UV.y + UV.x * 0.35) * 18.0) * 0.08;
	ALBEDO = vec3(0.25 + bands, 0.12, 0.045);
	ROUGHNESS = 0.92;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _apply_poop_stink_vfx(mess_root: Node3D) -> void:
	var haze := MeshInstance3D.new()
	haze.name = "StinkHaze"
	var sm := SphereMesh.new()
	sm.radius = 0.4
	sm.height = 0.52
	sm.radial_segments = 14
	sm.rings = 6
	haze.mesh = sm
	haze.position = Vector3(0.0, POO_VISUAL_MAX_EXTENT * 0.28, 0.0)
	haze.material_override = _make_stink_haze_shader_material()
	mess_root.add_child(haze)


func _make_stink_haze_shader_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

void fragment() {
	vec2 uv = UV * 2.0 - vec2(1.0);
	float d = length(uv);
	float puff = smoothstep(1.0, 0.22, d);
	float t = TIME * 1.85;
	float n = sin(uv.x * 9.0 + t) * sin(uv.y * 7.0 - t * 0.65);
	n += sin((d - t * 0.14) * 15.0) * 0.38;
	float pulse = 0.52 + 0.48 * sin(t * 3.1 + d * 7.5);
	vec3 gas_a = vec3(0.4, 0.58, 0.07);
	vec3 gas_b = vec3(0.52, 0.35, 0.11);
	vec3 col = mix(gas_a, gas_b, clamp(n * 0.5 + 0.5, 0.0, 1.0));
	float alpha = puff * (0.13 + 0.11 * pulse) * (0.72 + 0.28 * abs(n));
	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 0.4);
	EMISSION = col * (0.07 + 0.06 * pulse);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _choose_rest_state() -> String:
	if not _cat_is_on_perch and not _action_active:
		if _pet_energy < AI_ENERGY_URGENT:
			if _cat_animation_map.get("sleep_start", "") != "":
				return CAT_STATE_SLEEP
			return CAT_STATE_LIE if _cat_animation_map.get("lie_start", "") != "" else CAT_STATE_IDLE
		if _pet_cleanliness < AI_CLEAN_LOW and randf() < 0.65:
			return CAT_STATE_GROOM_SIT if randf() < 0.55 else CAT_STATE_GROOM_LIE
		if _pet_happiness < AI_HAPPY_LOW and randf() < 0.55:
			if randf() < 0.4 and _cat_animation_map.get("yell", "") != "":
				return CAT_STATE_YELL
			return CAT_STATE_PLAY if _cat_animation_map.get("play", "") != "" else CAT_STATE_IDLE
		if _pet_energy < AI_ENERGY_LOW and randf() < 0.40:
			return CAT_STATE_LIE if _cat_animation_map.get("lie_start", "") != "" else CAT_STATE_SIT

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
			_cat_state_duration = _action_duration if _action_active and _action_name == "feed" else randf_range(2.8, 4.2)
			_play_cat_animation(_cat_animation_map.get("eat_start", ""))
		CAT_STATE_DRINK:
			_cat_state_duration = _action_duration if _action_active and _action_name == "drink" else randf_range(2.2, 3.4)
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
		CAT_STATE_PEE:
			_cat_state_duration = 2.6
			_cat_accident_spawned = false
			_play_cat_animation(_cat_animation_map.get("crouch_start", _cat_animation_map.get("sit_start", "")))
		CAT_STATE_POOP:
			_cat_state_duration = 3.2
			_cat_accident_spawned = false
			_play_cat_animation(_cat_animation_map.get("sit_start", _cat_animation_map.get("crouch_start", "")))
		CAT_STATE_YELL:
			_cat_state_duration = randf_range(0.9, 1.8)
			_play_cat_animation(_cat_animation_map.get("yell", _cat_animation_map.get("idle", "")))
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
			if _cat_state_time >= _cat_state_duration and _cat_forced_arrival_state == "":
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
			if _cat_state_time >= _cat_state_duration and _cat_forced_arrival_state == "":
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
		CAT_STATE_PEE, CAT_STATE_POOP:
			if _cat_state_time >= 0.45:
				var loop_animation: String = _cat_animation_map.get("crouch_loop", _cat_animation_map.get("sit_loop", ""))
				if loop_animation != "":
					_play_cat_animation(loop_animation)
			if not _cat_accident_spawned and _cat_state_time >= _cat_state_duration * 0.58:
				_cat_accident_spawned = true
				_spawn_cat_accident_result(_cat_state)
			if _cat_state_time >= _cat_state_duration:
				_cat_pending_accident_type = ""
				if _cat_animation_map.get("crouch_end", "") != "":
					_play_cat_animation(_cat_animation_map.get("crouch_end", ""))
				_enter_cat_state(CAT_STATE_WALK)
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
		CAT_STATE_YELL:
			if _cat_state_time >= _cat_state_duration:
				_enter_cat_state(CAT_STATE_SIT if _cat_animation_map.get("sit_start", "") != "" else CAT_STATE_IDLE)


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
	var skip_collision_for_feed_arrival := false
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
		if (_cat_forced_arrival_state == CAT_STATE_EAT or _cat_forced_arrival_state == CAT_STATE_DRINK) \
			and target_distance <= CAT_FEED_ARRIVAL_RADIUS:
			_cat_move_progress = 1.0
			next_position = Vector3(_cat_move_to.x, current_position.y, _cat_move_to.z)
			skip_collision_for_feed_arrival = true
		else:
			var slowdown_factor: float = clampf(target_distance / CAT_SLOWDOWN_DISTANCE, 0.32, 1.0)
			var step: float = min(total_path_distance, locomotion_speed * slowdown_factor * delta)
			_cat_move_progress = clampf(_cat_move_progress + step / total_path_distance, 0.0, 1.0)
			next_position = _evaluate_cat_path(_cat_move_progress)
	else:
		_cat_move_progress = 1.0

	if _cat_state != CAT_STATE_JUMP:
		next_position = _clamp_point_to_walk_bounds(next_position)
		if not skip_collision_for_feed_arrival:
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
		_append_carton_box_perch_points()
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
	_append_carton_box_perch_points()


func _refresh_cat_perch_points() -> void:
	var room_model: Node3D = _room_root.get_node_or_null("RoomModel") as Node3D
	if room_model != null:
		_collect_room_perch_points(room_model)


func _append_carton_box_perch_points() -> void:
	for entry in _placed_furniture_entries:
		if str(entry.get("path", "")) != CARTON_BOX_SCENE_PATH:
			continue
		var furniture_root: Node3D = entry.get("node") as Node3D
		if furniture_root == null:
			continue
		var perch: Vector3 = _carton_box_perch_point_for_furniture(furniture_root)
		if perch.is_zero_approx():
			continue
		if perch.y < _cat_ground_offset + 0.03:
			continue
		if _can_add_perch_point(perch):
			_cat_perch_points.append(perch)
			_cat_perch_types.append(PERCH_PLAY)
			_cat_perch_weights.append(CARTON_BOX_PERCH_WEIGHT)
			_cat_perch_cooldowns_ms.append(DEFAULT_PERCH_COOLDOWN_MS)
			_cat_perch_last_used_ms.append(-DEFAULT_PERCH_COOLDOWN_MS)


func _carton_box_perch_point_for_furniture(furniture_root: Node3D) -> Vector3:
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(furniture_root, meshes)
	var has_bounds := false
	var merged := AABB()
	for mesh in meshes:
		var b: AABB = _mesh_world_aabb(mesh)
		if not has_bounds:
			merged = b
			has_bounds = true
		else:
			merged = merged.merge(b)
	if has_bounds and merged.size.length() > 0.001:
		var top_y: float = merged.position.y + merged.size.y
		var perch := Vector3(
			merged.position.x + merged.size.x * 0.5,
			top_y + _cat_ground_offset,
			merged.position.z + merged.size.z * 0.5
		)
		return _clamp_point_to_walk_bounds(perch)
	for child in furniture_root.get_children():
		if not (child is StaticBody3D):
			continue
		for col_node in child.get_children():
			if not (col_node is CollisionShape3D):
				continue
			var col := col_node as CollisionShape3D
			var box := col.shape as BoxShape3D
			if box == null:
				continue
			var xf: Transform3D = col.global_transform
			var top_world: Vector3 = xf.origin + xf.basis.y * (box.size.y * 0.5)
			var perch2: Vector3 = to_local(top_world)
			perch2.y += _cat_ground_offset
			return _clamp_point_to_walk_bounds(perch2)
	return Vector3.ZERO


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
				_handle_tap_candidate(event.position, false)
		if _touch_points.is_empty():
			_pending_tap_active = false

	if _touch_points.size() < 2:
		_last_pinch_distance = -1.0
		_last_two_finger_center = Vector2.ZERO


func _handle_tap_candidate(screen_position: Vector2, from_mouse_click: bool = false) -> void:
	if _furniture_context_active:
		_end_furniture_context()
		return
	if build_mode_enabled:
		_update_build_hover(screen_position)
		if not _build_hover_cell_valid:
			return
		if _pick_placement_after_shop_active:
			if from_mouse_click and not _build_hover_occupied \
				and _find_placed_furniture_at_cell(_build_hover_cell) == null:
				_on_pick_placement_confirm_pressed()
			return
		if _find_placed_furniture_at_cell(_build_hover_cell) != null:
			_request_remove_furniture_at_point(_build_hover_cell)
		else:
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
		if is_double_tap:
			_focus_camera_on_cat()
		elif _hud != null and not _action_active:
			_hud.show_action_menu()
		else:
			_trigger_cat_pet_reaction()
		return

	_send_cat_to_screen_point(screen_position)


func _handle_long_press_candidate(screen_position: Vector2, duration_ms: int) -> void:
	if build_mode_enabled:
		_update_build_hover(screen_position)
		if _pick_placement_after_shop_active:
			return
		var existing_at_hover := _find_furniture_at_current_hover()
		if existing_at_hover != null:
			_begin_furniture_context_at_node(existing_at_hover)
			return
		_place_build_item()
		return
	if _try_begin_furniture_context_at_screen(screen_position):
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
				_handle_tap_candidate(event.position, true)
			_mouse_click_candidate = false
		if event.double_click and _is_tap_on_cat(event.position):
			_focus_camera_on_cat()
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		if build_mode_enabled and event.pressed:
			var floor_point = _screen_to_floor_point(event.position)
			if floor_point != null:
				_request_remove_furniture_at_point(floor_point)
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
		var viewport_size: Vector2 = get_viewport().get_visible_rect().size
		var normalized_x: float = (_hand_current_screen_position.x / max(viewport_size.x, 1.0)) - 0.5
		var normalized_y: float = (_hand_current_screen_position.y / max(viewport_size.y, 1.0)) - 0.5
		var cam_basis: Basis = _camera.global_transform.basis.orthonormalized()
		var local_offset := Vector3(
			normalized_x * 1.8,
			-normalized_y * 1.15 - 0.15,
			-1.35
		)
		var scaled_basis: Basis = cam_basis * Basis.from_scale(Vector3.ONE * _hand_screen_scale)
		var world_origin: Vector3 = _camera.global_position + cam_basis * local_offset
		_hand_root.global_transform = Transform3D(scaled_basis, world_origin)
	if _command_indicator_root != null and _command_indicator_root.visible:
		if _command_indicator_timer >= 0.0:
			_command_indicator_timer -= delta
			_command_indicator_root.position.y += delta * 0.24
			var indicator_scale: float = 0.78 + sin((1.0 - _command_indicator_timer / COMMAND_INDICATOR_DURATION) * PI) * 0.34
			_command_indicator_root.scale = Vector3.ONE * indicator_scale
			if _command_indicator_timer <= 0.0:
				_command_indicator_root.visible = false


# ── Sims Mobile systems ───────────────────────────────────────────────────────

func _setup_hud() -> void:
	var hud_script = load("res://scripts/game_hud.gd")
	if hud_script == null:
		return
	_hud = CanvasLayer.new()
	_hud.set_script(hud_script)
	add_child(_hud)
	_hud.action_selected.connect(_on_action_selected)
	_hud.build_rotate_pressed.connect(_on_build_rotate)
	_hud.build_item_selected.connect(_on_build_item_selected)
	_hud.build_scale_decrease.connect(_on_build_scale_decrease)
	_hud.build_scale_increase.connect(_on_build_scale_increase)
	_hud.build_delete_pressed.connect(_on_build_delete_pressed)
	_hud.shop_item_buy_requested.connect(_on_shop_item_buy_requested)
	_hud.shop_item_used.connect(_on_shop_item_used)
	_hud.delete_confirmed.connect(_on_delete_confirmed)
	_hud.furniture_context_move_pressed.connect(_on_furniture_context_move)
	_hud.furniture_context_rotate_pressed.connect(_on_furniture_context_rotate)
	_hud.furniture_context_delete_pressed.connect(_on_furniture_context_delete)
	_hud.furniture_context_cancel_pressed.connect(_on_furniture_context_cancel)
	_hud.pick_placement_confirm_pressed.connect(_on_pick_placement_confirm_pressed)
	_hud.pick_placement_cancel_pressed.connect(_on_pick_placement_cancel_pressed)
	_hud.continue_game_requested.connect(_on_continue_game_requested)
	_hud.new_game_requested.connect(_on_new_game_requested)
	_hud.update_stats(_pet_hunger, _pet_happiness, _pet_energy, _pet_cleanliness)
	_hud.update_economy(_coins, _xp, _level)
	_hud.update_shop(_shop_catalog, _owned_shop_item_ids, _coins, isDevMode)
	_hud.update_build_item(_current_build_item_name())
	_hud.update_inventory(_build_furniture_catalog, current_furniture_index)
	_hud.update_build_scale(_current_item_scale())
	if _save_exists_on_start:
		_hud.show_start_panel()


func _update_pet_stats(delta: float) -> void:
	if not _action_active:
		_pet_hunger      = maxf(0.0, _pet_hunger      - STAT_DECAY_HUNGER      * delta)
		_pet_happiness   = maxf(0.0, _pet_happiness   - STAT_DECAY_HAPPINESS   * delta)
		_pet_energy      = maxf(0.0, _pet_energy      - STAT_DECAY_ENERGY      * delta)
		_pet_cleanliness = maxf(0.0, _pet_cleanliness - STAT_DECAY_CLEANLINESS * delta)
	match _cat_state:
		CAT_STATE_EAT:
			if not _action_active:
				_pet_hunger = minf(100.0, _pet_hunger + AI_AUTO_EAT_RATE * delta)
		CAT_STATE_SLEEP, CAT_STATE_LIE:
			if not _action_active:
				_pet_energy = minf(100.0, _pet_energy + AI_AUTO_SLEEP_RATE * delta)
		CAT_STATE_GROOM_SIT, CAT_STATE_GROOM_LIE:
			if not _action_active:
				_pet_cleanliness = minf(100.0, _pet_cleanliness + AI_AUTO_GROOM_RATE * delta)
		CAT_STATE_PLAY, CAT_STATE_TROT, CAT_STATE_WALK:
			if not _action_active:
				_pet_happiness = minf(100.0, _pet_happiness + AI_AUTO_PLAY_RATE * delta)
	if _hud != null:
		_hud.update_stats(_pet_hunger, _pet_happiness, _pet_energy, _pet_cleanliness)


func _update_active_action(delta: float) -> void:
	if not _action_active:
		return
	if _action_name == "feed" and _active_feed_bowl_cell != "" and _cat_state != CAT_STATE_EAT:
		if _hud != null:
			_hud.update_action_progress(0.0)
		return
	if _action_name == "drink" and _active_feed_bowl_cell != "" and _cat_state != CAT_STATE_DRINK:
		if _hud != null:
			_hud.update_action_progress(0.0)
		return
	_action_timer += delta
	var progress := clampf(_action_timer / _action_duration, 0.0, 1.0)
	if _action_name == "feed" and _active_feed_bowl_cell != "":
		_consume_active_bowl_food(progress)
	if _action_name == "drink" and _active_feed_bowl_cell != "":
		_consume_active_bowl_food(progress)
	if _hud != null:
		_hud.update_action_progress(progress)
	if _action_timer >= _action_duration:
		_complete_action()


func _update_autosave(delta: float) -> void:
	_autosave_timer -= delta
	if _autosave_timer > 0.0:
		return
	_autosave_timer = AUTOSAVE_INTERVAL
	_save_game_data()


func _complete_action() -> void:
	_action_active = false
	match _action_stat:
		"hunger":      _pet_hunger      = minf(100.0, _pet_hunger      + _action_stat_gain)
		"happiness":   _pet_happiness   = minf(100.0, _pet_happiness   + _action_stat_gain)
		"energy":      _pet_energy      = minf(100.0, _pet_energy      + _action_stat_gain)
		"cleanliness": _pet_cleanliness = minf(100.0, _pet_cleanliness + _action_stat_gain)
	_coins += _action_coin_reward
	_xp    += _action_xp_reward
	if _xp >= XP_PER_LEVEL:
		_xp -= XP_PER_LEVEL
		_level += 1
	if _hud != null:
		_hud.hide_action_progress()
		_hud.show_reward(_action_coin_reward, _action_xp_reward)
		_hud.update_stats(_pet_hunger, _pet_happiness, _pet_energy, _pet_cleanliness)
		_hud.update_economy(_coins, _xp, _level)
		_hud.update_shop(_shop_catalog, _owned_shop_item_ids, _coins, isDevMode)
	_save_game_data()
	_active_feed_bowl_cell = ""
	_pick_new_cat_destination()


func _update_cat_ai(delta: float) -> void:
	if _action_active or build_mode_enabled:
		_ai_need_timer = randf_range(AI_NEED_POLL_MIN, AI_NEED_POLL_MAX)
		return
	_ai_need_timer -= delta
	if _ai_need_timer > 0.0:
		return
	_ai_need_timer = randf_range(AI_NEED_POLL_MIN, AI_NEED_POLL_MAX)

	var can_interrupt := _cat_state in [
		CAT_STATE_IDLE, CAT_STATE_SIT, CAT_STATE_SIT_END,
		CAT_STATE_WALK, CAT_STATE_GROOM_SIT, CAT_STATE_GROOM_LIE
	]
	if not can_interrupt:
		return

	# Срочный голод → идёт к миске
	if _pet_hunger < AI_HUNGER_URGENT:
		var bowl_entry := _find_nearest_bowl_with_food()
		if bowl_entry.is_empty():
			_fill_nearest_bowl_with_food(BOWL_CONTENT_KIBBLE)
			bowl_entry = _find_nearest_bowl_with_food()
		if not bowl_entry.is_empty():
			_ai_walk_to_bowl(bowl_entry)
			return

	# Срочная усталость → ложится спать
	if _pet_energy < AI_ENERGY_URGENT:
		_enter_cat_state(CAT_STATE_TROT if _cat_animation_map.get("trot", "") != "" else CAT_STATE_WALK)
		_cat_forced_arrival_state = CAT_STATE_SLEEP if _cat_animation_map.get("sleep_start", "") != "" else CAT_STATE_LIE
		return

	# Низкое счастье → мяукает или играет
	if _pet_happiness < AI_HAPPY_LOW:
		if randf() < 0.5 and _cat_animation_map.get("yell", "") != "":
			_enter_cat_state(CAT_STATE_YELL)
		else:
			_enter_cat_state(CAT_STATE_PLAY if _cat_animation_map.get("play", "") != "" else CAT_STATE_TROT)
		return

	# Грязный → умывается
	if _pet_cleanliness < AI_CLEAN_LOW:
		_enter_cat_state(CAT_STATE_GROOM_SIT if randf() < 0.6 else CAT_STATE_GROOM_LIE)
		return

	# Немного голоден → бредёт к миске
	if _pet_hunger < AI_HUNGER_LOW and randf() < 0.35:
		var bowl_entry := _find_nearest_bowl_with_food()
		if bowl_entry.is_empty():
			_fill_nearest_bowl_with_food(BOWL_CONTENT_KIBBLE)
			bowl_entry = _find_nearest_bowl_with_food()
		if not bowl_entry.is_empty():
			_ai_walk_to_bowl(bowl_entry)
			return


func _ai_walk_to_bowl(entry: Dictionary) -> void:
	var cell := Vector3.ZERO
	var saved_cell = entry.get("cell", Vector3.ZERO)
	if saved_cell is Vector3:
		cell = saved_cell
	var coords := _world_to_grid_coords(cell)
	_active_feed_bowl_cell = _grid_cell_key(coords.x, coords.y)
	_active_feed_start_amount = float(_bowl_food_amounts.get(_active_feed_bowl_cell, 1.0))
	var node := entry.get("node") as Node3D
	var target := cell
	if node != null:
		target = to_local(node.global_position)
		var d := target - _cat_pivot.position
		d.y = 0.0
		if d.length() > 0.001:
			target -= d.normalized() * 0.9
	target.y = _cat_ground_offset
	_enter_cat_state(CAT_STATE_TROT if _cat_animation_map.get("trot", "") != "" else CAT_STATE_WALK)
	_cat_forced_arrival_state = CAT_STATE_EAT
	_configure_cat_path(_clamp_point_to_walk_bounds(target), 0.75)


func _get_object_behaviors(path: String) -> Array:
	match path:
		CARTON_BOX_SCENE_PATH:
			return [[CAT_STATE_SLEEP, 50], [CAT_STATE_SIT, 35], [CAT_STATE_PLAY, 15]]
		COUCH_SCENE_PATH:
			return [[CAT_STATE_SLEEP, 45], [CAT_STATE_SIT, 30], [CAT_STATE_GROOM_SIT, 15], [CAT_STATE_PLAY, 10]]
		DONUT_PET_BED_SCENE_PATH:
			return [[CAT_STATE_SLEEP, 70], [CAT_STATE_GROOM_SIT, 20], [CAT_STATE_SIT, 10]]
		ORGANIC_WOOD_BOOKCASE_SCENE_PATH:
			return [[CAT_STATE_SIT, 50], [CAT_STATE_SLEEP, 30], [CAT_STATE_PLAY, 20]]
		SCRATCHING_POST_SCENE_PATH:
			return [[CAT_STATE_PLAY, 65], [CAT_STATE_SIT, 25], [CAT_STATE_GROOM_SIT, 10]]
		SCRATCHED_CAT_TOWER_SCENE_PATH:
			return [[CAT_STATE_PLAY, 45], [CAT_STATE_SLEEP, 35], [CAT_STATE_SIT, 20]]
		TABLE_SCENE_PATH:
			return [[CAT_STATE_SIT, 40], [CAT_STATE_SLEEP, 30], [CAT_STATE_PLAY, 20], [CAT_STATE_CROUCH, 10]]
		TOY_BLACK_CAT_SCENE_PATH, CAT_TOY_FISH_SCENE_PATH, CAT_TOY_ROLLER_TURNTABLE_SCENE_PATH:
			return [[CAT_STATE_PLAY, 80], [CAT_STATE_CROUCH, 20]]
		DENIM_WHALE_PLUSH_SCENE_PATH:
			return [[CAT_STATE_PLAY, 60], [CAT_STATE_SLEEP, 25], [CAT_STATE_SIT, 15]]
		CAT_LITTER_BOX_SCENE_PATH:
			return [[CAT_STATE_GROOM_SIT, 60], [CAT_STATE_SIT, 40]]
		WATER_BOWL_SCENE_PATH:
			return [[CAT_STATE_DRINK, 100]]
		FISH_SCENE_PATH, CAT_FOOD_CAN_SCENE_PATH:
			return [[CAT_STATE_PLAY, 60], [CAT_STATE_CROUCH, 40]]
		LAWN_SCENE_PATH:
			return [[CAT_STATE_WALK, 40], [CAT_STATE_PLAY, 35], [CAT_STATE_LIE, 25]]
	return []


func _weighted_random_state(behaviors: Array) -> String:
	var total := 0
	for b in behaviors:
		total += b[1]
	if total <= 0:
		return ""
	var roll := randi() % total
	var cumulative := 0
	for b in behaviors:
		cumulative += b[1]
		if roll < cumulative:
			return b[0]
	return behaviors[-1][0]


func _update_cat_object_ai(delta: float) -> void:
	if _action_active or build_mode_enabled:
		_ai_obj_timer = randf_range(AI_OBJ_POLL_MIN, AI_OBJ_POLL_MAX)
		return
	_ai_obj_timer -= delta
	if _ai_obj_timer > 0.0:
		return
	_ai_obj_timer = randf_range(AI_OBJ_POLL_MIN, AI_OBJ_POLL_MAX)

	var can_interrupt := _cat_state in [
		CAT_STATE_IDLE, CAT_STATE_SIT, CAT_STATE_WALK,
		CAT_STATE_GROOM_SIT, CAT_STATE_GROOM_LIE
	]
	if not can_interrupt:
		return

	var candidates: Array = []
	for entry in _placed_furniture_entries:
		var path := str(entry.get("path", ""))
		var behaviors := _get_object_behaviors(path)
		if behaviors.is_empty():
			continue
		var node := entry.get("node") as Node3D
		if node == null or not is_instance_valid(node):
			continue
		candidates.append({"entry": entry, "path": path, "behaviors": behaviors, "node": node})

	if candidates.is_empty():
		return

	var chosen: Dictionary = candidates[randi() % candidates.size()]
	var state := _weighted_random_state(chosen.behaviors)
	if state == "":
		return

	# Drink — reuse existing water bowl walk logic
	if state == CAT_STATE_DRINK:
		var water_entry := _find_nearest_water_bowl_with_water()
		if not water_entry.is_empty():
			var cell := Vector3.ZERO
			var saved_cell = water_entry.get("cell", Vector3.ZERO)
			if saved_cell is Vector3:
				cell = saved_cell
			var coords := _world_to_grid_coords(cell)
			_active_feed_bowl_cell = _grid_cell_key(coords.x, coords.y)
			_active_feed_start_amount = float(_bowl_food_amounts.get(_active_feed_bowl_cell, 1.0))
			var wnode := water_entry.get("node") as Node3D
			var wtarget := cell
			if wnode != null:
				wtarget = to_local(wnode.global_position)
				var wd := wtarget - _cat_pivot.position
				wd.y = 0.0
				if wd.length() > 0.001:
					wtarget -= wd.normalized() * 0.9
			wtarget.y = _cat_ground_offset
			_enter_cat_state(CAT_STATE_TROT if _cat_animation_map.get("trot", "") != "" else CAT_STATE_WALK)
			_cat_forced_arrival_state = CAT_STATE_DRINK
			_configure_cat_path(_clamp_point_to_walk_bounds(wtarget), 0.75)
		return

	# For all other states walk near the object
	var obj_node: Node3D = chosen.node
	var target := to_local(obj_node.global_position)
	var d := target - _cat_pivot.position
	d.y = 0.0
	if d.length() > 0.001:
		target -= d.normalized() * 1.1
	target.y = _cat_ground_offset
	target = _clamp_point_to_walk_bounds(target)

	_enter_cat_state(CAT_STATE_TROT if _cat_animation_map.get("trot", "") != "" else CAT_STATE_WALK)
	_cat_forced_arrival_state = state
	_configure_cat_path(target, 0.75)


func _on_action_selected(action_name: String) -> void:
	if _action_active or not ACTIONS.has(action_name):
		return
	if action_name == "feed" and not _prepare_feed_from_bowl():
		if _hud != null:
			_hud.show_shop_message("Place a bowl first")
		return
	if action_name == "drink" and not _prepare_drink_from_bowl():
		if _hud != null:
			_hud.show_shop_message("Place a water bowl first")
		return
	var action: Dictionary = ACTIONS[action_name]
	_action_active      = true
	_action_name        = action_name
	_action_timer       = 0.0
	_action_duration    = float(action["duration"])
	_action_stat        = action["stat"]
	_action_stat_gain   = float(action["gain"])
	_action_coin_reward = int(action["coins"])
	_action_xp_reward   = int(action["xp"])
	var cat_state: String = action["cat_state"]
	if action_name == "feed" or action_name == "drink":
		_cat_forced_arrival_state = cat_state
	else:
		_enter_cat_state(cat_state)
	if _hud != null:
		_hud.show_action_progress(action_name)


func _apply_build_mode_enabled(enabled: bool) -> void:
	if not enabled and _reposition_source_entry_index >= 0:
		var ri := _reposition_source_entry_index
		if ri >= 0 and ri < _placed_furniture_entries.size():
			var rn: Node3D = _placed_furniture_entries[ri].get("node") as Node3D
			if rn != null and is_instance_valid(rn):
				rn.visible = true
		_reposition_source_entry_index = -1
		_reposition_bowl_snapshot.clear()
	build_mode_enabled = enabled
	if not enabled:
		_pick_placement_after_shop_active = false
		if _hud != null:
			_hud.set_pick_placement_bar_visible(false)
	if _build_preview_root != null:
		_build_preview_root.visible = enabled and _build_hover_cell_valid
	if _hud != null:
		_hud.sync_build_tools_visible(enabled)


func _on_pick_placement_confirm_pressed() -> void:
	if not _pick_placement_after_shop_active:
		return
	if _build_furniture_catalog.is_empty() or not _build_hover_cell_valid or _build_hover_occupied:
		if _hud != null:
			_hud.show_shop_message("Can't place here")
		return
	_place_build_item()
	if _hud != null:
		_hud.show_shop_message("Placed")
	_apply_build_mode_enabled(false)
	_save_game_data()


func _on_pick_placement_cancel_pressed() -> void:
	if not _pick_placement_after_shop_active:
		return
	_apply_build_mode_enabled(false)
	if _hud != null:
		_hud.show_shop_message("Placement cancelled — use B to place later")


func _on_build_rotate() -> void:
	if _build_furniture_catalog.is_empty():
		return
	_build_hover_rotation_index = (_build_hover_rotation_index + 1) % 4
	_clamp_build_hover_to_valid_fit(_reposition_source_entry_index)
	_refresh_build_preview_state()


func _on_build_item_selected(index: int) -> void:
	if _build_furniture_catalog.is_empty():
		return
	current_furniture_index = clampi(index, 0, _build_furniture_catalog.size() - 1)
	_rebuild_build_preview_content()
	_refresh_build_preview_state()
	if _hud != null:
		_hud.update_build_item(_current_build_item_name())
		_hud.update_inventory(_build_furniture_catalog, current_furniture_index)
		_hud.update_build_scale(_current_item_scale())


func _on_build_scale_decrease() -> void:
	_adjust_current_item_scale(-0.1)


func _on_build_scale_increase() -> void:
	_adjust_current_item_scale(0.1)


func _on_build_delete_pressed() -> void:
	if not build_mode_enabled or not _build_hover_cell_valid:
		return
	_request_remove_furniture_at_point(_build_hover_cell)


func _on_delete_confirmed() -> void:
	if _pending_delete_cell_valid:
		if _remove_placed_furniture_at_point(_pending_delete_cell) and _hud != null:
			_hud.show_shop_message("Removed")
		_pending_delete_cell_valid = false
		return
	_remove_furniture_at_current_hover()


func _on_furniture_context_move() -> void:
	var i := _furniture_context_entry_index
	if i < 0:
		return
	_end_furniture_context()
	_begin_furniture_reposition(i)


func _on_furniture_context_rotate() -> void:
	var i := _furniture_context_entry_index
	if i < 0:
		return
	var ok := _rotate_placed_furniture_entry_at_index(i)
	if ok:
		_save_game_data()
		if i < _placed_furniture_entries.size():
			var n: Node3D = _placed_furniture_entries[i].get("node") as Node3D
			if n != null and is_instance_valid(n):
				_furniture_context_base_y = n.position.y
	if _hud != null:
		_hud.show_furniture_context_menu()


func _on_furniture_context_delete() -> void:
	if _furniture_context_entry_index < 0:
		return
	var entry: Dictionary = _placed_furniture_entries[_furniture_context_entry_index]
	var sc = entry.get("cell", Vector3.ZERO)
	if sc is Vector3:
		_pending_delete_cell = _snap_world_point_to_grid(sc)
		_pending_delete_cell_valid = true
	_end_furniture_context()
	if _hud != null:
		_hud.show_delete_confirmation()


func _on_furniture_context_cancel() -> void:
	_end_furniture_context()


func _prepare_feed_from_bowl() -> bool:
	var entry := _find_nearest_bowl_with_food()
	if entry.is_empty():
		if not _fill_nearest_bowl_with_food(BOWL_CONTENT_KIBBLE):
			return false
		entry = _find_nearest_bowl_with_food()
		if entry.is_empty():
			return false
	var cell := Vector3.ZERO
	var saved_cell = entry.get("cell", Vector3.ZERO)
	if saved_cell is Vector3:
		cell = saved_cell
	var coords := _world_to_grid_coords(cell)
	_active_feed_bowl_cell = _grid_cell_key(coords.x, coords.y)
	_active_feed_start_amount = float(_bowl_food_amounts.get(_active_feed_bowl_cell, 1.0))
	var node := entry.get("node") as Node3D
	var target := cell
	if node != null:
		target = to_local(node.global_position)
		var approach_delta := target - _cat_pivot.position
		approach_delta.y = 0.0
		if approach_delta.length() > 0.001:
			target -= approach_delta.normalized() * 0.9
	target.y = _cat_ground_offset
	_enter_cat_state(CAT_STATE_TROT if _cat_animation_map.get("trot", "") != "" else CAT_STATE_WALK)
	_cat_forced_arrival_state = CAT_STATE_EAT
	_configure_cat_path(_clamp_point_to_walk_bounds(target), 0.75)
	return true


func _prepare_drink_from_bowl() -> bool:
	var entry := _find_nearest_water_bowl_with_water()
	if entry.is_empty():
		return false
	var cell := Vector3.ZERO
	var saved_cell = entry.get("cell", Vector3.ZERO)
	if saved_cell is Vector3:
		cell = saved_cell
	var coords := _world_to_grid_coords(cell)
	_active_feed_bowl_cell = _grid_cell_key(coords.x, coords.y)
	_active_feed_start_amount = float(_bowl_food_amounts.get(_active_feed_bowl_cell, 1.0))
	var node := entry.get("node") as Node3D
	var target := cell
	if node != null:
		target = to_local(node.global_position)
		var approach_delta := target - _cat_pivot.position
		approach_delta.y = 0.0
		if approach_delta.length() > 0.001:
			target -= approach_delta.normalized() * 0.9
	target.y = _cat_ground_offset
	_enter_cat_state(CAT_STATE_TROT if _cat_animation_map.get("trot", "") != "" else CAT_STATE_WALK)
	_cat_forced_arrival_state = CAT_STATE_DRINK
	_configure_cat_path(_clamp_point_to_walk_bounds(target), 0.75)
	return true


func _find_nearest_bowl_with_food() -> Dictionary:
	var best_entry: Dictionary = {}
	var best_distance := INF
	for entry in _placed_furniture_entries:
		if not _is_food_bowl_entry(entry):
			continue
		var cell := Vector3.ZERO
		var saved_cell = entry.get("cell", Vector3.ZERO)
		if saved_cell is Vector3:
			cell = saved_cell
		var coords := _world_to_grid_coords(cell)
		var cell_key := _grid_cell_key(coords.x, coords.y)
		var ctype := str(_bowl_food_types.get(cell_key, BOWL_CONTENT_KIBBLE))
		if ctype == BOWL_CONTENT_WATER:
			continue
		var amount: float = float(_bowl_food_amounts.get(cell_key, 1.0 if _fed_bowl_cells.has(cell_key) else 0.0))
		if amount <= 0.01:
			continue
		var node := entry.get("node") as Node3D
		if node == null:
			continue
		var distance := node.global_position.distance_to(_cat_pivot.global_position)
		if distance < best_distance:
			best_distance = distance
			best_entry = entry
	return best_entry


func _consume_active_bowl_food(progress: float) -> void:
	var amount: float = maxf(_active_feed_start_amount * (1.0 - progress), 0.0)
	_bowl_food_amounts[_active_feed_bowl_cell] = amount
	var bowl_node := _find_bowl_node_by_cell_key(_active_feed_bowl_cell)
	if bowl_node != null:
		_set_bowl_food_amount(bowl_node, amount)
	if amount <= 0.001:
		_fed_bowl_cells.erase(_active_feed_bowl_cell)
		_bowl_food_types.erase(_active_feed_bowl_cell)


func _find_nearest_water_bowl_with_water() -> Dictionary:
	var best_entry: Dictionary = {}
	var best_distance := INF
	for entry in _placed_furniture_entries:
		if not _is_water_bowl_entry(entry):
			continue
		var cell := Vector3.ZERO
		var saved_cell = entry.get("cell", Vector3.ZERO)
		if saved_cell is Vector3:
			cell = saved_cell
		var coords := _world_to_grid_coords(cell)
		var cell_key := _grid_cell_key(coords.x, coords.y)
		var amount: float = float(_bowl_food_amounts.get(cell_key, 1.0 if _fed_bowl_cells.has(cell_key) else 0.0))
		if amount <= 0.01:
			continue
		var node := entry.get("node") as Node3D
		if node == null:
			continue
		var distance := node.global_position.distance_to(_cat_pivot.global_position)
		if distance < best_distance:
			best_distance = distance
			best_entry = entry
	return best_entry


func _find_bowl_node_by_cell_key(cell_key: String) -> Node3D:
	for entry in _placed_furniture_entries:
		if not _is_any_bowl_entry(entry):
			continue
		var cell := Vector3.ZERO
		var saved_cell = entry.get("cell", Vector3.ZERO)
		if saved_cell is Vector3:
			cell = saved_cell
		var coords := _world_to_grid_coords(cell)
		if _grid_cell_key(coords.x, coords.y) == cell_key:
			return entry.get("node") as Node3D
	return null


func _current_item_scale() -> float:
	if _build_furniture_catalog.is_empty():
		return 1.0
	var def := _current_furniture_definition()
	var item_id: String = str(def.get("id", def.get("name", "")))
	return float(_item_scales.get(item_id, def.get("visual_scale", 1.0)))


func _adjust_current_item_scale(delta: float) -> void:
	if _build_furniture_catalog.is_empty():
		return
	var def := _current_furniture_definition()
	var item_id: String = str(def.get("id", def.get("name", "")))
	var cur := float(_item_scales.get(item_id, def.get("visual_scale", 1.0)))
	var new_val := clampf(snappedf(cur + delta, 0.1), 0.1, 5.0)
	_item_scales[item_id] = new_val
	_build_furniture_catalog[current_furniture_index]["visual_scale"] = new_val
	_rebuild_build_preview_content()
	_refresh_build_preview_state()
	if _hud != null:
		_hud.update_build_scale(new_val)
	_save_game_data()


func _apply_saved_scales() -> void:
	for i in range(_build_furniture_catalog.size()):
		var item_id: String = str(_build_furniture_catalog[i].get(
			"id", _build_furniture_catalog[i].get("name", "")))
		if _item_scales.has(item_id):
			_build_furniture_catalog[i]["visual_scale"] = float(_item_scales[item_id])


func _current_build_item_name() -> String:
	if _build_furniture_catalog.is_empty():
		return "No items"
	return str(_current_furniture_definition().get("name", "Item"))


func _on_shop_item_buy_requested(item_id: String) -> void:
	var item := _get_shop_item(item_id)
	if item.is_empty():
		return
	if _owns_shop_item(item_id):
		if _is_consumable_shop_item(item_id):
			return
		_begin_shop_furniture_placement(
			item_id,
			"Place %s — choose a spot" % item.get("name", "item"))
		return
	var price: int = int(item.get("price", 0))
	if not isDevMode and _coins < price:
		if _hud != null:
			_hud.show_shop_message("Not enough CatCoin")
		return
	if not isDevMode:
		_coins -= price
	_owned_shop_item_ids.append(item_id)
	_rebuild_owned_furniture_catalog()
	if _hud != null:
		_hud.update_economy(_coins, _xp, _level)
		_hud.update_shop(_shop_catalog, _owned_shop_item_ids, _coins, isDevMode)
		_hud.update_build_item(_current_build_item_name())
		_hud.update_inventory(_build_furniture_catalog, current_furniture_index)
		if _is_consumable_shop_item(item_id):
			_hud.show_shop_message("Purchased: %s" % item.get("name", "item"))
		else:
			_begin_shop_furniture_placement(
				item_id,
				"Purchased: %s — choose a spot" % item.get("name", "item"))
	_save_game_data()
	if item_id == "cat_food_can" or item_id == "fish":
		_on_shop_item_used(item_id)


func _on_shop_item_used(item_id: String) -> void:
	if item_id == "cat_food_can" or item_id == "fish":
		var content_type := BOWL_CONTENT_FISH if item_id == "fish" else BOWL_CONTENT_KIBBLE
		if _fill_nearest_bowl_with_food(content_type):
			if _hud != null:
				_hud.show_shop_message("Bowl filled")
			_save_game_data()
		elif _hud != null:
			_hud.show_shop_message("Place a bowl first")


func _on_continue_game_requested() -> void:
	pass


func _on_new_game_requested() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	_reset_game_data()
	_save_game_data()


func _reset_game_data() -> void:
	_pet_hunger = 75.0
	_pet_happiness = 75.0
	_pet_energy = 75.0
	_pet_cleanliness = 75.0
	_coins = 50
	_xp = 0
	_level = 1
	_action_active = false
	_action_name = ""
	_action_timer = 0.0
	_owned_shop_item_ids.clear()
	_build_furniture_catalog = _discover_furniture_catalog()
	current_furniture_index = 0
	_active_feed_bowl_cell = ""
	_bowl_food_amounts.clear()
	_bowl_food_types.clear()
	for child in _placed_furniture_root.get_children():
		child.queue_free()
	_placed_furniture_entries.clear()
	_fed_bowl_cells.clear()
	_placed_furniture_restored = false
	if _mess_root != null:
		for child in _mess_root.get_children():
			child.queue_free()
	_mess_entries.clear()
	_refresh_furniture_collider_debug()
	_refresh_cat_perch_points()
	_rebuild_build_preview_content()
	_refresh_build_preview_state()
	if _hud != null:
		_hud.hide_action_progress()
		_hud.hide_action_menu()
		_hud.update_stats(_pet_hunger, _pet_happiness, _pet_energy, _pet_cleanliness)
		_hud.update_economy(_coins, _xp, _level)
		_hud.update_shop(_shop_catalog, _owned_shop_item_ids, _coins, isDevMode)
		_hud.update_build_item(_current_build_item_name())
		_hud.update_inventory(_build_furniture_catalog, current_furniture_index)
		_hud.update_build_scale(_current_item_scale())


func _get_shop_item(item_id: String) -> Dictionary:
	for item in _shop_catalog:
		if item.get("id", "") == item_id:
			return item
	return {}


func _rebuild_owned_furniture_catalog() -> void:
	_build_furniture_catalog = _discover_furniture_catalog()
	_apply_saved_scales()
	if _build_furniture_catalog.is_empty():
		current_furniture_index = 0
	else:
		current_furniture_index = clampi(
			current_furniture_index, 0, _build_furniture_catalog.size() - 1)
	_rebuild_build_preview_content()
	_refresh_build_preview_state()
	if _hud != null:
		_hud.update_inventory(_build_furniture_catalog, current_furniture_index)
		_hud.update_build_scale(_current_item_scale())


func _save_game_data() -> void:
	var data := {
		"hunger":      _pet_hunger,
		"happiness":   _pet_happiness,
		"energy":      _pet_energy,
		"cleanliness": _pet_cleanliness,
		"coins":       _coins,
		"xp":          _xp,
		"level":       _level,
		"owned_shop_item_ids": _owned_shop_item_ids,
		"placed_furniture": _serialize_placed_furniture(),
		"messes": _serialize_messes(),
		"item_scales": _item_scales,
		"fed_bowl_cells": _fed_bowl_cells,
		"bowl_food_amounts": _bowl_food_amounts,
		"bowl_food_types": _bowl_food_types,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))
		file.close()


func _load_game_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return
	_pet_hunger      = float(parsed.get("hunger",      75.0))
	_pet_happiness   = float(parsed.get("happiness",   75.0))
	_pet_energy      = float(parsed.get("energy",      75.0))
	_pet_cleanliness = float(parsed.get("cleanliness", 75.0))
	_coins = int(parsed.get("coins", 50))
	_xp    = int(parsed.get("xp",    0))
	_level = int(parsed.get("level", 1))
	_owned_shop_item_ids.clear()
	var owned = parsed.get("owned_shop_item_ids", [])
	if owned is Array:
		for item_id in owned:
			_owned_shop_item_ids.append(str(item_id))
	var scales = parsed.get("item_scales", {})
	if scales is Dictionary:
		for k in scales:
			_item_scales[str(k)] = float(scales[k])
	var placed = parsed.get("placed_furniture", [])
	if placed is Array:
		call_deferred("_restore_placed_furniture", placed)
	_fed_bowl_cells.clear()
	var fed_bowls = parsed.get("fed_bowl_cells", [])
	if fed_bowls is Array:
		for cell_key in fed_bowls:
			_fed_bowl_cells.append(str(cell_key))
	_bowl_food_amounts.clear()
	var bowl_amounts = parsed.get("bowl_food_amounts", {})
	if bowl_amounts is Dictionary:
		for cell_key in bowl_amounts:
			_bowl_food_amounts[str(cell_key)] = clampf(float(bowl_amounts[cell_key]), 0.0, 1.0)
	_bowl_food_types.clear()
	var bowl_types = parsed.get("bowl_food_types", {})
	if bowl_types is Dictionary:
		for cell_key in bowl_types:
			_bowl_food_types[str(cell_key)] = str(bowl_types[cell_key])
	for cell_key in _fed_bowl_cells:
		if not _bowl_food_amounts.has(cell_key):
			_bowl_food_amounts[cell_key] = 1.0
		if not _bowl_food_types.has(cell_key):
			_bowl_food_types[cell_key] = BOWL_CONTENT_KIBBLE
	var messes = parsed.get("messes", [])
	if messes is Array:
		call_deferred("_restore_messes", messes)


func _serialize_placed_furniture() -> Array[Dictionary]:
	var saved: Array[Dictionary] = []
	for entry in _placed_furniture_entries:
		var cell := Vector3.ZERO
		var saved_cell = entry.get("cell", Vector3.ZERO)
		if saved_cell is Vector3:
			cell = saved_cell
		saved.append({
			"path": entry.get("path", ""),
			"cell_x": cell.x,
			"cell_y": cell.y,
			"cell_z": cell.z,
			"rotation_index": int(entry.get("rotation_index", 0))
		})
	return saved


func _serialize_messes() -> Array[Dictionary]:
	var saved: Array[Dictionary] = []
	for entry in _mess_entries:
		var mess_position := Vector3.ZERO
		var saved_position = entry.get("position", Vector3.ZERO)
		if saved_position is Vector3:
			mess_position = saved_position
		saved.append({
			"type": entry.get("type", MESS_TYPE_PEE),
			"position_x": mess_position.x,
			"position_y": mess_position.y,
			"position_z": mess_position.z,
			"rotation_y": float(entry.get("rotation_y", 0.0))
		})
	return saved


func _restore_placed_furniture(saved_items: Array) -> void:
	if _placed_furniture_root == null:
		return
	if _placed_furniture_restored or not _placed_furniture_entries.is_empty():
		return
	_furniture_collider_debug_refresh_suspended = true
	for child in _placed_furniture_root.get_children():
		child.queue_free()
	_placed_furniture_entries.clear()
	for saved in saved_items:
		if not (saved is Dictionary):
			continue
		var path: String = str(saved.get("path", ""))
		var definition := _furnishing_definition_for_path_with_current_settings(path)
		if definition.is_empty():
			continue
		var cell := Vector3(
			float(saved.get("cell_x", 0.0)),
			float(saved.get("cell_y", _room_walk_bounds.position.y)),
			float(saved.get("cell_z", 0.0))
		)
		var rotation_index: int = int(saved.get("rotation_index", 0))
		var size_cells: Vector2i = definition.get("size_cells", Vector2i(1, 1))
		var occupied_cells := _compute_build_cells(cell, size_cells, rotation_index)
		if _is_build_cells_available(occupied_cells):
			_create_placed_furniture(definition, cell, rotation_index, occupied_cells)
	_furniture_collider_debug_refresh_suspended = false
	_placed_furniture_restored = true
	_refresh_build_preview_state()
	_refresh_furniture_collider_debug()
	_refresh_cat_perch_points()


func _restore_messes(saved_items: Array) -> void:
	if _mess_root == null:
		return
	for child in _mess_root.get_children():
		child.queue_free()
	_mess_entries.clear()
	for saved in saved_items:
		if not (saved is Dictionary):
			continue
		var mess_type: String = str(saved.get("type", MESS_TYPE_PEE))
		var mess_position := Vector3(
			float(saved.get("position_x", 0.0)),
			float(saved.get("position_y", _room_walk_bounds.position.y + BUILD_GRID_HEIGHT + 0.01)),
			float(saved.get("position_z", 0.0))
		)
		var rotation_y: float = float(saved.get("rotation_y", 0.0))
		_create_mess(mess_type, mess_position, rotation_y, true)


func _find_furniture_definition_by_path(path: String) -> Dictionary:
	for definition in _build_furniture_catalog:
		if definition.get("path", "") == path:
			return definition
	for item in _shop_catalog:
		if item.get("path", "") == path:
			return item
	return {}


## Полное определение с актуальным object_3d_settings.json и сохранённым item_scales (для загрузки сейва).
func _furnishing_definition_for_path_with_current_settings(path: String) -> Dictionary:
	if path == "":
		return {}
	var base := _find_furniture_definition_by_path(path)
	var visual := 1.0
	var item_id := ""
	for item in _shop_catalog:
		if str(item.get("path", "")) == path:
			item_id = str(item.get("id", ""))
			visual = float(item.get("visual_scale", 1.0))
			break
	if not base.is_empty():
		visual = float(base.get("visual_scale", visual))
	if item_id != "" and _item_scales.has(item_id):
		visual = float(_item_scales[item_id])
	var fresh := _create_furniture_definition(path, visual)
	if fresh.is_empty():
		if base.is_empty():
			return {}
		return base.duplicate(true)
	if not base.is_empty():
		for meta_key in ["id", "name", "category", "price"]:
			if base.has(meta_key):
				fresh[meta_key] = base[meta_key]
	if str(fresh.get("id", "")) == "" and item_id != "":
		fresh["id"] = item_id
	return fresh
