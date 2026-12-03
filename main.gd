extends Node3D
# STREET RUSH 3D - Godot 4.3, code-driven

const SAVE_PATH := "user://streetrush.cfg"
# Design system tokens (Blueprint 2026-11-30): deep navy / panel navy / electric blue / racing gold / white / red(warning only)
const C_BG := Color(0.027, 0.063, 0.122)
const C_PANEL := Color(0.055, 0.114, 0.192)
const C_BLUE := Color(0.086, 0.651, 1.0)
const C_GOLD := Color(1.0, 0.72, 0.08)
const C_WHITE := Color(0.949, 0.969, 1.0)
const C_RED := Color(0.937, 0.298, 0.337)
const C_MUT := Color(0.62, 0.70, 0.82)
const C_GREEN := Color(0.16, 0.78, 0.42)
const CAR_NAMES := ["Sports Car", "Muscle Sedan", "Carbon Super Racer", "Luxury GT", "Monster Off-Roader", "Limousine"] # bikes removed for now (user 2026-11-30); models kept on disk, re-add entries to restore
const CAR_PRICE := [0, 2000, 5000, 8000, 12000, 0]
const CAR_TOP := [46.0, 48.0, 58.0, 61.0, 52.0, 56.0] # m/s ~ 165..220 km/h
const CAR_COLORS := [Color(0.88,0.11,0.18), Color(0.15,0.39,0.92), Color(0.98,0.85,0.08), Color(0.05,0.05,0.08), Color(0.55,0.57,0.60), Color(0.10,0.45,0.22)]
const CAR_PAINTS := [
    [Color(0.88,0.11,0.18), Color(0.15,0.39,0.92), Color(0.98,0.85,0.08)],
    [Color(0.08,0.30,0.88), Color(0.14,0.14,0.17), Color(0.95,0.45,0.05)],
    [Color(0.98,0.85,0.08), Color(0.49,0.23,0.93), Color(0.15,0.39,0.92)],
    [Color(0.14,0.14,0.17), Color(0.95,0.95,0.96), Color(0.07,0.45,0.20)],
    [Color(0.16,0.17,0.19), Color(0.95,0.45,0.05), Color(0.88,0.11,0.18)],
    [Color(0.07,0.35,0.18), Color(0.88,0.11,0.18), Color(0.15,0.39,0.92)],
]
const CAR_PAINT_NAMES := [
    ["Racing Red", "Electric Blue", "Neon Yellow"],
    ["Electric Blue", "Black", "Orange"],
    ["Neon Yellow", "Purple", "Electric Blue"],
    ["Black", "Pearl White", "Green"],
    ["Dark Grey", "Orange", "Racing Red"],
    ["Two-Tone", "Two-Tone", "Two-Tone"],
]
const MAP_NAMES := ["City", "Mountain", "Desert", "Night City", "Village"]
const MAP_DIFF := ["Medium","Hard","Easy","Hard","Easy"]
const MAP_REWARD := [1.0, 1.3, 1.1, 1.5, 1.0]
const MAP_DENS := [26.0, 20.0, 30.0, 22.0, 30.0]
const SKY_TOP := [Color(0.10,0.36,0.78), Color(0.15,0.25,0.42), Color(0.20,0.35,0.60), Color(0.01,0.02,0.10), Color(0.16,0.32,0.52)]
const SKY_HOR := [Color(0.36,0.53,0.80), Color(0.52,0.60,0.72), Color(0.90,0.60,0.32), Color(0.10,0.10,0.35), Color(0.45,0.65,0.45)]
const GROUND_C := [Color(0.26,0.25,0.24), Color(0.30,0.33,0.29), Color(0.78,0.58,0.32), Color(0.06,0.09,0.17), Color(0.24,0.52,0.24)]
const MISS_TXT := ["Drive 5 km (total)","Collect 100 coins (total)","Reach 200 km/h","10 near-miss (total)","Nitro 10 sec (total)","Survive 90 sec (1 race)"]
const WK_TXT := ["Drive 25 km this week", "60 near-miss this week", "Collect 400 coins this week", "Nitro 120 sec this week", "Survive 90 sec x3 this week"]
const WK_TGT := [25000.0, 60.0, 400.0, 120.0, 3.0]
const WK_RWD := [600, 700, 500, 600, 800]
const WK_BONUS := 1500
const MISS_TGT := [5000, 100, 200, 10, 10, 90]
const MISS_RWD := [500, 800, 2000, 1000, 600, 1200]
const SEG_LEN := 20.0
const SEG_COUNT := 9

var state := "menu"
var flow_mode := false
var player_hl := 2.18
var player_phw := 1.04
var horn_cd := 0.0
var font_display: Font
var font_game: Font
var font_num: Font
var VW := 1280.0
var res_target := 0
var res_shown := 0.0
var race_live := false
var bank := 500
var high := 0
var sel_car := 0
var owned := [true, false, false, false, false, false, false]
var paint_idx := 0
var upg := [0, 0, 0, 0]
var sel_map := 0
var claimed := [false, false, false, false, false, false]
var tot_dist := 0.0
var tot_coins := 0
var tot_nearmiss := 0
var tot_nitro := 0.0
var best_speed := 0
var best_survive := 0.0
var last_daily := ""
var daily_date := ""
var day_dist := 0.0
var day_coins := 0
var day_nm := 0
var dt_claimed := [false, false, false]
var map_best := [0, 0, 0, 0, 0]
var map_best_hit := false
var shield_used := false
var surv_flag := false
var week_id := -1
var wk_dist := 0.0
var wk_coins := 0
var wk_nm := 0
var wk_nitro := 0.0
var wk_surv := 0
var wk_claimed := [false, false, false, false, false]
var wk_bonus := false
const DT_TXT := ["Drive 2 km today", "Collect 40 coins today", "Do 5 near-miss today"]
const DT_TGT := [2000.0, 40.0, 5.0]
const DT_RWD := [300, 400, 500]
const NM_CLEAR_MIN := 0.05
const NM_CLEAR_MAX := 0.90
const COIN_PICKUP_VALUE := 1
const COIN_SCORE := 50
const BANK_PER_PICKUP := 3
const SHOW_OFF := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var opt_music := true
var opt_sfx := true
var opt_vib := true
var opt_gfx := 0
var opt_tilt := false
var opt_review := true
var music_vol := 80
var sfx_vol := 80
var races_played := 0
var last_claim_unix := 0
var max_seen_unix := 0
var last_back_ms := 0
var exit_toast_t := 0.0
var resume_hint_t := 0.0
var fps_t := 0.0
var aabb_cache := {}
var tilt_steer := 0.0
var tilt_center := 0.0
var tilt_test := -999.0
var hist: Array = []
var hist_t := 0.0
var traffic_uid := 0
var review_t := 0.0
var review_impact_uid := -1
var review_nodes := {}
var review_ghosts: Array = []
var review_active := false

var speed := 0.0
var dist := 0.0
var coins := 0
var score := 0
var near_miss := 0
var race_time := 0.0
var max_spd := 0.0
var nitro := 100.0
var nitro_lock := false
var nitro_on := false
var nitro_used := 0.0
var player_x := 0.0
var steer := 0.0
var gas_held := false
var brake_held := false
var cam_shake := 0.0

var rng := RandomNumberGenerator.new()
var world_env: WorldEnvironment
var sky_proc_res: Sky
var sky_pano_res: Sky
var sky_pano_night_res: Sky
var sky_pano_mtn_res: Sky
var sky_pano_desert_res: Sky
var sky_pano_village_res: Sky
var sand_tex: Texture2D
var grass_tex: Texture2D
var pine_mat_ref: Material
var road_mat_ref: StandardMaterial3D
var sea_mats: Array = []
var palm_nodes: Array = []
var sun: DirectionalLight3D
var camera: Camera3D
var player: Node3D
var flames: Array = []
var au := {}
var engine_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var wheel_nodes: Array = []
var wheel_angle := 0.0
var atlas_cache: Dictionary = {}
var rock_tex: ImageTexture
var sparks: CPUParticles3D
var streaks: CPUParticles3D
var asphalt_tex: Texture2D
var nm_pop_t := 0.0
var next_mile := 500.0
var countdown := 0.0
var count_stage := -1
var best_dist := 0.0
var best_flag := false
var smoke: CPUParticles3D
var headlight_nodes: Array = []
var neon_a: Material
var neon_b: Material
var show_car := 0
var platform: MeshInstance3D
var plat_ring: MeshInstance3D
var spot: SpotLight3D
var preview_environment: Environment
var preview_shadow: MeshInstance3D
var preview_key: DirectionalLight3D
var preview_fill: DirectionalLight3D
var nm_points := 0
var nm_combo := 0
var nm_best := 0
var nm_combo_t := 0.0
var new_best := false
var prev_boost := false
var prev_speed := 0.0
var w_title: Label3D
var w_sub: Label3D
var w_tag: Label3D
var w_tap: Button
var player_mats := {}
var segments: Array = []
var traffic: Array = []
var coin_list: Array = []
var spawn_t := 0.0
var coin_t := 0.0
var menu_angle := 0.0
var manual_yaw := 0.0
var manual_pitch := 0.0
var drag_idle := 0.0
var orbit_touch := -1
var building_tex: Texture2D
var building_tex_night: Texture2D

var ui: CanvasLayer
var screens := {}
var hud: Dictionary = {}
var hud_controls := {}
var speed_segs: Array = []
var speed_seg_cols: Array = []
var active_touches := {}
var garage_car_holder: Node3D

func shot_hook() -> void:
    if OS.has_environment("SR_YAW"):
        manual_yaw = deg_to_rad(float(OS.get_environment("SR_YAW")))
        drag_idle = 99.0
    if OS.get_environment("SR_TILT") != "":
        opt_tilt = true
        tilt_test = float(OS.get_environment("SR_TILT"))
    var path := OS.get_environment("SR_SHOT")
    if path == "": return
    if OS.get_environment("SR_MAP") != "":
        sel_map = int(OS.get_environment("SR_MAP"))
        apply_map(sel_map)
    if OS.get_environment("SR_PAINT") != "":
        paint_idx = clampi(int(OS.get_environment("SR_PAINT")), 0, 2)
    if OS.get_environment("SR_SCREEN") != "":
        show_screen(OS.get_environment("SR_SCREEN"))
    if OS.get_environment("SR_CAR") != "":
        sel_car = clampi(int(OS.get_environment("SR_CAR")), 0, CAR_NAMES.size() - 1)
        refresh_player_model()
        show_screen("menu" if OS.get_environment("SR_MENU") != "" else "cars")
    if OS.get_environment("SR_FLY") != "":
        start_race()
        var holder := Node3D.new()
        add_child(holder)
        holder.position.z = -7.0
        var holder2 := Node3D.new()
        add_child(holder2)
        holder2.position.z = -26.0
        if sel_map == 1:
            add_stone_bridge(holder)
            add_tunnel(holder2)
        else:
            add_flyover(holder)
            add_gantry(holder2)
        await get_tree().create_timer(1.2).timeout
    if OS.get_environment("SR_TOUCH") != "":
        start_race()
        await get_tree().create_timer(0.5).timeout
        var ct := get_viewport().canvas_transform
        var specs := [["brake", 0], ["steer_l", 1], ["race", 2]]
        for spec in specs:
            var ev := InputEventScreenTouch.new()
            ev.index = spec[1]
            ev.pressed = true
            ev.position = ct * (hud_controls[spec[0]] as Button).get_global_rect().get_center()
            Input.parse_input_event(ev)
        await get_tree().create_timer(0.5).timeout
        print("TOUCHTEST all: brake_held=", brake_held, " steer=", steer, " gas_held=", gas_held, " nitro_on=", nitro_on)
        var ev2 := InputEventScreenTouch.new()
        ev2.index = 0
        ev2.pressed = false
        ev2.position = ct * (hud_controls["brake"] as Button).get_global_rect().get_center()
        Input.parse_input_event(ev2)
        await get_tree().create_timer(0.3).timeout
        print("TOUCHTEST brake released: brake_held=", brake_held, " steer=", steer, " gas_held=", gas_held)
    if OS.get_environment("SR_TRAFFIC") != "":
        start_race()
        var xs := [-3.6, -1.2, 1.2, 3.6]
        for i in range(TRAFFIC_MODELS.size()):
            var tc: Node3D
            if bool(TRAFFIC_MODELS[i].get("bike", false)):
                tc = instance_model(TRAFFIC_MODELS[i]["f"], 0.83)
                tc.rotation.y = -PI / 2
            else:
                tc = instance_model(TRAFFIC_MODELS[i]["f"], TRAFFIC_MODELS[i]["len"], float(TRAFFIC_MODELS[i].get("wid", -1.0)))
                tc.scale.y *= float(TRAFFIC_MODELS[i].get("hs", 1.0))
            tc.position = Vector3(xs[i % 4], 0, -12.0 - float(i / 4) * 9.0)
            add_child(tc)
        await get_tree().create_timer(1.5).timeout
    elif OS.get_environment("SR_REVIEW") != "":
        start_race()
        gas_held = true
        var wt := 0.0
        while state != "review" and state != "over" and wt < 60.0:
            await get_tree().process_frame
            wt += get_process_delta_time()
        print("REVIEWCHK state=", state, " hist=", hist.size())
        if hist.size() > 0:
            var ls: Array = hist[hist.size() - 1]
            var nz := 999.0
            for e in ls[3]:
                var ez: float = float(e[3])
                if ez < 0.0: nz = minf(nz, absf(ez))
            print("REVIEWCHK lastgap_z=", nz)
        var snapped := false
        var wt2 := 0.0
        while state == "review" and wt2 < 30.0:
            await get_tree().process_frame
            wt2 += get_process_delta_time()
            if not snapped and hist.size() >= 2:
                var spn: float = float(hist.size() - 1) * 0.05
                if review_t * 0.5 >= spn * 0.95:
                    snapped = true
                    await RenderingServer.frame_post_draw
                    var im2 := get_viewport().get_texture().get_image()
                    im2.save_png(path.replace(".png", "_end.png"))
                    print("REVIEWCHK snapped_end")
        print("REVIEWCHK2 state=", state, " snapped=", snapped)
    elif OS.get_environment("SR_CYCLE") != "":
        start_race()
        gas_held = true
        var waited := 0.0
        while state != "over" and waited < 90.0:
            await get_tree().process_frame
            waited += get_process_delta_time()
        print("CYCLE crash: state=", state, " dist=", int(dist), " top_kmh=", int(max_spd * 3.6))
        start_race()
        gas_held = true
        await get_tree().create_timer(4.0).timeout
        print("CYCLE retry: state=", state, " dist=", int(dist), " speed_kmh=", int(speed * 3.6))
    elif OS.get_environment("SR_RACE") != "":
        start_race()
        gas_held = true
        if OS.get_environment("SR_NITRO") != "":
            active_touches[8] = "race"
            active_touches[9] = "nitro"
            sync_touch_flags()
            nitro = 100.0
        await get_tree().create_timer(4.5).timeout
        player_x = 3.6
        await get_tree().create_timer(2.5).timeout
    else:
        await get_tree().create_timer(2.5).timeout
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    get_tree().quit()

func _ready() -> void:
    get_tree().auto_accept_quit = false
    VW = clampf(get_viewport().get_visible_rect().size.x, 1280.0, 2400.0)
    rng.randomize()
    load_game()
    building_tex = make_building_texture(false)
    building_tex_night = make_building_texture(true)
    build_world()
    build_player()
    build_ui()
    build_audio()
    apply_map(sel_map)
    set_car_paint()
    show_screen("welcome")
    apply_gfx()
    shot_hook()

func make_building_texture(night: bool) -> Texture2D:
    var img := Image.create(64, 128, false, Image.FORMAT_RGB8)
    img.fill(Color(0.045, 0.055, 0.10) if not night else Color(0.02, 0.025, 0.06))
    var lit := Color(1.0, 0.85, 0.45) if not night else Color(0.55, 0.95, 1.0)
    for y in range(6):
        for x in range(4):
            if rng.randf() < 0.55:
                img.fill_rect(Rect2i(6 + x * 15, 8 + y * 20, 8, 11), lit)
            else:
                img.fill_rect(Rect2i(6 + x * 15, 8 + y * 20, 8, 11), Color(0.07, 0.08, 0.13))
    return ImageTexture.create_from_image(img)

func mat(color: Color, metallic := 0.0, rough := 0.6, emission := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = rough
    if emission > 0.0:
        m.emission_enabled = true
        m.emission = color
        m.emission_energy_multiplier = emission
    return m


func mat_tex(path: String, tint := Color(1, 1, 1), rough := 0.9, uv := Vector3(1, 1, 1), emission := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    var t: Texture2D = load(path)
    m.albedo_texture = t
    m.albedo_color = tint
    m.roughness = rough
    m.uv1_scale = uv
    if emission > 0.0:
        m.emission_enabled = true
        m.emission = Color(1.0, 0.62, 0.30)
        m.emission_texture = t
        m.emission_energy_multiplier = emission
    return m

func box(parent: Node, size: Vector3, pos: Vector3, material: Material, name := "b") -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mi.mesh = bm
    mi.position = pos
    if material: mi.material_override = material
    mi.name = name
    parent.add_child(mi)
    return mi

func cyl(parent: Node, radius: float, height: float, pos: Vector3, material: Material, rotz := 0.0) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var cm := CylinderMesh.new()
    cm.top_radius = radius
    cm.bottom_radius = radius
    cm.height = height
    mi.mesh = cm
    mi.position = pos
    mi.rotation.z = rotz
    if material: mi.material_override = material
    parent.add_child(mi)
    return mi

func build_world() -> void:
    var rimg := Image.create(128, 128, false, Image.FORMAT_RGB8)
    var rrng := RandomNumberGenerator.new()
    rrng.seed = 12345
    for ry in range(128):
        for rx in range(128):
            var v := rrng.randf_range(0.78, 1.0)
            rimg.set_pixel(rx, ry, Color(v, v, v))
    rock_tex = ImageTexture.create_from_image(rimg)
    world_env = WorldEnvironment.new()
    var env := Environment.new()
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = SKY_TOP[0]
    sky_mat.sky_horizon_color = SKY_HOR[0]
    sky_mat.ground_bottom_color = Color(0.05, 0.05, 0.10)
    sky_mat.ground_horizon_color = SKY_HOR[0]
    sky_mat.sun_angle_max = 6.0
    sky.sky_material = sky_mat
    sky_proc_res = sky
    var pano_mat := PanoramaSkyMaterial.new()
    pano_mat.panorama = load("res://textures/env/sky_day.jpg")
    sky_pano_res = Sky.new()
    sky_pano_res.sky_material = pano_mat
    var pano_night_mat := PanoramaSkyMaterial.new()
    pano_night_mat.panorama = load("res://textures/env/sky_night.jpg")
    sky_pano_night_res = Sky.new()
    sky_pano_night_res.sky_material = pano_night_mat
    var pano_mtn_mat := PanoramaSkyMaterial.new()
    pano_mtn_mat.panorama = load("res://textures/env/sky_mountain.jpg")
    sky_pano_mtn_res = Sky.new()
    sky_pano_mtn_res.sky_material = pano_mtn_mat
    grass_tex = load("res://textures/env/grass.jpg")
    var pano_desert_mat := PanoramaSkyMaterial.new()
    pano_desert_mat.panorama = load("res://textures/env/sky_desert.jpg")
    sky_pano_desert_res = Sky.new()
    sky_pano_desert_res.sky_material = pano_desert_mat
    sand_tex = load("res://textures/env/sand.jpg")
    var pano_village_mat := PanoramaSkyMaterial.new()
    pano_village_mat.panorama = load("res://textures/env/sky_village.jpg")
    sky_pano_village_res = Sky.new()
    sky_pano_village_res.sky_material = pano_village_mat
    pine_mat_ref = mat_tex("res://textures/env/needles.jpg", Color(0.72, 0.82, 0.72), 0.95)
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.ambient_light_energy = 0.38
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = SKY_HOR[0]
    env.fog_density = 0.007
    env.glow_enabled = true
    env.glow_intensity = 0.35
    env.glow_strength = 0.9
    env.glow_bloom = 0.08
    world_env.environment = env
    add_child(world_env)
    sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-28, -35, 0)
    sun.light_color = Color(1.0, 0.84, 0.68)
    sun.light_energy = 1.1
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 140.0
    sun.shadow_blur = 1.0
    add_child(sun)
    camera = Camera3D.new()
    camera.fov = 68.0
    add_child(camera)
    camera.current = true
    build_preview_lighting()
    platform = MeshInstance3D.new()
    var pm := CylinderMesh.new()
    pm.top_radius = 2.78
    pm.bottom_radius = 2.84
    pm.height = 0.12
    pm.radial_segments = 64
    platform.mesh = pm
    var pmat := StandardMaterial3D.new()
    pmat.albedo_color = Color(0.075, 0.080, 0.086)
    pmat.metallic = 0.0
    pmat.roughness = 0.82
    platform.material_override = pmat
    platform.position = Vector3(0, 0.06, 0)
    platform.visible = false
    add_child(platform)
    plat_ring = MeshInstance3D.new()
    var rm := CylinderMesh.new()
    rm.top_radius = 2.835
    rm.bottom_radius = 2.835
    rm.height = 0.014
    rm.radial_segments = 64
    plat_ring.mesh = rm
    var rmat := StandardMaterial3D.new()
    rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    rmat.albedo_color = Color(0.075, 0.40, 0.55)
    plat_ring.material_override = rmat
    plat_ring.position = Vector3(0, 0.03, 0)
    plat_ring.visible = false
    add_child(plat_ring)
    spot = SpotLight3D.new()
    spot.position = Vector3(5.5, 5.0, -5.0)
    spot.spot_range = 24.0
    spot.spot_angle = 34.0
    spot.light_energy = 1.35
    spot.light_color = Color(1.0, 0.97, 0.9)
    spot.shadow_enabled = false
    spot.visible = false
    add_child(spot)
    spot.look_at(Vector3.ZERO, Vector3.UP)
    neon_a = mat(Color(0.15, 0.85, 1.0), 0.0, 0.4, 2.2)
    neon_b = mat(Color(1.0, 0.25, 0.75), 0.0, 0.4, 2.2)
    var ground_mat := mat(GROUND_C[0], 0.0, 1.0)
    asphalt_tex = make_asphalt_texture()
    var road_mat := mat(Color(0.055, 0.055, 0.07), 0.0, 0.95)
    road_mat.albedo_texture = asphalt_tex
    road_mat_ref = road_mat
    for i in range(SEG_COUNT):
        var seg := Node3D.new()
        seg.position.z = -i * SEG_LEN
        add_child(seg)
        var road := box(seg, Vector3(9.6, 0.1, SEG_LEN), Vector3(0, -0.05, -SEG_LEN / 2 + 6.0), road_mat, "road")
        road.name = "road"
        box(seg, Vector3(240, 0.08, SEG_LEN), Vector3(0, -0.09, -SEG_LEN / 2 + 6.0), ground_mat, "ground")
        box(seg, Vector3(0.5, 0.16, SEG_LEN), Vector3(-5.05, 0.0, -SEG_LEN / 2 + 6.0), mat(Color(0.80, 0.80, 0.80), 0.0, 0.8), "edgeL")
        box(seg, Vector3(0.5, 0.16, SEG_LEN), Vector3(5.05, 0.0, -SEG_LEN / 2 + 6.0), mat(Color(0.80, 0.80, 0.80), 0.0, 0.8), "edgeR")
        for lane in range(3):
            var lx := -2.4 + lane * 2.4
            for d in range(2):
                box(seg, Vector3(0.18, 0.12, 2.2), Vector3(lx, 0.0, -3.0 - d * 10.0), mat(Color(0.95, 0.95, 0.95), 0.0, 0.7, 0.35), "dash")
        var sides := Node3D.new()
        sides.name = "sides"
        seg.add_child(sides)
        segments.append(seg)
    var gb := MeshInstance3D.new()
    var quad := QuadMesh.new()
    quad.size = Vector2(66, 66.0 * 9.0 / 16.0)
    gb.mesh = quad
    var gmat := StandardMaterial3D.new()
    gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    gmat.albedo_texture = preload("res://bg/garage_workshop.jpg")
    gmat.disable_fog = true
    gb.material_override = gmat
    gb.position = Vector3(-7, 1.3, 11.5)
    gb.rotation.y = 2.39
    gb.add_to_group("garage_bg")
    gb.visible = false
    add_child(gb)
    var sb2 := MeshInstance3D.new()
    var quad2 := QuadMesh.new()
    quad2.size = Vector2(58, 58.0 * 9.0 / 16.0)
    sb2.mesh = quad2
    var smat3 := StandardMaterial3D.new()
    smat3.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    smat3.albedo_texture = preload("res://bg/showroom_studio.jpg")
    smat3.disable_fog = true
    sb2.material_override = smat3
    sb2.position = Vector3(-7, 1.65, 11.5)
    sb2.rotation.y = 2.39
    sb2.add_to_group("showroom_bg")
    sb2.visible = false
    add_child(sb2)
    var mb := MeshInstance3D.new()
    var quad3 := QuadMesh.new()
    quad3.size = Vector2(58, 29.5)
    mb.mesh = quad3
    var mmat := StandardMaterial3D.new()
    mmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mmat.albedo_texture = load("res://bg/menu_bg3.jpg")
    mmat.disable_fog = true
    mb.material_override = mmat
    mb.position = Vector3(-3.5, 2.25, 11.5)
    mb.rotation.y = 2.39
    mb.add_to_group("menu_bg")
    mb.visible = false
    add_child(mb)
    var wb := MeshInstance3D.new()
    var quad4 := QuadMesh.new()
    quad4.size = Vector2(58, 29.5)
    wb.mesh = quad4
    var wmat := StandardMaterial3D.new()
    wmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    wmat.albedo_texture = load("res://bg/showroom_bg2.jpg")
    wmat.disable_fog = true
    wb.material_override = wmat
    wb.position = Vector3(-7, 1.65, 11.5)
    wb.rotation.y = 2.39
    wb.add_to_group("welcome_bg")
    wb.visible = false
    add_child(wb)
    var sl := Node3D.new()
    sl.add_to_group("start_line")
    for k in range(8):
        var bcol := Color(0.92, 0.92, 0.95) if k % 2 == 0 else Color(0.05, 0.05, 0.08)
        box(sl, Vector3(1.2, 0.04, 1.8), Vector3(-4.2 + k * 1.2, 0.03, -6.0), mat(bcol, 0.0, 0.9), "chk")
    add_child(sl)
    sparks = CPUParticles3D.new()
    sparks.amount = 42
    sparks.one_shot = true
    sparks.explosiveness = 0.92
    sparks.lifetime = 0.7
    sparks.direction = Vector3(0, 1, 0.3)
    sparks.spread = 60.0
    sparks.initial_velocity_min = 2.5
    sparks.initial_velocity_max = 6.5
    sparks.gravity = Vector3(0, -9.8, 0)
    sparks.scale_amount_min = 0.5
    sparks.scale_amount_max = 1.0
    var smesh := BoxMesh.new()
    smesh.size = Vector3(0.07, 0.07, 0.07)
    smesh.material = mat(Color(1.0, 0.55, 0.1), 0.0, 0.4, 3.0)
    sparks.mesh = smesh
    sparks.emitting = false
    add_child(sparks)
    smoke = CPUParticles3D.new()
    smoke.amount = 22
    smoke.lifetime = 0.55
    smoke.emitting = false
    smoke.local_coords = false
    smoke.direction = Vector3(0, 0.4, 1)
    smoke.spread = 28.0
    smoke.initial_velocity_min = 2.0
    smoke.initial_velocity_max = 4.0
    smoke.scale_amount_min = 0.8
    smoke.scale_amount_max = 1.4
    var smesh2 := SphereMesh.new()
    smesh2.radius = 0.16
    smesh2.height = 0.32
    var smat2 := StandardMaterial3D.new()
    smat2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    smat2.albedo_color = Color(0.75, 0.77, 0.82, 0.32)
    smat2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    smesh2.material = smat2
    smoke.mesh = smesh2
    add_child(smoke)
    streaks = CPUParticles3D.new()
    streaks.amount = 36
    streaks.lifetime = 0.32
    streaks.emitting = false
    streaks.direction = Vector3(0, 0, 1)
    streaks.spread = 10.0
    streaks.initial_velocity_min = 20.0
    streaks.initial_velocity_max = 30.0
    streaks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
    streaks.emission_box_extents = Vector3(4.2, 2.2, 0.4)
    var streak_mesh := BoxMesh.new()
    streak_mesh.size = Vector3(0.02, 0.02, 0.9)
    var streak_mat := StandardMaterial3D.new()
    streak_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    streak_mat.albedo_color = Color(1, 1, 1, 0.16)
    streak_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    streak_mesh.material = streak_mat
    streaks.mesh = streak_mesh
    streaks.position = Vector3(0, 0.4, -9.0)
    camera.add_child(streaks)


func add_flyover(parent: Node) -> void:
    flyover_override(place_prop(parent, "maps/city/city_flyover.glb", Vector3(0, 0, -10.0), PI / 2.0))

func flyover_override(n: Node) -> void:
    var conc := mat_tex("res://textures/env/concrete.jpg", Color(0.88, 0.87, 0.85), 0.95, Vector3(2, 1, 1))
    var concd := mat_tex("res://textures/env/concrete.jpg", Color(0.50, 0.50, 0.54), 0.95, Vector3(2, 1, 1))
    var stack: Array = [n]
    while stack.size() > 0:
        var cur: Node = stack.pop_back()
        if cur is MeshInstance3D:
            var mi := cur as MeshInstance3D
            for si in range(mi.mesh.get_surface_count()):
                var sm: Material = mi.mesh.surface_get_material(si)
                var nm := ""
                if sm != null:
                    nm = sm.resource_name
                if nm.contains("ConcreteDark"):
                    mi.set_surface_override_material(si, concd)
                elif nm.contains("Concrete"):
                    mi.set_surface_override_material(si, conc)
        for ch in cur.get_children():
            stack.append(ch)

func add_gantry(parent: Node) -> void:
    gantry_override(place_prop(parent, "maps/city/city_gantry.glb", Vector3(0, 0, -10.0), 0.0))
    for gx in [-4.2, 4.2]:
        var gl := Label3D.new()
        gl.text = "STREET RUSH" if gx < 0.0 else MAP_NAMES[sel_map].to_upper()
        gl.font_size = 128
        gl.pixel_size = 0.0038
        gl.modulate = Color(0.98, 0.90, 0.55)
        gl.outline_size = 12
        gl.outline_modulate = Color(0, 0, 0, 0.65)
        gl.position = Vector3(gx, 5.6, -9.35)
        parent.add_child(gl)
    var dirs := ["DOWNTOWN \u2192", "AIRPORT \u2191"]
    for di in range(2):
        var dl := Label3D.new()
        dl.text = dirs[di]
        dl.font_size = 110
        dl.pixel_size = 0.0042
        dl.modulate = Color(0.96, 0.98, 0.97)
        dl.outline_size = 8
        dl.outline_modulate = Color(0, 0, 0, 0.45)
        dl.position = Vector3(-4.2 + float(di) * 8.4, 6.45, -9.30)
        parent.add_child(dl)

func gantry_override(n: Node) -> void:
    var signm := mat(Color(0.04, 0.33, 0.20), 0.0, 0.6)
    var steel := mat(Color(0.16, 0.17, 0.20), 0.7, 0.45)
    var concd := mat_tex("res://textures/env/concrete.jpg", Color(0.50, 0.50, 0.54), 0.95, Vector3(2, 1, 1))
    var stack: Array = [n]
    while stack.size() > 0:
        var cur: Node = stack.pop_back()
        if cur is MeshInstance3D:
            var mi := cur as MeshInstance3D
            for si in range(mi.mesh.get_surface_count()):
                var sm: Material = mi.mesh.surface_get_material(si)
                var nm := ""
                if sm != null:
                    nm = sm.resource_name
                if nm.contains("SignGreen"):
                    mi.set_surface_override_material(si, signm)
                elif nm.contains("MetalDark"):
                    mi.set_surface_override_material(si, steel)
                elif nm.contains("ConcreteDark"):
                    mi.set_surface_override_material(si, concd)
        for ch in cur.get_children():
            stack.append(ch)

func lamp_override(n: Node) -> void:
    var steel := mat(Color(0.52, 0.55, 0.60), 0.65, 0.4)
    var stack: Array = [n]
    while stack.size() > 0:
        var cur: Node = stack.pop_back()
        if cur is MeshInstance3D:
            var mi := cur as MeshInstance3D
            for si in range(mi.mesh.get_surface_count()):
                var sm: Material = mi.mesh.surface_get_material(si)
                if sm != null and sm.resource_name.contains("PureWhite"):
                    mi.set_surface_override_material(si, steel)
        for ch in cur.get_children():
            stack.append(ch)

func add_palm(parent: Node, x: float, z: float) -> void:
    var trunk_m := mat(Color(0.45, 0.32, 0.18), 0.0, 0.95)
    var leaf_m := mat(Color(0.10, 0.55, 0.22), 0.0, 0.8)
    var lean := 0.10 * signf(x)
    cyl(parent, 0.09, 3.4, Vector3(x, 1.7, z), trunk_m, lean)
    for i in range(6):
        var a := float(i) * PI / 3.0
        var f := box(parent, Vector3(0.34, 0.05, 1.7), Vector3(x - lean * 3.0 + sin(a) * 0.75, 3.55, z + cos(a) * 0.75), leaf_m, "frond")
        f.rotation = Vector3(-0.5, a, 0.0)

func add_pine(parent: Node, x: float, z: float) -> void:
    cyl(parent, 0.14, 1.0, Vector3(x, 0.5, z), mat(Color(0.35, 0.22, 0.12), 0.0, 0.95), 0.0)
    var gm := mat(Color(0.06, 0.35, 0.15), 0.0, 0.9)
    for i in range(3):
        var cone := MeshInstance3D.new()
        var cm := CylinderMesh.new()
        cm.top_radius = 0.0
        cm.bottom_radius = 1.15 - float(i) * 0.28
        cm.height = 1.5
        cm.radial_segments = 8
        cone.mesh = cm
        cone.position = Vector3(x, 1.5 + float(i) * 0.85, z)
        cone.material_override = gm
        parent.add_child(cone)

func village_override(n: Node) -> void:
    var wallm := mat_tex("res://textures/env/plaster.jpg", Color(0.94, 0.90, 0.82), 0.9, Vector3(2, 2, 1))
    var roofm := mat_tex("res://textures/env/roof_tiles.jpg", Color(1, 1, 1), 0.85, Vector3(3, 3, 1))
    var stonem := mat_tex("res://textures/env/rock.jpg", Color(0.72, 0.70, 0.68), 0.95, Vector3(2, 2, 1))
    var leafm := mat_tex("res://textures/env/leaf.jpg", Color(0.78, 0.92, 0.78), 0.95)
    var leafl := mat_tex("res://textures/env/leaf.jpg", Color(0.98, 1.08, 0.92), 0.95)
    var barkm := mat_tex("res://textures/env/rock.jpg", Color(0.55, 0.42, 0.32), 1.0)
    var stack: Array = [n]
    while stack.size() > 0:
        var cur: Node = stack.pop_back()
        if cur is MeshInstance3D:
            var mi := cur as MeshInstance3D
            for si in range(mi.mesh.get_surface_count()):
                var sm: Material = mi.mesh.surface_get_material(si)
                var nm := ""
                if sm != null:
                    nm = sm.resource_name
                var om: Material = null
                if nm.contains("VillageWall"):
                    om = wallm
                elif nm.contains("RoofTerracotta"):
                    om = roofm
                elif nm.contains("Stone") or nm.contains("Concrete"):
                    om = stonem
                elif nm.contains("LeafGreen"):
                    om = leafm
                elif nm.contains("LeafLight"):
                    om = leafl
                elif nm.contains("Trunk"):
                    om = barkm
                if om != null:
                    mi.set_surface_override_material(si, om)
        for ch in cur.get_children():
            stack.append(ch)

func stone_override(n: Node) -> void:
    var rockm := mat_tex("res://textures/env/rock.jpg", Color(1, 1, 1), 0.95, Vector3(3, 3, 1))
    var rockd := mat_tex("res://textures/env/rock.jpg", Color(0.60, 0.58, 0.56), 0.95, Vector3(3, 3, 1))
    var concm := mat_tex("res://textures/env/rock.jpg", Color(0.66, 0.67, 0.70), 0.95, Vector3(3, 3, 1))
    var darkm := mat_tex("res://textures/env/tunnel_face.jpg", Color(1, 1, 1), 1.0)
    var stack: Array = [n]
    while stack.size() > 0:
        var cur: Node = stack.pop_back()
        if cur is MeshInstance3D:
            var mi := cur as MeshInstance3D
            for si in range(mi.mesh.get_surface_count()):
                var sm: Material = mi.mesh.surface_get_material(si)
                var nm := ""
                if sm != null:
                    nm = sm.resource_name
                var om: Material = rockm
                if nm.contains("NearBlack"):
                    om = darkm
                elif nm.contains("StoneDark"):
                    om = rockd
                elif nm.contains("Concrete"):
                    om = concm
                mi.set_surface_override_material(si, om)
        for ch in cur.get_children():
            stack.append(ch)

func add_stone_bridge(parent: Node) -> void:
    stone_override(place_prop(parent, "maps/mountain/mountain_stone_bridge.glb", Vector3(0, 0, -10.0), PI / 2.0))

func add_tunnel(parent: Node) -> void:
    stone_override(place_prop(parent, "maps/mountain/mountain_tunnel_portal.glb", Vector3(0, 0, -10.0), 0.0))

func add_peak(parent: Node, x: float, z: float) -> void:
    var h := rng.randf_range(15.0, 24.0)
    var r := rng.randf_range(10.0, 15.0)
    var cone := MeshInstance3D.new()
    var cm := CylinderMesh.new()
    cm.top_radius = 0.0
    cm.bottom_radius = r
    cm.height = h
    cm.radial_segments = 8
    cone.mesh = cm
    cone.position = Vector3(x, h / 2 - 0.5, z)
    var rock_m := mat(Color(0.38, 0.36, 0.40), 0.0, 1.0)
    if rock_tex != null: rock_m.albedo_texture = rock_tex
    cone.material_override = rock_m
    parent.add_child(cone)
    var cap := MeshInstance3D.new()
    var cm2 := CylinderMesh.new()
    cm2.top_radius = 0.0
    cm2.bottom_radius = r * 0.38
    cm2.height = h * 0.36
    cm2.radial_segments = 8
    cap.mesh = cm2
    cap.position = Vector3(x, h - 0.5 - h * 0.18, z)
    cap.material_override = mat(Color(0.92, 0.94, 0.98), 0.0, 0.9)
    parent.add_child(cap)


func override_tree(n: Node, m: Material) -> void:
    var stack: Array = [n]
    while stack.size() > 0:
        var cur: Node = stack.pop_back()
        if cur is MeshInstance3D:
            (cur as MeshInstance3D).material_override = m
        for ch in cur.get_children():
            stack.append(ch)

func build_city_environment(sides: Node3D, night: bool) -> void:
    # New City / Night City environment (Mockups pp.16-20): coastal promenade on the
    # left (sea, railing, palms, benches/planters/cafe), storefront row on the right,
    # towers behind. Night City shares this geometry; only materials/lighting differ.
    var zc := -SEG_LEN / 2.0 + 6.0
    var variant := side_build_count % 3
    var pave := mat_tex("res://textures/env/pavement.jpg", Color(0.42, 0.44, 0.52), 0.95, Vector3(2, 11, 1)) if night else mat_tex("res://textures/env/pavement.jpg", Color(0.89, 0.89, 0.90), 0.95, Vector3(2, 11, 1))
    var curb := mat(Color(0.42, 0.44, 0.48), 0.0, 0.9) if night else mat(Color(0.64, 0.63, 0.61), 0.0, 0.9)
    var rail := mat(Color(0.15, 0.17, 0.21), 0.7, 0.35)
    for side in [-1, 1]:
        box(sides, Vector3(3.6, 0.15, SEG_LEN), Vector3(side * 7.0, 0.0, zc), pave)
        box(sides, Vector3(0.4, 0.19, SEG_LEN), Vector3(side * 5.35, 0.02, zc), curb)
    # --- left: sea, sea wall, railing ---
    var sea_col := Color(0.02, 0.10, 0.22) if night else Color(0.04, 0.27, 0.50)
    var sea_tint := Color(0.16, 0.24, 0.42) if night else Color(0.80, 0.89, 1.0)
    var seam := mat_tex("res://textures/env/sea.jpg", sea_tint, 0.55, Vector3(18, 3, 1))
    box(sides, Vector3(110.0, 0.08, SEG_LEN + 0.5), Vector3(-63.6, -0.03, zc), seam, "sea")
    sea_mats.append(seam)
    if sea_mats.size() > 30:
        sea_mats.pop_front()
    box(sides, Vector3(0.5, 0.025, SEG_LEN + 0.5), Vector3(-9.35, 0.03, zc), mat(Color(0.70, 0.72, 0.66), 0.0, 0.95))
    box(sides, Vector3(0.5, 0.5, SEG_LEN), Vector3(-8.95, -0.18, zc), mat(Color(0.45, 0.46, 0.48), 0.0, 0.9))
    for ry in [0.55, 1.02]:
        box(sides, Vector3(0.06, 0.06, SEG_LEN), Vector3(-8.8, ry, zc), rail)
    for i in range(9):
        box(sides, Vector3(0.07, 1.05, 0.07), Vector3(-8.8, 0.52, 5.0 - float(i) * 2.5), rail)
    # distant skyline across the bay (aerial-perspective silhouettes)
    for si in range(4):
        var sh := rng.randf_range(5.0, 17.0)
        var skc: Color = Color(0.05, 0.08, 0.16) * rng.randf_range(0.9, 1.1) if night else Color(0.60, 0.70, 0.86) * rng.randf_range(0.92, 1.06)
        var sk1 := mat(skc, 0.0, 1.0)
        if not night:
            sk1.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        var skw := rng.randf_range(3.5, 7.0)
        var skd := rng.randf_range(3.0, 5.0)
        var skx := -74.0 - rng.randf_range(0.0, 5.0)
        var skz := 5.0 - float(si) * 5.4 - rng.randf_range(0.0, 1.5)
        box(sides, Vector3(skw, sh, skd), Vector3(skx, sh / 2.0 - 0.2, skz), sk1)
        if si == 1:
            box(sides, Vector3(0.45, 3.4, 0.45), Vector3(skx, sh + 1.5, skz), sk1)
        if si == 3:
            box(sides, Vector3(skw * 0.55, 2.4, skd * 0.55), Vector3(skx, sh + 1.2, skz), sk1)
        if si % 2 == 0:
            var fh := rng.randf_range(11.0, 24.0)
            var sk2 := mat(Color(0.05, 0.08, 0.16) if night else Color(0.68, 0.76, 0.88), 0.0, 1.0)
            if not night:
                sk2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
            box(sides, Vector3(rng.randf_range(5.0, 9.0), fh, rng.randf_range(4.0, 6.0)), Vector3(-98.0 - rng.randf_range(0.0, 8.0), fh / 2.0 - 0.2, 2.0 - float(si) * 9.0), sk2)
    var palmf: String = "maps/city/palm_detailed.glb"
    var lampf: String = "maps/nightcity/night_street_lamp.glb" if night else "maps/city/city_street_lamp.glb"
    var pz1 := 1.5 + rng.randf_range(-2.2, 2.2)
    var pz2 := -9.5 + rng.randf_range(-2.2, 2.2)
    palm_nodes.append(place_prop(sides, palmf, Vector3(-7.4, 0, pz1), rng.randf() * 3.0, rng.randf_range(0.92, 1.12)))
    if side_build_count % 5 == 4:
        box(sides, Vector3(1.1, 0.55, 1.1), Vector3(-7.9, 0.28, pz2), mat(Color(0.52, 0.50, 0.47), 0.0, 0.9))
        box(sides, Vector3(0.95, 0.5, 0.95), Vector3(-7.9, 0.78, pz2), mat(Color(0.13, 0.38, 0.16), 0.0, 0.9))
    else:
        palm_nodes.append(place_prop(sides, palmf, Vector3(-7.4, 0, pz2), rng.randf() * 3.0, rng.randf_range(0.92, 1.12)))
    var lamp_lz := -4.0 + rng.randf_range(-0.8, 0.8)
    lamp_override(place_prop(sides, lampf, Vector3(-7.9, 0, lamp_lz), PI / 2.0))
    # promenade furniture, rotating by segment variant
    var wood := mat(Color(0.42, 0.30, 0.18), 0.0, 0.8)
    var iron := mat(Color(0.10, 0.11, 0.13), 0.6, 0.5)
    if variant == 0:
        for bz in [-1.0, -11.0]:
            box(sides, Vector3(0.5, 0.09, 1.9), Vector3(-8.15, 0.46, bz), wood)
            box(sides, Vector3(0.45, 0.09, 1.9), Vector3(-8.32, 0.78, bz), wood)
            box(sides, Vector3(0.08, 0.46, 1.7), Vector3(-8.15, 0.23, bz), iron)
    elif variant == 1:
        var leaf := mat(Color(0.13, 0.38, 0.16), 0.0, 0.9)
        for pz in [-1.0, -11.0]:
            box(sides, Vector3(1.1, 0.55, 1.1), Vector3(-7.9, 0.28, pz), mat(Color(0.52, 0.50, 0.47), 0.0, 0.9))
            box(sides, Vector3(0.95, 0.5, 0.95), Vector3(-7.9, 0.78, pz), leaf)
    else:
        var cloth := mat(Color(0.85, 0.80, 0.70), 0.0, 0.85)
        cyl(sides, 0.05, 2.3, Vector3(-7.7, 1.15, -6.0), iron)
        var umb := MeshInstance3D.new()
        var cm := CylinderMesh.new()
        cm.top_radius = 0.04
        cm.bottom_radius = 1.25
        cm.height = 0.38
        cm.radial_segments = 10
        umb.mesh = cm
        umb.position = Vector3(-7.7, 2.42, -6.0)
        umb.material_override = cloth
        sides.add_child(umb)
        cyl(sides, 0.42, 0.06, Vector3(-7.7, 0.78, -6.0), wood)
        cyl(sides, 0.05, 0.78, Vector3(-7.7, 0.39, -6.0), iron)
    # --- right: storefront row (2 units per segment) ---
    var facades: Array = [Color(0.72, 0.63, 0.52), Color(0.52, 0.34, 0.28), Color(0.40, 0.45, 0.52)]
    var awnings: Array = [Color(0.62, 0.20, 0.20), Color(0.16, 0.38, 0.40), Color(0.72, 0.55, 0.20)]
    var glass_day := mat_tex("res://textures/env/shop_glass.jpg", Color(0.92, 0.97, 1.05), 0.22, Vector3(1, 1, 1), 0.32)
    glass_day.metallic = 0.35
    var glass_night := mat_tex("res://textures/env/shop_glass.jpg", Color(1, 1, 1), 0.4, Vector3(1, 1, 1), 1.15)
    var glass: Material = glass_night if night else glass_day
    var glass_days: Array = []
    for gt in [Color(0.92, 0.97, 1.05), Color(1.0, 0.80, 0.58), Color(0.42, 0.54, 0.78), Color(0.66, 0.80, 0.70)]:
        var gm := mat_tex("res://textures/env/shop_glass.jpg", gt, 0.22, Vector3(1, 1, 1), 0.18)
        gm.metallic = 0.35
        glass_days.append(gm)
    var glass_deep := mat_tex("res://textures/env/shop_glass.jpg", Color(0.50, 0.62, 0.82), 0.12, Vector3(1, 1, 1), 0.15)
    glass_deep.metallic = 0.55
    var sign := mat(Color(0.05, 0.08, 0.16), 0.2, 0.6)
    var gold := mat(Color(1.0, 0.72, 0.20), 0.3, 0.4, 1.2 if night else 0.0)
    var w_a: float = [8.6, 10.8, 9.6][(side_build_count + variant) % 3]
    var mod0 := (side_build_count + variant) % 4
    if mod0 == 1:
        w_a = 7.6
    elif mod0 == 2:
        w_a = 11.4
    for ui in range(2):
        var uw: float = w_a if ui == 0 else 19.6 - w_a
        var uz: float = (5.8 - uw / 2.0) if ui == 0 else (5.8 - w_a - uw / 2.0)
        var scheme := (variant + ui) % 3
        var fc: Color = facades[scheme]
        if night:
            fc = fc * 0.42
        var uh: float = [6.4, 7.7, 5.7, 8.6, 5.2][(variant + ui + side_build_count) % 5]
        var bx: float = 11.8 + [0.0, 0.4, -0.3][(side_build_count + ui) % 3]
        var fx: float = bx - 1.64
        var ftint := Color(0.52, 0.52, 0.60) if night else Color(1, 1, 1)
        var ftex := mat_tex(["res://textures/env/facade_a.jpg", "res://textures/env/facade_b.jpg", "res://textures/env/facade_c.jpg"][scheme], ftint, 0.92)
        var module := (side_build_count + ui + variant) % 4
        if module == 3:
            box(sides, Vector3(3.2, 3.1, uw), Vector3(bx, 1.55, uz), mat(fc, 0.0, 0.9))
            box(sides, Vector3(3.3, 0.18, uw), Vector3(bx, 3.16, uz), mat(fc * 1.15, 0.0, 0.85))
            box(sides, Vector3(2.2, 0.22, uw), Vector3(bx + 0.45, 2.98, uz), mat(fc * 0.55, 0.0, 0.95))
            box(sides, Vector3(2.1, uh - 3.1, uw), Vector3(bx + 0.55, 3.1 + (uh - 3.1) / 2.0, uz), mat(fc, 0.0, 0.9))
            box(sides, Vector3(0.1, uh - 3.25, uw), Vector3(bx - 0.55, 3.25 + (uh - 3.25) / 2.0, uz), ftex)
        else:
            box(sides, Vector3(3.2, uh, uw), Vector3(bx, uh / 2.0, uz), mat(fc, 0.0, 0.9))
            box(sides, Vector3(0.1, uh - 3.05, uw), Vector3(fx, 3.05 + (uh - 3.05) / 2.0, uz), ftex)
        var glass_w: float = uw * [0.78, 0.48, 0.92, 0.64][module]
        var uglass: Material = glass
        if not night:
            uglass = glass_deep if module == 2 else glass_days[(side_build_count + ui) % 4]
        box(sides, Vector3(0.15, 2.6, glass_w), Vector3(fx, 1.35, uz), uglass)
        var mull_n := 5 if module == 2 else 3
        var mull_d := 0.24 if module == 2 else 0.17
        var mull_w := 0.26 if module == 2 else 0.14
        for mi2 in range(mull_n):
            var mz2: float = (-glass_w / 2.0 + glass_w * float(mi2) / float(mull_n - 1)) if mull_n > 1 else 0.0
            box(sides, Vector3(mull_d, 2.6, mull_w), Vector3(fx - 0.01, 1.35, uz + mz2), iron)
        if module == 1:
            var door_glass := mat(Color(0.10, 0.13, 0.18), 0.4, 0.25)
            var dz2: float = uz + (uw * 0.32 if (side_build_count + ui) % 2 == 0 else -uw * 0.32)
            box(sides, Vector3(0.1, 2.3, 1.5), Vector3(fx + 0.26, 1.2, dz2), door_glass)
            box(sides, Vector3(0.3, 2.5, 0.16), Vector3(fx + 0.04, 1.25, dz2 - 0.8), iron)
            box(sides, Vector3(0.3, 2.5, 0.16), Vector3(fx + 0.04, 1.25, dz2 + 0.8), iron)
            box(sides, Vector3(0.55, 0.09, 1.9), Vector3(fx - 0.11, 0.05, dz2), mat(Color(0.55, 0.54, 0.52), 0.0, 0.9))
            box(sides, Vector3(0.14, 1.7, 0.55), Vector3(fx - 0.30, 2.3, dz2 - 1.7), sign)
            box(sides, Vector3(0.15, 0.18, 0.57), Vector3(fx - 0.30, 2.78, dz2 - 1.7), gold)
        if module == 3:
            box(sides, Vector3(0.3, 3.1, 0.3), Vector3(fx - 0.05, 1.55, uz - uw / 2.0 + 0.15), iron)
            box(sides, Vector3(2.6, 2.6, 0.15), Vector3(bx - 0.8, 1.35, uz - uw / 2.0 + 0.08), uglass)
            box(sides, Vector3(0.14, 2.6, 0.14), Vector3(fx - 0.01, 1.35, uz - glass_w / 2.0), iron)
        var awn_w: float = minf(glass_w + 0.2, uw - 0.4)
        if module == 2:
            awn_w = uw - 0.6
        elif module == 1:
            awn_w = 2.2
        elif module == 3:
            awn_w = glass_w * 0.7
        var awn := box(sides, Vector3(1.35, 0.07, awn_w), Vector3(bx - 2.05, 2.92, uz), mat(awnings[scheme], 0.0, 0.85))
        awn.rotation.z = 0.38
        if module == 0 and ui == 0:
            box(sides, Vector3(0.85, 0.09, 3.0), Vector3(bx - 1.95, 4.55, uz + 1.2), mat(fc * 0.92, 0.0, 0.9))
            box(sides, Vector3(0.05, 0.5, 3.0), Vector3(bx - 2.32, 4.85, uz + 1.2), iron)
        if module == 2:
            box(sides, Vector3(0.5, 0.55, 1.5), Vector3(fx - 0.11, 4.35, uz - uw * 0.37), sign)
        box(sides, Vector3(0.18, 0.95 if module == 2 else 0.72, uw - 1.8), Vector3(fx - 0.03, 3.42, uz), sign)
        if night:
            var neon_cols: Array = [Color(0.20, 0.90, 1.0), Color(1.0, 0.25, 0.85), Color(1.0, 0.50, 0.15)]
            var ncc: Color = neon_cols[(variant + ui) % 3]
            box(sides, Vector3(0.06, 0.5, uw - 2.6), Vector3(fx - 0.16, 3.42, uz), mat(ncc, 0.0, 0.4, 1.5))
            if (variant + ui) % 2 == 0:
                box(sides, Vector3(0.06, 2.4, 0.3), Vector3(fx - 0.16, 4.9, uz - uw / 2.0 + 0.5), mat(ncc, 0.0, 0.4, 2.2))
        box(sides, Vector3(0.19, 0.07, uw - 1.8), Vector3(fx - 0.03, 3.02, uz), gold)
        box(sides, Vector3(3.5, 0.35, uw + 0.3), Vector3(bx, uh + 0.18, uz), mat(fc * 1.18, 0.0, 0.85))
        box(sides, Vector3(0.25, uh, 0.3), Vector3(fx - 0.02, uh / 2.0, uz - uw / 2.0 + 0.15), mat(fc * 0.78, 0.0, 0.9))
    var lamp_rz1 := 3.5 + rng.randf_range(-0.8, 0.8)
    var lamp_rz2 := -10.5 + rng.randf_range(-0.8, 0.8)
    lamp_override(place_prop(sides, lampf, Vector3(5.9, 0, lamp_rz1), -PI / 2.0))
    lamp_override(place_prop(sides, lampf, Vector3(5.9, 0, lamp_rz2), -PI / 2.0))
    if night:
        var pm := StandardMaterial3D.new()
        pm.albedo_texture = load("res://textures/env/glow.png")
        pm.albedo_color = Color(1.0, 0.72, 0.40, 0.65)
        pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        box(sides, Vector3(7.0, 0.03, 7.0), Vector3(-7.9, 0.13, lamp_lz), pm)
        box(sides, Vector3(7.0, 0.03, 7.0), Vector3(5.9, 0.13, lamp_rz1), pm)
        box(sides, Vector3(7.0, 0.03, 7.0), Vector3(5.9, 0.13, lamp_rz2), pm)
        # fake wet-street reflection streaks under lamps and neon signs
        var smw := StandardMaterial3D.new()
        smw.albedo_texture = load("res://textures/env/glow.png")
        smw.albedo_color = Color(1.0, 0.72, 0.40, 0.34)
        smw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        smw.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        box(sides, Vector3(1.5, 0.02, 9.0), Vector3(5.1, 0.06, lamp_rz1), smw)
        box(sides, Vector3(1.5, 0.02, 9.0), Vector3(5.1, 0.06, lamp_rz2), smw)
        var neon_cols2: Array = [Color(0.20, 0.90, 1.0), Color(1.0, 0.25, 0.85), Color(1.0, 0.50, 0.15)]
        for ui2 in range(2):
            var nc2: Color = neon_cols2[(variant + ui2) % 3]
            var smn := StandardMaterial3D.new()
            smn.albedo_texture = load("res://textures/env/glow.png")
            smn.albedo_color = Color(nc2.r, nc2.g, nc2.b, 0.30)
            smn.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            smn.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
            box(sides, Vector3(1.7, 0.02, 8.5), Vector3(8.7, 0.06, 1.0 - float(ui2) * 10.0), smn)
    if variant != 1:
        palm_nodes.append(place_prop(sides, palmf, Vector3(7.9, 0, -6.5 + rng.randf_range(-2.0, 2.0)), rng.randf() * 3.0, rng.randf_range(0.92, 1.12)))
    # towers behind the shops
    var towers: Array = ["maps/nightcity/night_tower_a.glb", "maps/nightcity/night_tower_b.glb", "maps/nightcity/night_tower_c.glb"] if night else ["maps/city/city_tower_a.glb", "maps/city/city_tower_b.glb", "maps/city/city_tower_c.glb"]
    var tf: String = towers[rng.randi_range(0, 2)]
    var tnode := place_prop(sides, tf, Vector3(19.5 + rng.randf_range(0.0, 3.0), 0, -4.0 + rng.randf_range(-4.0, 4.0)), float(rng.randi_range(0, 3)) * PI / 2.0)
    if not night:
        var twin := mat_tex("res://textures/env/tower_win.jpg", Color(1, 1, 1), 0.45, Vector3(2, 5, 1))
        var tstack: Array = [tnode]
        while tstack.size() > 0:
            var tcur: Node = tstack.pop_back()
            if tcur is MeshInstance3D:
                (tcur as MeshInstance3D).material_override = twin
            for tch in tcur.get_children():
                tstack.append(tch)
    if night and side_build_count % 3 == 0:
        place_prop(sides, "maps/nightcity/night_billboard.glb", Vector3(16.5, 0, -10.0), -PI / 2.0)


func build_mountain_details(sides: Node3D) -> void:
    # Mountain detailing (Mockups p.18): continuous steel guardrail on the valley
    # side, rock cliff face on the mountain side, a second far pine row and green
    # valley slopes so the road reads as cut through the mountains.
    var zc := -SEG_LEN / 2.0 + 6.0
    var steel := mat(Color(0.62, 0.65, 0.68), 0.85, 0.35)
    var post := mat(Color(0.35, 0.33, 0.30), 0.4, 0.7)
    # guardrail right (valley side): beam + posts
    box(sides, Vector3(0.08, 0.32, SEG_LEN), Vector3(5.95, 0.68, zc), steel)
    box(sides, Vector3(0.05, 0.10, SEG_LEN), Vector3(5.95, 0.92, zc), steel)
    for i in range(7):
        box(sides, Vector3(0.14, 0.75, 0.14), Vector3(6.08, 0.37, 4.5 - float(i) * 3.2), post)
    # mountainside left: three forested steps rising from the road (each tread
    # catches the sun, so the slope reads in any light) with pines on the steps
    var rock1 := mat_tex("res://textures/env/rock.jpg", Color(1.02, 0.98, 0.94), 1.0, Vector3(2, 2, 1))
    var rock2 := mat_tex("res://textures/env/rock.jpg", Color(0.90, 0.86, 0.82), 1.0, Vector3(2, 2, 1))
    var v := side_build_count % 3
    box(sides, Vector3(4.5, 1.6, SEG_LEN + 0.4), Vector3(-8.6, 0.8, zc), rock1 if v != 1 else rock2)
    box(sides, Vector3(5.0, 3.4, SEG_LEN + 0.4), Vector3(-12.6, 1.7, zc), rock2 if v != 1 else rock1)
    box(sides, Vector3(6.0, 5.6, SEG_LEN + 0.4), Vector3(-17.2, 2.8, zc), rock1)
    var sp: String = "maps/mountain/mountain_pine_a.glb" if v != 1 else "maps/mountain/mountain_pine_b.glb"
    override_tree(place_prop(sides, sp, Vector3(-12.6, 3.4, -1.0 - rng.randf_range(0.0, 5.0)), rng.randf() * 3.0, 1.1), pine_mat_ref)
    override_tree(place_prop(sides, sp, Vector3(-17.2, 5.6, -8.0 - rng.randf_range(0.0, 5.0)), rng.randf() * 3.0, 1.25), pine_mat_ref)
    # far pine row both sides (bigger, denser backdrop forest)
    var pinef: String = "maps/mountain/mountain_pine_a.glb" if side_build_count % 2 == 0 else "maps/mountain/mountain_pine_b.glb"
    override_tree(place_prop(sides, pinef, Vector3(-16.0 - rng.randf_range(0.0, 3.0), 2.2, -1.0 - rng.randf_range(0.0, 4.0)), rng.randf() * 3.0, 1.5), pine_mat_ref)
    override_tree(place_prop(sides, pinef, Vector3(13.5 + rng.randf_range(0.0, 4.0), 0, -3.0 - rng.randf_range(0.0, 5.0)), rng.randf() * 3.0, 1.35), pine_mat_ref)
    override_tree(place_prop(sides, pinef, Vector3(16.5 + rng.randf_range(0.0, 4.0), 0, -11.0 - rng.randf_range(0.0, 4.0)), rng.randf() * 3.0, 1.6), pine_mat_ref)
    # distant ridge on the valley side: a low far hill silhouette above the plain
    var grass := mat_tex("res://textures/env/grass.jpg", Color(0.62, 0.74, 0.55), 1.0, Vector3(10, 2, 1))
    var s1 := box(sides, Vector3(55.0, 7.0, SEG_LEN + 0.4), Vector3(48.0, 1.2, zc), grass)
    s1.rotation.z = -0.06


func build_desert_details(sides: Node3D) -> void:
    # Desert detailing (Mockups p.19): pale sand shoulders, mid-distance layered
    # mesas with a dark strata band (the GLB mesas stay as the far layer), and
    # scrub clusters close to the road.
    var zc := -SEG_LEN / 2.0 + 6.0
    var sand := mat_tex("res://textures/env/sand.jpg", Color(1, 1, 1), 1.0, Vector3(1, 6, 1))
    for side in [-1, 1]:
        box(sides, Vector3(3.4, 0.07, SEG_LEN), Vector3(side * 6.9, -0.02, zc), sand)
    var v := side_build_count % 3
    var mesa_c: Color = [Color(0.72, 0.47, 0.30), Color(0.66, 0.42, 0.27), Color(0.76, 0.52, 0.34)][v]
    var band := mat_tex("res://textures/env/mesa_rock.jpg", Color(0.55, 0.50, 0.48), 1.0, Vector3(2, 0.3, 1))
    var mm := mat_tex("res://textures/env/mesa_rock.jpg", Color(mesa_c.r * 1.35, mesa_c.g * 1.35, mesa_c.b * 1.35), 1.0, Vector3(2, 1, 1))
    var mx: float = -30.0 if v != 1 else 31.0
    var mw: float = [16.0, 22.0, 13.0][v]
    var mh: float = [7.0, 9.5, 5.5][v]
    box(sides, Vector3(mw, mh, 10.0), Vector3(mx, mh / 2.0 - 0.3, zc), mm)
    box(sides, Vector3(mw + 0.3, mh * 0.16, 10.3), Vector3(mx, mh * 0.55, zc), band)
    box(sides, Vector3(mw * 0.7, mh * 0.3, 8.0), Vector3(mx, mh + mh * 0.15 - 0.3, zc), mm)
    if rng.randf() < 0.8:
        override_tree(place_prop(sides, "maps/desert/desert_scrub.glb", Vector3(8.2 + rng.randf_range(0.0, 1.5), 0, 1.0 - rng.randf_range(0.0, 6.0)), rng.randf() * 3.0, 1.2), mat(Color(0.45, 0.47, 0.28), 0.0, 0.95))
    if rng.randf() < 0.8:
        override_tree(place_prop(sides, "maps/desert/desert_scrub.glb", Vector3(-8.2 - rng.randf_range(0.0, 1.5), 0, -5.0 - rng.randf_range(0.0, 6.0)), rng.randf() * 3.0, 1.2), mat(Color(0.45, 0.47, 0.28), 0.0, 0.95))

func build_village_details(sides: Node3D) -> void:
    # Village detailing (Mockups p.20): alternating crop fields beyond the stone
    # walls (wheat / green / ploughed, rotating per segment) and hedge blocks
    # along the wall line, so the road runs through farmland, not a green void.
    var zc := -SEG_LEN / 2.0 + 6.0
    var crop_mats: Array = [mat_tex("res://textures/env/wheat.jpg", Color(1.05, 1, 1), 1.0, Vector3(6, 4, 1)), mat_tex("res://textures/env/grass.jpg", Color(0.80, 1.0, 0.75), 1.0, Vector3(6, 4, 1)), mat_tex("res://textures/env/plough.jpg", Color(1, 1, 1), 1.0, Vector3(6, 4, 1))]
    var v := side_build_count % 3
    for side in [-1, 1]:
        var fm: Material = crop_mats[(v + (1 if side > 0 else 0)) % 3]
        box(sides, Vector3(30.0, 0.06, SEG_LEN + 0.3), Vector3(side * 24.5, -0.03, zc), fm)
        var hedge := mat_tex("res://textures/env/leaf.jpg", Color(0.80, 0.92, 0.80), 1.0, Vector3(2, 1, 1))
        box(sides, Vector3(0.7, 0.75, 4.6), Vector3(side * 6.6, 0.37, 2.5), hedge)
        box(sides, Vector3(0.7, 0.75, 4.6), Vector3(side * 6.6, 0.37, -11.5), hedge)

func build_side_objects(seg: Node3D, immediate := false) -> void:
    var bid: int = int(seg.get_meta("bid", 0)) + 1
    seg.set_meta("bid", bid)
    var sides: Node3D = seg.get_node("sides")
    for c in sides.get_children():
        if immediate:
            c.free()
        else:
            c.queue_free()
    if not immediate:
        await get_tree().process_frame
    if int(seg.get_meta("bid", 0)) != bid:
        return
    if sel_map in [0, 3]:
        build_city_environment(sides, sel_map == 3)
    if sel_map == 3:
        var nmat: Material = neon_a if int(absf(seg.position.z) / SEG_LEN) % 2 == 0 else neon_b
        for sx in [-5.35, 5.35]:
            box(sides, Vector3(0.14, 0.07, SEG_LEN - 1.0), Vector3(sx, 0.06, -SEG_LEN / 2.0), nmat, "neon")
    var clear_extra: float = 0.0
    if seg.position.z > -20.0:
        clear_extra = 5.0
    elif seg.position.z > -40.0:
        clear_extra = 2.5
    var near_start := seg.position.z > -60.0
    for side in [-1, 1]:
        var x: float = side * (rng.randf_range(9.5, 12.0) + clear_extra)
        var z := -rng.randf_range(1.0, SEG_LEN - 2.0)
        if sel_map == 0 or sel_map == 3:
            pass
        elif sel_map == 2:
            if rng.randf() < 0.55:
                var mesas: Array = ["maps/desert/desert_mesa_a.glb", "maps/desert/desert_mesa_b.glb", "maps/desert/desert_mesa_c.glb"]
                override_tree(place_prop(sides, mesas[rng.randi_range(0, 2)], Vector3(side * rng.randf_range(48.0, 68.0), 0, z - 4.0), rng.randf() * 3.0, rng.randf_range(0.8, 1.25)), mat_tex("res://textures/env/mesa_rock.jpg", Color(0.94, 0.88, 0.84), 1.0, Vector3(4, 4, 1)))
            if rng.randf() < 0.5:
                var dune := MeshInstance3D.new()
                var dm := SphereMesh.new()
                dm.radius = rng.randf_range(5.0, 8.0)
                dm.height = dm.radius * 2.0
                dune.mesh = dm
                dune.scale = Vector3(1, 0.22, 1)
                dune.position = Vector3(side * rng.randf_range(13.0, 19.0), 0.0, z + 3.0)
                dune.material_override = mat_tex("res://textures/env/sand.jpg", Color(0.94, 0.90, 0.82), 1.0, Vector3(3, 3, 1))
                sides.add_child(dune)
            if rng.randf() < 0.8:
                override_tree(place_prop(sides, "maps/desert/desert_saguaro_a.glb" if rng.randf() < 0.5 else "maps/desert/desert_saguaro_b.glb", Vector3(side * rng.randf_range(10.5, 13.5), 0, z), rng.randf() * 3.0), mat(Color(0.32, 0.52, 0.30), 0.0, 0.9))
            if rng.randf() < 0.5:
                override_tree(place_prop(sides, "maps/desert/desert_scrub.glb", Vector3(side * rng.randf_range(8.0, 14.0), 0, z + 3.0), rng.randf() * 3.0), mat(Color(0.45, 0.47, 0.28), 0.0, 0.95))
        elif sel_map == 1:
            override_tree(place_prop(sides, "maps/mountain/mountain_pine_a.glb" if rng.randf() < 0.5 else "maps/mountain/mountain_pine_b.glb", Vector3(x, 0, z), rng.randf() * 3.0), pine_mat_ref)
            var rock := box(sides, Vector3(1.4, 0.9, 1.1), Vector3(side * rng.randf_range(13.0, 17.0), 0.4, z - 3.0), mat(Color(0.42, 0.40, 0.44), 0.0, 1.0))
            rock.rotation.y = rng.randf() * 3.0

        else:
            village_override(place_prop(sides, "maps/village/village_tree.glb", Vector3(x, 0, z), rng.randf() * 3.0))
            var hf: String = "maps/village/village_house_a.glb" if rng.randf() < 0.5 else "maps/village/village_house_b.glb"
            village_override(place_prop(sides, hf, Vector3(side * (9.5 + prop_half_x(hf, -float(side) * PI / 2.0) + rng.randf_range(0.0, 2.0)), 0, z - 5.0), -float(side) * PI / 2.0))
            if rng.randf() < 0.4:
                override_tree(place_prop(sides, "maps/village/village_haystack.glb", Vector3(side * rng.randf_range(14.0, 19.0), 0, z + 4.0), rng.randf() * 3.0), mat_tex("res://textures/env/wheat.jpg", Color(1, 1, 1), 1.0))
    side_build_count += 1
    if sel_map == 0 or sel_map == 3:
        var pre_count := sides.get_child_count()
        if not near_start and side_build_count % 9 == 4:
            add_flyover(sides)
        elif not near_start and side_build_count % 6 == 2:
            add_gantry(sides)
        for gi in range(pre_count, sides.get_child_count()):
            var gp := sides.get_child(gi) as Node3D
            gp.add_to_group("flyover_parts")
            gp.visible = state in ["race", "pause", "over", "review"]
    if sel_map == 1:
        build_mountain_details(sides)
        for k in range(3):
            var wz := -3.0 - float(k) * 6.0
            place_prop(sides, "maps/mountain/mountain_stone_wall.glb", Vector3(-5.6, 0, wz), PI / 2.0)
        var peakm := mat_tex("res://textures/env/snowrock.jpg", Color(1, 1, 1), 0.9, Vector3(2, 2, 1))
        if side_build_count % 3 == 0:
            override_tree(place_prop(sides, "maps/mountain/mountain_peak_backdrop.glb", Vector3(62.0, 0, -10.0), 0.0, 0.7), peakm)
        elif side_build_count % 3 == 1:
            override_tree(place_prop(sides, "maps/mountain/mountain_peak_backdrop.glb", Vector3(-62.0, 0, -10.0), PI, 0.62), peakm)
        if side_build_count % 11 == 6:
            place_prop(sides, "maps/mountain/mountain_chevron_sign.glb", Vector3(5.9, 0, -6.0), PI)
            place_prop(sides, "maps/mountain/mountain_chevron_sign.glb", Vector3(-5.9, 0, -14.0), 0.0)
        if not near_start and side_build_count % 9 == 4:
            add_stone_bridge(sides)
        elif not near_start and side_build_count % 7 == 3:
            add_tunnel(sides)
    if sel_map == 2:
        build_desert_details(sides)
        place_prop(sides, "maps/desert/desert_power_pole.glb", Vector3(-11.5, 0, -10.0), 0.0)
        for k in range(4):
            place_prop(sides, "maps/desert/desert_fence.glb", Vector3(7.5, 0, -2.6 - float(k) * 4.15), PI / 2.0)
        if not near_start and side_build_count % 8 == 5:
            place_prop(sides, "maps/desert/desert_fuel_station.glb", Vector3(19.0, 0, -10.0), -PI / 2.0)
        if not near_start and side_build_count % 11 == 7:
            place_prop(sides, "maps/desert/desert_water_tower.glb", Vector3(-22.0, 0, -12.0), 0.0)
    if sel_map == 4:
        build_village_details(sides)
        for k in range(4):
            var wz2 := -2.5 - float(k) * 5.0
            place_prop(sides, "maps/village/village_stone_wall.glb", Vector3(-7.6, 0, wz2), PI / 2.0)
            place_prop(sides, "maps/village/village_stone_wall.glb", Vector3(7.6, 0, wz2), PI / 2.0)
        if not near_start and side_build_count % 9 == 5:
            place_prop(sides, "maps/village/village_landmark.glb", Vector3(32.0, 0, -10.0), -PI / 2.0)
        if side_build_count % 8 == 3:
            box(sides, Vector3(3.5, 0.06, SEG_LEN), Vector3(-13.5, 0.03, -SEG_LEN / 2.0), mat(Color(0.15, 0.45, 0.75), 0.1, 0.2), "stream")
            place_prop(sides, "maps/village/village_stone_bridge.glb", Vector3(-13.5, 0, -10.0), PI / 2.0)

func build_car(body_color: Color, is_player := false) -> Node3D:
    var car := Node3D.new()
    var body := mat(body_color, 0.55, 0.28)
    var glass := mat(Color(0.10, 0.22, 0.38), 0.9, 0.08)
    var black := mat(Color(0.03, 0.03, 0.04), 0.2, 0.7)
    var chrome := mat(Color(0.75, 0.78, 0.82), 0.9, 0.25)
    if is_player: player_mats["body"] = body
    box(car, Vector3(1.84, 0.42, 4.3), Vector3(0, 0.48, 0), body, "bodylow")
    box(car, Vector3(1.70, 0.30, 1.5), Vector3(0, 0.72, 1.25), body, "hood")
    box(car, Vector3(1.55, 0.42, 2.0), Vector3(0, 0.86, -0.25), glass, "cabin")
    box(car, Vector3(1.60, 0.10, 0.9), Vector3(0, 1.10, -0.95), body, "roofedge")
    box(car, Vector3(1.86, 0.09, 0.42), Vector3(0, 1.02, -2.02), black, "spoiler")
    box(car, Vector3(0.10, 0.28, 0.10), Vector3(-0.75, 0.82, -2.0), black)
    box(car, Vector3(0.10, 0.28, 0.10), Vector3(0.75, 0.82, -2.0), black)
    box(car, Vector3(1.50, 0.14, 0.08), Vector3(0, 0.62, -2.16), mat(Color(1.0, 0.08, 0.12), 0.2, 0.3, 2.4), "taillight")
    box(car, Vector3(0.34, 0.13, 0.08), Vector3(-0.60, 0.60, 2.16), mat(Color(1.0, 0.95, 0.80), 0.2, 0.3, 1.8), "headL")
    box(car, Vector3(0.34, 0.13, 0.08), Vector3(0.60, 0.60, 2.16), mat(Color(1.0, 0.95, 0.80), 0.2, 0.3, 1.8), "headR")
    box(car, Vector3(0.62, 0.20, 0.06), Vector3(0, 0.38, -2.17), mat(Color(0.92, 0.93, 0.95), 0.1, 0.5), "plate")
    cyl(car, 0.09, 0.12, Vector3(-0.55, 0.28, -2.18), chrome, PI / 2)
    cyl(car, 0.09, 0.12, Vector3(0.55, 0.28, -2.18), chrome, PI / 2)
    var tire := mat(Color(0.02, 0.02, 0.02), 0.0, 0.95)
    var hub := mat(Color(0.65, 0.68, 0.72), 0.85, 0.3)
    for sx in [-1, 1]:
        for sz in [-1, 1]:
            var w := cyl(car, 0.37, 0.28, Vector3(sx * 0.86, 0.37, sz * 1.42), tire, PI / 2)
            w.name = "wheel"
            cyl(car, 0.19, 0.30, Vector3(sx * 0.86, 0.37, sz * 1.42), hub, PI / 2)
    return car


const MAP_ART_PATHS := ["res://map_art/map_city.jpg", "res://map_art/map_mountain.jpg", "res://map_art/map_desert.jpg", "res://map_art/map_night.jpg", "res://map_art/map_village.jpg"]
const PLAYER_MODELS := [
    {"f": "sports_gt_v2_detailed.glb", "mat": "BodyPaint", "len": 4.35, "wid": -1.0, "phw": 0.98},
    {"f": "sport_sedan_v10_refined.glb", "mat": "Paint_Grey", "len": 4.3, "wid": -1.0, "phw": 0.92, "pmetal": 0.45, "prough": 0.34},
    {"f": "super_racer_v3_detailed.glb", "mat": "BodyPaint", "len": 4.35, "wid": -1.0, "phw": 0.93},
    {"f": "luxury_gt_v3_detailed.glb", "mat": "BodyPaint", "len": 4.45, "wid": -1.0, "phw": 1.02},
    {"f": "monster_offroader_v1_detailed.glb", "mat": "BodyPaint", "len": 4.778, "wid": -1.0, "phw": 1.15},
    {"f": "limousine_test_76k.glb", "mat": "Paint_None", "len": 5.485, "wid": -1.0, "phw": 1.15},
]
const TRAFFIC_MODELS := [
    {"f": "mint_sedan.glb", "len": 4.45, "wid": 1.78, "hw": 0.90, "hs": 1.00},
    {"f": "mint_taxi.glb", "len": 4.45, "wid": 1.78, "hw": 0.90, "hs": 0.91},
    {"f": "mint_police_car.glb", "len": 4.90, "wid": 1.85, "hw": 0.94, "hs": 0.96},
    {"f": "mint_sports_car.glb", "len": 4.50, "wid": 1.85, "hw": 0.93, "hs": 0.97},
    {"f": "mint_suv.glb", "len": 4.75, "wid": 1.90, "hw": 0.96, "hs": 0.83},
    {"f": "mint_pickup.glb", "len": 5.30, "wid": 2.00, "hw": 1.01, "hs": 0.86},
    {"f": "mint_ambulance.glb", "len": 6.20, "wid": 2.10, "hw": 1.06, "hs": 0.76},
    {"f": "mint_fire_truck.glb", "len": 8.80, "wid": 2.45, "hw": 1.24, "hs": 0.77},
    {"f": "mint_school_bus.glb", "len": 12.0, "wid": 2.55, "hw": 1.28, "hs": 0.69},
    {"f": "mint_city_bus.glb", "len": 11.0, "wid": 2.55, "hw": 1.28, "hs": 0.72},
]
var model_cache := {}
var side_build_count := 0
const BLD_FILES := ["bld_a.glb", "bld_b.glb", "bld_c.glb", "bld_e.glb", "bld_h.glb", "bld_t.glb"]

func get_model_scene(fname: String) -> PackedScene:
    if not model_cache.has(fname):
        model_cache[fname] = load("res://models/" + fname)
    return model_cache[fname]

func local_aabb(n: Node, base: Transform3D, out: AABB, state: Dictionary) -> AABB:
    if n is MeshInstance3D:
        var mi := n as MeshInstance3D
        if mi.mesh:
            var g: AABB = base * mi.get_aabb()
            if state["first"]:
                out = g
                state["first"] = false
            else:
                out = out.merge(g)
    for c in n.get_children():
        out = local_aabb(c, base * (c as Node3D).transform if c is Node3D else base, out, state)
    return out

func prop_aabb(fname: String) -> AABB:
    if aabb_cache.has(fname):
        return aabb_cache[fname]
    var ps := get_model_scene(fname)
    var ab := AABB()
    if ps != null:
        var inst := ps.instantiate() as Node3D
        var st := {"first": true}
        ab = local_aabb(inst, Transform3D.IDENTITY, AABB(), st)
        inst.free()
    aabb_cache[fname] = ab
    return ab

func prop_half_x(fname: String, roty: float) -> float:
    var ab := prop_aabb(fname)
    var k := int(round(roty / (PI / 2.0))) % 2
    return (ab.size.z if k == 1 else ab.size.x) * 0.5

func instance_model(fname: String, target_len: float, target_wid := -1.0) -> Node3D:
    var wrap := Node3D.new()
    var ps := get_model_scene(fname)
    if ps == null:
        return wrap
    var inst := ps.instantiate() as Node3D
    var ab := prop_aabb(fname)
    var sz := target_len / maxf(ab.size.z, 0.01)
    var sx := sz
    if target_wid > 0.0:
        sx = target_wid / maxf(ab.size.x, 0.01)
    inst.scale = Vector3(sx, sz, sz)
    inst.rotation.y = PI
    var cx := (ab.position.x + ab.size.x * 0.5) * sx
    var cz := (ab.position.z + ab.size.z * 0.5) * sz
    inst.position = Vector3(cx, -ab.position.y * sz, cz)
    wrap.add_child(inst)
    return wrap

func build_preview_lighting() -> void:
    preview_environment = Environment.new()
    preview_environment.background_mode = Environment.BG_COLOR
    preview_environment.background_color = C_BG
    preview_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    preview_environment.ambient_light_color = Color(0.72, 0.8, 1.0)
    preview_environment.ambient_light_energy = 0.45
    preview_key = DirectionalLight3D.new()
    preview_key.rotation_degrees = Vector3(-46, -138, 0)
    preview_key.light_color = Color(1.0, 0.89, 0.75)
    preview_key.light_energy = 1.25
    preview_key.hide()
    add_child(preview_key)
    preview_fill = DirectionalLight3D.new()
    preview_fill.rotation_degrees = Vector3(-28, 42, 0)
    preview_fill.light_color = Color(0.48, 0.72, 1.0)
    preview_fill.light_energy = 0.72
    preview_fill.hide()
    add_child(preview_fill)
    var gradient := Gradient.new()
    gradient.colors = PackedColorArray([Color(0.01, 0.02, 0.04, 0.8), Color(0.01, 0.02, 0.04, 0.0)])
    var falloff := GradientTexture2D.new()
    falloff.gradient = gradient
    falloff.fill = GradientTexture2D.FILL_RADIAL
    falloff.fill_from = Vector2(0.5, 0.5)
    falloff.fill_to = Vector2(1.0, 0.5)
    var material := StandardMaterial3D.new()
    material.albedo_texture = falloff
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.disable_fog = true
    var quad := QuadMesh.new()
    quad.orientation = PlaneMesh.FACE_Y
    quad.size = Vector2(3.7, 6.3)
    preview_shadow = MeshInstance3D.new()
    preview_shadow.mesh = quad
    preview_shadow.material_override = material
    preview_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    preview_shadow.hide()
    add_child(preview_shadow)

func instance_prop(fname: String, scl := 1.0) -> Node3D:
    var wrap := Node3D.new()
    var ps := get_model_scene(fname)
    if ps == null:
        return wrap
    var inst := ps.instantiate() as Node3D
    var ab := prop_aabb(fname)
    inst.position = Vector3(-(ab.position.x + ab.size.x * 0.5), -ab.position.y, -(ab.position.z + ab.size.z * 0.5))
    wrap.add_child(inst)
    wrap.scale = Vector3(scl, scl, scl)
    return wrap

func place_prop(parent: Node, fname: String, pos: Vector3, roty := 0.0, scl := 1.0) -> Node3D:
    var p := instance_prop(fname, scl)
    p.position = pos
    p.rotation.y = roty
    parent.add_child(p)
    return p

func recolor_model(root: Node, mat_name: String, color: Color, pmetal := -1.0, prough := -1.0) -> void:
    var stack: Array = [root]
    while not stack.is_empty():
        var cur: Node = stack.pop_back()
        for c in cur.get_children(): stack.push_back(c)
        if cur is MeshInstance3D:
            var mi := cur as MeshInstance3D
            for si in range(mi.mesh.get_surface_count()):
                var m := mi.mesh.surface_get_material(si)
                if m is StandardMaterial3D and (m as StandardMaterial3D).resource_name == mat_name:
                    var nm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
                    nm.albedo_color = color
                    if pmetal >= 0.0:
                        nm.metallic = pmetal
                    if prough >= 0.0:
                        nm.roughness = prough
                    mi.set_surface_override_material(si, nm)

func recolor_palette_model(root: Node, color: Color) -> void:
    # Monster Pickup uses a shared palette texture: remap only the body texels
    # (the orange body color and its yellow shade variants) to the paint color,
    # keeping tires/windows/lights untouched. Shading is preserved by scaling
    # the target color by each texel's luminance relative to the base orange.
    var tex := load("res://models/monster_monster_orange_palette.png") as Texture2D
    if tex == null: return
    var img := tex.get_image()
    img.convert(Image.FORMAT_RGBA8)
    var body_rgb := [[255, 122, 18], [255, 174, 26], [255, 194, 26], [255, 210, 31]]
    var base_lum := 0.299 * 255 + 0.587 * 122 + 0.114 * 18
    for y in range(img.get_height()):
        for x in range(img.get_width()):
            var p := img.get_pixel(x, y)
            for b in body_rgb:
                if p.r8 == b[0] and p.g8 == b[1] and p.b8 == b[2]:
                    var lum := 0.299 * p.r8 + 0.587 * p.g8 + 0.114 * p.b8
                    var s: float = clamp(lum / base_lum, 0.0, 1.3)
                    img.set_pixel(x, y, Color(min(color.r * s, 1.0), min(color.g * s, 1.0), min(color.b * s, 1.0), 1.0))
                    break
    var new_tex := ImageTexture.create_from_image(img)
    var stack: Array = [root]
    while not stack.is_empty():
        var cur: Node = stack.pop_back()
        for c in cur.get_children(): stack.push_back(c)
        if cur is MeshInstance3D:
            var mi := cur as MeshInstance3D
            for si in range(mi.mesh.get_surface_count()):
                var m := mi.mesh.surface_get_material(si)
                if m is StandardMaterial3D and (m as StandardMaterial3D).resource_name == "toycar_palette":
                    var nm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
                    nm.albedo_texture = new_tex
                    nm.albedo_color = Color.WHITE
                    mi.set_surface_override_material(si, nm)

func recolor_atlas_model(root: Node, tex_path: String, color: Color) -> void:
    # GT Coupe uses a Quaternius atlas texture: remap only the gold body texels
    # to the paint color (luminance-scaled), keeping wheels/interior untouched.
    var new_tex: ImageTexture
    if atlas_cache.has(color):
        new_tex = atlas_cache[color]
    else:
        var tex := load(tex_path) as Texture2D
        if tex == null: return
        var img := tex.get_image()
        img.convert(Image.FORMAT_RGBA8)
        var base_lum := 0.299 * 158 + 0.587 * 115 + 0.114 * 29
        for y in range(img.get_height()):
            for x in range(img.get_width()):
                var p := img.get_pixel(x, y)
                if p.r8 > 100 and p.r8 > p.g8 and p.g8 > p.b8 and (p.r8 - p.b8) > 50 and p.g8 > 60:
                    var lum := 0.299 * p.r8 + 0.587 * p.g8 + 0.114 * p.b8
                    var s: float = clamp(lum / base_lum, 0.0, 1.25)
                    img.set_pixel(x, y, Color(min(color.r * s, 1.0), min(color.g * s, 1.0), min(color.b * s, 1.0), 1.0))
        new_tex = ImageTexture.create_from_image(img)
        atlas_cache[color] = new_tex
    var stack: Array = [root]
    while not stack.is_empty():
        var cur: Node = stack.pop_back()
        for c in cur.get_children(): stack.push_back(c)
        if cur is MeshInstance3D:
            var mi := cur as MeshInstance3D
            for si in range(mi.mesh.get_surface_count()):
                var m := mi.mesh.surface_get_material(si)
                if m is StandardMaterial3D and (m as StandardMaterial3D).resource_name == "Atlas":
                    var nm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
                    nm.albedo_texture = new_tex
                    nm.albedo_color = Color.WHITE
                    mi.set_surface_override_material(si, nm)

func mk_player(fname: String, vol: float) -> AudioStreamPlayer:
    var p := AudioStreamPlayer.new()
    var s := load("res://audio/" + fname) as AudioStreamWAV
    if s != null:
        p.stream = s
    p.volume_db = vol
    add_child(p)
    return p

func build_audio() -> void:
    music_player = mk_player("music.wav", -17.0)
    var ms := music_player.stream as AudioStreamWAV
    if ms != null:
        ms.loop_mode = AudioStreamWAV.LOOP_FORWARD
        ms.loop_begin = 0
        ms.loop_end = int(ms.get_length() * ms.mix_rate)
    engine_player = mk_player("engine.wav", -13.0)
    var es := engine_player.stream as AudioStreamWAV
    if es != null:
        es.loop_mode = AudioStreamWAV.LOOP_FORWARD
        es.loop_begin = 0
        es.loop_end = int(es.get_length() * es.mix_rate)
    for n in ["coin", "crash", "nitro", "nearmiss", "click", "horn"]:
        au[n] = mk_player(n + ".wav", -9.0)
    apply_audio()
    if opt_music and music_player != null:
        music_player.play()

func play_sfx(n: String) -> void:
    if not opt_sfx: return
    if au.has(n):
        (au[n] as AudioStreamPlayer).play()

func apply_audio() -> void:
    if music_player != null:
        music_player.volume_db = -17.0 + float(music_vol - 80) * 0.25
    if engine_player != null:
        engine_player.volume_db = -13.0 + float(sfx_vol - 80) * 0.25
    for k in au.keys():
        (au[k] as AudioStreamPlayer).volume_db = -9.0 + float(sfx_vol - 80) * 0.25
    if music_player != null:
        music_player.stream_paused = not opt_music
        if opt_music and not music_player.playing:
            music_player.play()
    if engine_player != null and not opt_sfx and engine_player.playing:
        engine_player.stop()

func apply_gfx() -> void:
    if sun != null:
        sun.shadow_enabled = opt_gfx > 0
        sun.shadow_blur = 1.6 if opt_gfx == 2 else 1.0
    if world_env != null and world_env.environment != null:
        world_env.environment.glow_enabled = opt_gfx > 0

func make_asphalt_texture() -> Texture2D:
    var img := Image.create(512, 512, false, Image.FORMAT_RGB8)
    img.fill(Color(0.055, 0.055, 0.07))
    # darker wheel-track bands where traffic actually drives (lanes at +-1.2/+-3.6, wheels +-0.8)
    for wx in [-4.4, -2.8, -2.0, -0.4, 0.4, 2.0, 2.8, 4.4]:
        var cx := int((wx + 4.8) / 9.6 * 512.0)
        for px in range(maxi(0, cx - 15), mini(511, cx + 15)):
            var fall := 1.0 - absf(float(px - cx)) / 15.0
            for py in range(512):
                var c := img.get_pixel(px, py)
                var k := 1.0 - 0.30 * fall
                img.set_pixel(px, py, Color(c.r * k, c.g * k, c.b * k))
    # worn patches
    for i in range(26):
        var bx := rng.randi_range(0, 470)
        var by := rng.randi_range(0, 470)
        var bw := rng.randi_range(18, 42)
        var bh := rng.randi_range(24, 60)
        var k := rng.randf_range(0.84, 1.14)
        for px in range(bx, mini(511, bx + bw)):
            for py in range(by, mini(511, by + bh)):
                var c := img.get_pixel(px, py)
                img.set_pixel(px, py, Color(c.r * k, c.g * k, c.b * k))
    for i in range(16000):
        var g := rng.randf_range(0.05, 0.30)
        img.set_pixel(rng.randi_range(0, 511), rng.randi_range(0, 511), Color(g, g, g * 1.15))
    return ImageTexture.create_from_image(img)

func build_player() -> void:
    refresh_player_model()

func baked_cyl(r: float, h: float, segs: int, m: Material) -> ArrayMesh:
    var st := SurfaceTool.new()
    st.set_material(m)
    var cm := CylinderMesh.new()
    cm.top_radius = r
    cm.bottom_radius = r
    cm.height = h
    cm.radial_segments = segs
    st.append_from(cm, 0, Transform3D(Basis(Vector3(0, 0, 1), PI / 2.0), Vector3.ZERO))
    return st.commit()

func add_wheel_set(parent: Node3D, wp: Vector3) -> void:
    var parts: Array = []
    parts.append([baked_cyl(0.31, 0.26, 20, mat(Color(0.04, 0.04, 0.05), 0.0, 0.95)), Vector3.ZERO])
    parts.append([baked_cyl(0.185, 0.28, 14, mat(Color(0.78, 0.80, 0.84), 0.85, 0.35)), Vector3.ZERO])
    var out_x: float = 0.15 if wp.x > 0.0 else -0.15
    for ang in [0.0, PI / 2.0]:
        var bm := BoxMesh.new()
        bm.size = Vector3(0.03, 0.33, 0.055)
        bm.material = mat(Color(0.16, 0.16, 0.19), 0.5, 0.5)
        var bst := SurfaceTool.new()
        bst.set_material(bm.material)
        bst.append_from(bm, 0, Transform3D(Basis(Vector3(1, 0, 0), ang), Vector3(out_x, 0, 0)))
        parts.append([bst.commit(), Vector3.ZERO])
    for p in parts:
        var wmi := MeshInstance3D.new()
        wmi.name = "wheel_pro"
        wmi.mesh = p[0]
        wmi.position = wp
        parent.add_child(wmi)

func refresh_player_model(idx: int = -1) -> void:
    if player != null:
        player.hide()
        player.queue_free()
    var ci: int = sel_car if idx < 0 else idx
    var info: Dictionary = PLAYER_MODELS[ci]
    player_hl = float(info.get("len", 4.35)) * 0.5
    player_phw = float(info.get("phw", 1.0))
    player = instance_model(info["f"], info["len"], info["wid"])
    var col: Color = CAR_PAINTS[ci][clampi(paint_idx, 0, 2)]
    if info.get("palette", false):
        recolor_palette_model(player, col)
    elif info.get("atlas", false):
        recolor_atlas_model(player, "res://models/gt_coupe_Zombie_Atlas.png", col)
    elif info["mat"] != "":
        recolor_model(player, info["mat"], col, float(info.get("pmetal", -1.0)), float(info.get("prough", -1.0)))
        if info.has("mat2"):
            recolor_model(player, info["mat2"], col.darkened(0.15))
    player.position = Vector3(player_x, 0, 0)
    if state == "cars":
        player.position = Vector3(0.4, 0.12, 1.55) + SHOW_OFF[ci]
    elif state == "garage":
        player.position = Vector3(0.2, 0.12, 1.25) + SHOW_OFF[ci]
    add_child(player)
    if state in ["cars", "garage", "welcome"] and info.get("bike", false):
        player.scale = Vector3.ONE * 1.35
    flames.clear()
    var fmat := StandardMaterial3D.new()
    fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    fmat.albedo_color = Color(0.25, 0.55, 1.0, 0.85)
    fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    fmat.emission_enabled = true
    fmat.emission = Color(0.3, 0.6, 1.0)
    fmat.emission_energy_multiplier = 2.5
    var flame_xs: Array = [0.14] if info.get("bike", false) else [-0.5, 0.5]
    var flame_z: float = 1.3 if info.get("bike", false) else 2.6
    var flame_y: float = 0.30 if info.get("bike", false) else 0.34
    for fx in flame_xs:
        var fl := MeshInstance3D.new()
        var cm := CylinderMesh.new()
        cm.top_radius = 0.0
        cm.bottom_radius = 0.15
        cm.height = 0.95
        cm.radial_segments = 10
        fl.mesh = cm
        fl.material_override = fmat
        fl.rotation_degrees.x = 90.0
        fl.position = Vector3(fx, flame_y, flame_z)
        fl.visible = false
        player.add_child(fl)
        flames.append(fl)
    headlight_nodes.clear()
    var hl_disc_mat := mat(Color(1.0, 0.96, 0.85), 0.0, 0.3, 2.5)
    var hl_xs: Array = [0.0] if info.get("bike", false) else [-0.55, 0.55]
    for hx in hl_xs:
        var hd := MeshInstance3D.new()
        var hc := CylinderMesh.new()
        hc.top_radius = 0.09
        hc.bottom_radius = 0.09
        hc.height = 0.04
        hc.radial_segments = 10
        hd.mesh = hc
        hd.material_override = hl_disc_mat
        hd.rotation_degrees.x = 90.0
        hd.position = Vector3(hx, 0.55, -1.02) if info.get("bike", false) else Vector3(hx, 0.52, -2.12)
        hd.visible = false
        player.add_child(hd)
        headlight_nodes.append(hd)
    var hl_spot := SpotLight3D.new()
    hl_spot.position = Vector3(0, 0.7, -1.05) if info.get("bike", false) else Vector3(0, 0.75, -2.0)
    hl_spot.rotation_degrees.x = -7.0
    hl_spot.light_color = Color(1.0, 0.95, 0.82)
    hl_spot.light_energy = 2.2
    hl_spot.spot_range = 20.0
    hl_spot.spot_angle = 34.0
    hl_spot.visible = false
    player.add_child(hl_spot)
    headlight_nodes.append(hl_spot)
    var has_wheels := false
    var stack0: Array = [player]
    while not stack0.is_empty():
        var cur0: Node = stack0.pop_back()
        for c0 in cur0.get_children(): stack0.push_back(c0)
        if cur0 != player and cur0 is MeshInstance3D and cur0.name.to_lower().contains("wheel"):
            has_wheels = true
    if not has_wheels and not info.get("bike", false):
        for wp in [Vector3(-0.90, 0.31, -1.28), Vector3(0.90, 0.31, -1.28), Vector3(-0.90, 0.31, 1.02), Vector3(0.90, 0.31, 1.02)]:
            add_wheel_set(player, wp)
    wheel_nodes.clear()
    var found_wheels: Array = []
    var stack2: Array = [player]
    while not stack2.is_empty():
        var cur2: Node = stack2.pop_back()
        for c2 in cur2.get_children(): stack2.push_back(c2)
        if cur2 != player and cur2 is MeshInstance3D and cur2.name.to_lower().contains("wheel"):
            found_wheels.append(cur2)
    # Wheels are spun in place by rotating each wheel mesh's own transform
    # around its geometry center (no reparenting: that broke models whose
    # wheel nodes carry their own scale, e.g. the GT coupe's x100 nodes).
    for wnode in found_wheels:
        var mi := wnode as MeshInstance3D
        wheel_nodes.append({"mi": mi, "ot": mi.transform, "c": mi.get_aabb().get_center()})

func browse_car(d: int) -> void:
    show_car = clampi(show_car + d, 0, CAR_NAMES.size() - 1)
    refresh_player_model(show_car)
    refresh_labels()

func car_action_pressed() -> void:
    if owned[show_car]:
        sel_car = show_car
    elif bank >= CAR_PRICE[show_car]:
        bank -= CAR_PRICE[show_car]
        owned[show_car] = true
        sel_car = show_car
    else:
        return
    set_car_paint()
    save_game()
    if flow_mode:
        show_screen("maps")
    else:
        refresh_labels()

func set_car_paint() -> void:
    refresh_player_model()

func apply_map(idx: int) -> void:
    sel_map = idx
    var env := world_env.environment
    if idx == 0 and sky_pano_res != null:
        env.sky = sky_pano_res
    elif idx == 3 and sky_pano_night_res != null:
        env.sky = sky_pano_night_res
    elif idx == 1 and sky_pano_mtn_res != null:
        env.sky = sky_pano_mtn_res
    elif idx == 2 and sky_pano_desert_res != null:
        env.sky = sky_pano_desert_res
    elif idx == 4 and sky_pano_village_res != null:
        env.sky = sky_pano_village_res
    else:
        env.sky = sky_proc_res
        var sky_mat: ProceduralSkyMaterial = env.sky.sky_material
        sky_mat.sky_top_color = SKY_TOP[idx]
        sky_mat.sky_horizon_color = SKY_HOR[idx]
        sky_mat.ground_horizon_color = SKY_HOR[idx]
    env.fog_light_color = Color(0.34, 0.47, 0.68) if idx == 0 else SKY_HOR[idx]
    env.fog_density = 0.008 if idx == 3 else (0.0016 if idx == 0 else (0.0035 if idx == 1 else (0.004 if idx in [2, 4] else 0.007)))
    if road_mat_ref != null:
        road_mat_ref.roughness = 0.45 if idx == 3 else 0.95
    env.ambient_light_energy = 0.80 if idx == 3 else (0.33 if idx == 0 else 0.38)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if idx == 0 else Environment.AMBIENT_SOURCE_BG
    if idx == 0:
        env.ambient_light_color = Color(0.34, 0.41, 0.55)
    env.adjustment_enabled = idx == 0
    if idx == 0:
        env.adjustment_brightness = 0.99
        env.adjustment_contrast = 1.07
        env.adjustment_saturation = 1.24
    sun.light_color = Color(0.78, 0.84, 1.0) if idx == 3 else (Color(1.0, 0.98, 0.94) if idx == 0 else Color(1.0, 0.84, 0.68))
    sun.light_energy = 0.9 if idx == 3 else (1.16 if idx == 0 else 1.1)
    sun.shadow_blur = 1.6 if idx == 0 else 1.0
    sun.shadow_opacity = 0.78 if idx == 0 else 1.0
    var road_tints := [
        Color(0.070, 0.072, 0.084), Color(0.068, 0.068, 0.076),
        Color(0.095, 0.075, 0.064), Color(0.046, 0.051, 0.071),
        Color(0.056, 0.065, 0.061)
    ]
    for seg in segments:
        var road: MeshInstance3D = seg.get_node("road")
        (road.material_override as StandardMaterial3D).albedo_color = road_tints[idx]
        var g: MeshInstance3D = seg.get_node("ground")
        if g.material_override is StandardMaterial3D:
            var gm := g.material_override as StandardMaterial3D
            gm.albedo_color = GROUND_C[idx]
            if idx == 1 and grass_tex != null:
                gm.albedo_texture = grass_tex
                gm.uv1_scale = Vector3(60, 5, 1)
                gm.albedo_color = Color(0.85, 0.90, 0.80)
            elif idx == 2 and sand_tex != null:
                gm.albedo_texture = sand_tex
                gm.uv1_scale = Vector3(60, 5, 1)
                gm.albedo_color = Color(0.98, 0.94, 0.86)
            elif idx == 4 and grass_tex != null:
                gm.albedo_texture = grass_tex
                gm.uv1_scale = Vector3(60, 5, 1)
                gm.albedo_color = Color(0.88, 0.92, 0.82)
            else:
                gm.albedo_texture = null
                gm.uv1_scale = Vector3(1, 1, 1)
        build_side_objects(seg)

func start_race() -> void:
    races_played += 1
    bank_live_race()
    for t in traffic: t.node.queue_free()
    for c in coin_list: c.queue_free()
    for i in range(segments.size()):
        (segments[i] as Node3D).position.z = 10.0 - i * SEG_LEN
    for i in range(4):
        build_side_objects(segments[i], true)
    traffic.clear()
    coin_list.clear()
    speed = 0.0
    dist = 0.0
    coins = 0
    score = 0
    active_touches.clear()
    gas_held = false
    brake_held = false
    steer = 0.0
    nitro_on = false
    near_miss = 0
    nm_points = 0
    nm_combo = 0
    nm_best = 0
    nm_combo_t = 0.0
    new_best = false
    map_best_hit = false
    shield_used = false
    surv_flag = false
    race_time = 0.0
    max_spd = 0.0
    nitro = 100.0
    nitro_lock = false
    nitro_used = 0.0
    player_x = -1.2
    player.position.x = -1.2
    player.position.y = 0.0
    player.position.z = 0.0
    player.scale = Vector3.ONE
    player.rotation = Vector3.ZERO
    prev_speed = 0.0
    prev_boost = false
    if engine_player != null and opt_sfx:
        engine_player.pitch_scale = 0.55
        engine_player.volume_db = -19.0 + float(sfx_vol - 80) * 0.25
        engine_player.play()
    spawn_t = 2.0
    coin_t = 1.0
    race_live = true
    next_mile = 500.0
    countdown = 3.4
    count_stage = -1
    best_flag = false
    hist.clear()
    hist_t = 0.0
    for g in review_ghosts: (g as Node).queue_free()
    review_ghosts.clear()
    review_nodes.clear()
    review_active = false
    Engine.time_scale = 1.0
    state = "race"
    show_screen("hud")
    camera.position = Vector3(player_x * 0.55, 3.1, 7.6)
    camera.fov = 68.0
    camera.look_at(Vector3(player_x * 0.8, 0.8, -8), Vector3.UP)
    player.visible = true
    update_headlights()

func build_review() -> void:
    var s := mk_screen("review", Color(0, 0, 0, 0))
    panel(s, Vector2(24, 18), Vector2(346, 85))
    var t := mk_lbl("CRASH REVIEW", 36, Color(0.98, 0.80, 0.08))
    display_font(t)
    t.position = Vector2(38, 24)
    t.size = Vector2(440, 50)
    t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    s.add_child(t)
    var st := mk_lbl("SLOW MOTION REPLAY", 20, Color(0.85, 0.90, 0.97))
    st.position = Vector2(38, 70)
    st.size = Vector2(440, 30)
    st.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    s.add_child(st)
    var rtrack := ColorRect.new()
    rtrack.color = Color(1, 1, 1, 0.18)
    rtrack.position = Vector2(28, 655)
    rtrack.size = Vector2(VW - 310, 6)
    rtrack.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(rtrack)
    hud["rev_bar"] = ColorRect.new()
    hud["rev_bar"].color = C_GOLD
    hud["rev_bar"].position = Vector2(28, 655)
    hud["rev_bar"].size = Vector2(0, 6)
    hud["rev_bar"].mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(hud["rev_bar"])
    var sk := mk_btn("SKIP >>", C_PANEL, 210, 62)
    style_angled_action(sk)
    display_font(sk)
    sk.add_theme_font_size_override("font_size", 22)
    sk.position = Vector2(VW - 242, 620)
    sk.pressed.connect(func() -> void: finish_review())
    s.add_child(sk)

func start_review() -> void:
    while hist.size() > 21: hist.pop_front()
    Engine.time_scale = 1.0
    review_active = true
    review_t = 0.0
    review_nodes.clear()
    for g in review_ghosts: (g as Node).queue_free()
    review_ghosts.clear()
    var live := {}
    for t in traffic:
        live[int(t.get("uid", -1))] = t.node
    var need := {}
    for snap in hist:
        for e in snap[3]:
            need[int(e[0])] = int(e[1])
    for uid in need.keys():
        if live.has(uid):
            review_nodes[uid] = live[uid]
        else:
            var tinfo: Dictionary = TRAFFIC_MODELS[need[uid]]
            var g: Node3D
            if bool(tinfo.get("bike", false)):
                g = instance_model(tinfo["f"], 0.83)
                g.rotation.y = -PI / 2
            else:
                g = instance_model(tinfo["f"], tinfo["len"], float(tinfo.get("wid", -1.0)))
                g.scale.y *= float(tinfo.get("hs", 1.0))
            add_child(g)
            review_ghosts.append(g)
            review_nodes[uid] = g
    for c in coin_list: c.visible = false
    cam_shake = 0.0
    show_screen("review")

func update_review(delta: float) -> void:
    if hist.size() < 2:
        finish_review()
        return
    review_t += delta
    var span: float = float(hist.size() - 1) * 0.05
    var rt: float = minf(review_t * 0.5, span)
    if hud.has("rev_bar"):
        (hud["rev_bar"] as ColorRect).size.x = (VW - 310.0) * clampf(rt / span, 0.0, 1.0)
    if review_t >= span * 2.0 + 0.4:
        finish_review()
        return
    var fi: float = rt / 0.05
    var i0: int = clampi(int(fi), 0, hist.size() - 2)
    var fr: float = fi - float(i0)
    var s0: Array = hist[i0]
    var s1: Array = hist[i0 + 1]
    player_x = lerpf(float(s0[0]), float(s1[0]), fr)
    player.position = Vector3(player_x, 0.0, 0.0)
    var sti: float = lerpf(float(s0[1]), float(s1[1]), fr)
    player.rotation.z = -sti * 0.045 * (2.6 if PLAYER_MODELS[sel_car].get("bike", false) else 1.0)
    player.rotation.y = -sti * 0.06
    player.rotation.x = 0.0
    var spd: float = lerpf(float(s0[2]), float(s1[2]), fr)
    var mv: float = spd * delta * 0.5 if rt < span else 0.0
    for seg in segments:
        seg.position.z += mv
        if seg.position.z >= SEG_LEN:
            seg.position.z -= SEG_LEN * SEG_COUNT
            build_side_objects(seg)
    var m1 := {}
    for e in s1[3]: m1[int(e[0])] = e
    var seen := {}
    for e in s0[3]:
        var uid: int = int(e[0])
        seen[uid] = true
        if not review_nodes.has(uid): continue
        var nd: Node3D = review_nodes[uid]
        nd.visible = true
        if m1.has(uid):
            var e2: Array = m1[uid]
            nd.position.x = lerpf(float(e[2]), float(e2[2]), fr)
            nd.position.z = lerpf(float(e[3]), float(e2[3]), fr)
        else:
            nd.position.x = float(e[2])
            nd.position.z = float(e[3])
    for uid in m1.keys():
        if not seen.has(uid) and review_nodes.has(uid):
            var nd2: Node3D = review_nodes[uid]
            nd2.visible = true
            nd2.position.x = float(m1[uid][2])
            nd2.position.z = float(m1[uid][3])
    for uid in review_nodes.keys():
        if not seen.has(uid) and not m1.has(uid):
            (review_nodes[uid] as Node3D).visible = false
    var p: float = clampf(rt / maxf(span, 0.01), 0.0, 1.0)
    var off := Vector3(lerpf(4.2, 6.4, p), lerpf(1.5, 2.1, p), lerpf(-5.4, -0.6, p))
    camera.position = camera.position.lerp(Vector3(player_x, 0, 0) + off, minf(delta * 3.0, 1.0))
    var focus := Vector3(player_x, 0.8, -1.8)
    if p > 0.55 and review_nodes.has(review_impact_uid):
        var impact_car: Node3D = review_nodes[review_impact_uid]
        if impact_car.visible:
            focus = focus.lerp(impact_car.position + Vector3.UP * 0.8, 0.52)
    camera.look_at(focus, Vector3.UP)
    camera.fov = lerpf(camera.fov, 43.0 if p > 0.65 else 58.0, minf(delta * 5.0, 1.0))

func finish_review() -> void:
    if not review_active: return
    review_active = false
    for g in review_ghosts: (g as Node).queue_free()
    review_ghosts.clear()
    review_nodes.clear()
    state = "over"
    show_screen("results")

func end_race(impact_uid: int) -> void:
    review_impact_uid = impact_uid
    race_live = false
    state = "over"
    if opt_vib: Input.vibrate_handheld(300)
    cam_shake = 0.7
    play_sfx("crash")
    Engine.time_scale = 0.22
    get_tree().create_timer(0.55, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)
    if engine_player != null: engine_player.stop()
    if sparks != null:
        sparks.position = Vector3(player_x, 0.7, -0.6)
        sparks.restart()
    var gained := int(coins * BANK_PER_PICKUP * map_reward())
    bank += gained
    score = int(dist) + coins * COIN_SCORE + nm_points
    new_best = score > high and score > 0
    if score > high: high = score
    tot_dist += dist
    tot_coins += coins
    tot_nearmiss += near_miss
    tot_nitro += nitro_used
    add_day_stats()
    add_week_stats()
    best_speed = max(best_speed, int(max_spd * 3.6))
    best_survive = max(best_survive, race_time)
    best_dist = maxf(best_dist, dist)
    map_best_hit = score > int(map_best[sel_map]) and score > 0
    if map_best_hit: map_best[sel_map] = score
    save_game()
    var cta: Array = []
    for t in traffic:
        var cn: Node3D = t.node
        cta.append([int(t.get("uid", -1)), int(t.get("mi", 0)), cn.position.x, cn.position.z])
    var csi: float = tilt_steer if opt_tilt else steer
    hist.append([player_x, csi, speed, cta])
    if opt_review and hist.size() >= 30:
        start_review()
    else:
        show_screen("results")

func spawn_traffic() -> void:
    if traffic.size() >= 16: return
    var lanes: Array = [-3.6, -1.2, 1.2, 3.6]
    var blocked := {}
    for t in traffic:
        var tn: Node3D = t.node
        if tn.position.z < -100.0:
            blocked[tn.position.x] = true
    var free_lanes: Array = []
    for lx in lanes:
        if not blocked.has(lx):
            free_lanes.append(lx)
    if free_lanes.is_empty():
        return
    var lane_x: float = free_lanes[rng.randi_range(0, free_lanes.size() - 1)]
    var mi: int = rng.randi_range(0, TRAFFIC_MODELS.size() - 1)
    if float(TRAFFIC_MODELS[mi].get("len", 0.0)) > 9.0 and rng.randf() < 0.65:
        mi = rng.randi_range(0, TRAFFIC_MODELS.size() - 2) # bus (last entry) rare rakho
    var tinfo: Dictionary = TRAFFIC_MODELS[mi]
    var is_bike: bool = bool(tinfo.get("bike", false))
    var c: Node3D
    if is_bike:
        c = instance_model(tinfo["f"], 0.83)
        c.rotation.y = -PI / 2
    else:
        c = instance_model(tinfo["f"], tinfo["len"], float(tinfo.get("wid", -1.0)))
        c.scale.y *= float(tinfo.get("hs", 1.0))
    c.position = Vector3(lane_x, 0, -170.0)
    add_child(c)
    var ramp: float = minf(dist / 1200.0, 1.0) * 4.0
    var tspd: float = rng.randf_range(9.0 + ramp, 15.0 + ramp) + (3.0 if is_bike else 0.0)
    traffic.append({"node": c, "speed": tspd, "passed": false, "tx": -999.0, "cd": rng.randf_range(5.0, 14.0), "hw": float(tinfo.get("hw", 1.0)), "hl": (0.9 if is_bike else float(tinfo["len"]) * 0.48), "bike": is_bike, "ph": rng.randf_range(0.0, 6.28), "bx": 0.0, "mi": mi, "uid": traffic_uid})
    traffic_uid += 1
    if is_bike and c.get_child_count() > 0:
        traffic[traffic.size() - 1]["bx"] = (c.get_child(0) as Node3D).position.x

func add_coin(lane_x: float, z: float) -> void:
    var n := Node3D.new()
    var gold := mat(Color(1.0, 0.78, 0.08), 0.7, 0.25, 0.45)
    var disc := cyl(n, 0.40, 0.20, Vector3.ZERO, gold, 0.0)
    disc.rotation.x = PI / 2
    var core := cyl(n, 0.25, 0.26, Vector3.ZERO, mat(Color(1.0, 0.88, 0.30), 0.8, 0.2, 0.5), 0.0)
    core.rotation.x = PI / 2
    n.position = Vector3(lane_x, 1.0, z)
    add_child(n)
    coin_list.append(n)

func spawn_coin() -> void:
    var free_l: Array = []
    for lx in [-3.6, -1.2, 1.2, 3.6]:
        var blocked := false
        for t in traffic:
            var tn: Node3D = t.node
            if absf(tn.position.x - lx) < 1.2 and tn.position.z > -195.0 and tn.position.z < -155.0:
                blocked = true
        if not blocked:
            free_l.append(lx)
    if free_l.is_empty():
        return
    var lane_x: float = free_l[rng.randi_range(0, free_l.size() - 1)]
    if rng.randf() < 0.45:
        for k in range(4):
            add_coin(lane_x, -170.0 - k * 6.0)
    else:
        add_coin(lane_x, -170.0)

func control_at(pos: Vector2) -> String:
    for k in hud_controls.keys():
        var b := hud_controls[k] as Button
        if not b.visible: continue
        if b.get_global_rect().has_point(pos):
            return k
    return ""

func sync_touch_flags() -> void:
    gas_held = active_touches.values().has("race")
    brake_held = active_touches.values().has("brake")
    nitro_on = active_touches.values().has("nitro")
    steer = (1.0 if active_touches.values().has("steer_r") else 0.0) + (-1.0 if active_touches.values().has("steer_l") else 0.0)
    for k in hud_controls.keys():
        (hud_controls[k] as Button).set_pressed_no_signal(active_touches.values().has(k))

func _input(event: InputEvent) -> void:
    if state == "welcome":
        if (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed):
            show_screen("menu")
        return
    if state == "cars" or state == "garage":
        if event is InputEventScreenTouch:
            var t2 := event as InputEventScreenTouch
            var cpos3 := get_viewport().canvas_transform.affine_inverse() * t2.position
            if t2.pressed:
                if Rect2(230, 80, VW - 460, 400).has_point(cpos3):
                    orbit_touch = t2.index
                    manual_yaw = player.rotation.y
                    drag_idle = 3.0
            elif orbit_touch == t2.index:
                orbit_touch = -1
        elif event is InputEventScreenDrag:
            var dr2 := event as InputEventScreenDrag
            if dr2.index == orbit_touch:
                manual_yaw -= dr2.relative.x * 0.01
                manual_pitch = clampf(manual_pitch + dr2.relative.y * 0.006, -0.35, 0.65)
                drag_idle = 3.0
        return
    if state != "race": return
    if event is InputEventScreenTouch:
        var t := event as InputEventScreenTouch
        var cpos := get_viewport().canvas_transform.affine_inverse() * t.position
        if t.pressed:
            if Rect2(VW - 96, 0, 96, 76).has_point(cpos):
                state = "pause"
                show_screen("pause")
                return
            active_touches[t.index] = control_at(cpos)
            if active_touches[t.index] == "horn" and horn_cd <= 0.0:
                play_sfx("horn")
                horn_cd = 0.45
        else:
            active_touches.erase(t.index)
        sync_touch_flags()
    elif event is InputEventScreenDrag:
        var dr := event as InputEventScreenDrag
        if active_touches.has(dr.index):
            var cpos2 := get_viewport().canvas_transform.affine_inverse() * dr.position
            active_touches[dr.index] = control_at(cpos2)
            sync_touch_flags()

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        if state == "review":
            finish_review()
        elif state == "race":
            state = "pause"
            show_screen("pause")
        elif state == "pause":
            state = "race"
            show_screen("hud")
        elif state in ["garage", "cars", "maps", "missions", "settings", "results", "over", "welcome", "daily"]:
            show_screen("menu")
        elif state == "menu":
            var now_ms := Time.get_ticks_msec()
            if now_ms - last_back_ms < 2000:
                get_tree().quit()
            else:
                last_back_ms = now_ms
                if hud.has("exit_toast"):
                    hud["exit_toast"].visible = true
                    exit_toast_t = 2.0
        else:
            get_tree().quit()
    elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
        if state == "race":
            state = "pause"
            show_screen("pause")

func _process(delta: float) -> void:
    delta = minf(delta, 0.05)
    if (sel_map == 0 or sel_map == 3) and (state == "race" or state == "pause"):
        var tnow := Time.get_ticks_msec() * 0.001
        for sm in sea_mats:
            (sm as StandardMaterial3D).uv1_offset.x = fmod(tnow * 0.008, 1.0)
        var alive: Array = []
        for pn in palm_nodes:
            if is_instance_valid(pn):
                alive.append(pn)
                (pn as Node3D).rotation.z = sin(tnow * 0.9 + float((pn as Node).get_instance_id() % 17)) * 0.013
        if palm_nodes.size() > 90:
            palm_nodes = alive
    if screens.has("results") and screens["results"].visible and res_shown < float(res_target):
        res_shown = minf(float(res_target), res_shown + delta * (float(res_target) * 1.6 + 240.0))
        if hud.has("res_score"):
            hud["res_score"].text = format_number(int(res_shown))
    if streaks != null:
        streaks.emitting = state == "race" and (speed > 38.0 or (nitro_on and nitro > 0.0))
        if smoke != null:
            smoke.emitting = state == "race" and brake_held and speed > 20.0
            smoke.position = Vector3(player_x, 0.3, 1.8)
    if horn_cd > 0.0:
        horn_cd -= delta
    if resume_hint_t > 0.0:
        resume_hint_t -= delta
    if exit_toast_t > 0.0:
        exit_toast_t -= delta
        if exit_toast_t <= 0.0 and hud.has("exit_toast"):
            hud["exit_toast"].visible = false
    if hud.has("fps_lbl") and (hud["fps_lbl"] as Label).visible:
        fps_t += delta
        if fps_t >= 0.5:
            fps_t = 0.0
            hud["fps_lbl"].text = "FPS %d" % Engine.get_frames_per_second()
    if nm_pop_t > 0.0:
        nm_pop_t -= delta
        if hud.has("nm_pop"):
            hud["nm_pop"].modulate.a = clamp(nm_pop_t / 1.2, 0.0, 1.0)
            hud["nm_pop"].visible = nm_pop_t > 0.0
    if state == "welcome" and w_tap != null:
        var bob := sin(Time.get_ticks_msec() / 500.0) * 0.12
        w_title.position.y = 4.20 + bob
        w_sub.position.y = 3.30 + bob
        if w_tag != null: w_tag.position.y = 2.45 + bob
    if drag_idle > 0.0:
        drag_idle -= delta
    if state == "review":
        update_review(delta)
    if state == "menu" or state == "garage" or state == "cars" or state == "welcome":
        if state == "welcome":
            camera.fov = 42.0
            camera.h_offset = 0.0
            camera.v_offset = 0.0
            camera.position = Vector3(5.4, 1.85, -5.8)
            camera.look_at(Vector3(0, 0.8, 0), Vector3.UP)
            player.rotation.y += delta * 0.38
        elif state == "menu":
            # Menu uses its baked hero artwork.
            camera.fov = 55.0
            camera.v_offset = 0.0
            camera.position = Vector3(5.4, 1.85, -5.8)
            camera.look_at(Vector3(0, 0.8, 0), Vector3.UP)
            camera.h_offset = -1.5
            player.rotation.y += delta * 0.45
        else:
            # Garage/Showroom: graphics-pass composition — dedicated framing,
            # softer preview lighting and a soft contact shadow under the car.
            var inspecting := drag_idle > 0.0
            var in_garage := state == "garage"
            var target := player.position + Vector3(0, 0.76, 0)
            camera.fov = lerpf(35.0, 32.0, clampf((VW - 1280.0) / 320.0, 0.0, 1.0)) if in_garage else 34.0
            camera.position = target + Vector3(5.7, 1.35 + (manual_pitch * 1.6 if inspecting else 0.0), -6.3)
            camera.look_at(target, Vector3.UP)
            var viewport_size := get_viewport().get_visible_rect().size
            var desired_center := Vector2((VW - 500.0) * 0.5 if in_garage else (VW - 370.0) * 0.5, 303.0 if in_garage else 310.0)
            var units_per_pixel := 2.0 * camera.position.distance_to(target) * tan(deg_to_rad(camera.fov * 0.5)) / viewport_size.y
            camera.h_offset = (viewport_size.x * 0.5 - desired_center.x) * units_per_pixel
            camera.v_offset = (desired_center.y - viewport_size.y * 0.5) * units_per_pixel
            if inspecting:
                player.rotation.y = manual_yaw
            else:
                player.rotation.y += delta * (0.18 if in_garage else 0.28)
            if not in_garage:
                platform.position = player.position - Vector3(0, 0.06, 0)
                plat_ring.position = player.position - Vector3(0, 0.081, 0)
            if preview_shadow != null:
                var shadow_height := -0.025 if in_garage else 0.002
                preview_shadow.position = player.position + Vector3(0, shadow_height, 0)
                preview_shadow.rotation.y = player.rotation.y
        player.rotation.z = 0.0
        player.rotation.x = 0.0
        return
    if state == "review":
        return
    if state != "race":
        camera.position = Vector3(player_x * 0.55, 3.1, 7.6)
        if cam_shake > 0.0:
            cam_shake -= delta
            camera.position += Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0) * cam_shake * 0.3
        camera.look_at(Vector3(player_x * 0.8, 0.8, -8), Vector3.UP)
        return
    if countdown <= 0.7:
        race_time += delta
    if race_time >= 90.0 and not surv_flag:
        surv_flag = true
        check_week_reset()
        wk_surv += 1
    if nm_combo_t > 0.0:
        nm_combo_t -= delta
        if nm_combo_t <= 0.0: nm_combo = 0
    if countdown > 0.0:
        countdown -= delta
        var el: float = 3.4 - countdown
        var stg: int = 0 if el < 0.9 else (1 if el < 1.8 else (2 if el < 2.7 else 3))
        if stg != count_stage:
            count_stage = stg
            if stg == 3:
                for fn in get_tree().get_nodes_in_group("start_line"):
                    (fn as Node3D).visible = false
            if hud.has("count_lbl"):
                hud["count_lbl"].text = ["3", "2", "1", "GO!"][stg]
                hud["count_lbl"].visible = true
            play_sfx("nitro" if stg == 3 else "click")
        if countdown <= 0.0 and hud.has("count_lbl"):
            hud["count_lbl"].visible = false
        if countdown > 0.7:
            if engine_player != null:
                engine_player.pitch_scale = 0.55
                engine_player.volume_db = -19.0 + float(sfx_vol - 80) * 0.25
            var acc0 := Input.get_accelerometer()
            if countdown > 1.6 and acc0.length() > 5.0:
                tilt_center = atan2(acc0.y, acc0.x)
            refresh_hud()
            var ctgt := Vector3(player_x * 0.55, 3.1, 7.6)
            camera.position = camera.position.lerp(ctgt, minf(delta * 2.2, 1.0))
            camera.look_at(Vector3(player_x * 0.8, 0.8, -8), Vector3.UP)
            return
    var top: float = float(CAR_TOP[sel_car]) + float(upg[0]) * 1.2
    if not nitro_on:
        nitro_lock = false
    var nitro_active := nitro_on and not nitro_lock and nitro > 0.0
    if nitro_active:
        top *= 1.35
        nitro = max(0.0, nitro - 24.0 * delta)
        nitro_used += delta
        if nitro <= 0.0:
            nitro_lock = true
    else:
        nitro = min(100.0, nitro + 10.0 * delta)
    if gas_held or nitro_active:
        if speed < top:
            speed = min(top, speed + (9.0 + upg[3] * 0.9) * delta * (1.35 if nitro_active else 1.0))
        else:
            speed = maxf(top, speed - 16.0 * delta)
    elif brake_held:
        speed = max(0.0, speed - (34.0 + upg[2] * 3.0) * delta)
    else:
        speed = max(0.0, speed - 4.0 * delta)
    max_spd = max(max_spd, speed)
    if opt_tilt:
        var acc := Input.get_accelerometer()
        var raw := 0.0
        if tilt_test > -100.0:
            raw = tilt_test
        elif acc.length() > 5.0:
            var dang := wrapf(atan2(acc.y, acc.x) - tilt_center, -PI, PI)
            if absf(dang) > 1.25:
                tilt_center = atan2(acc.y, acc.x)
                dang = 0.0
            raw = clampf(dang / 0.22, -1.0, 1.0)
            if absf(raw) < 0.03: raw = 0.0
        tilt_steer = lerpf(tilt_steer, raw, minf(delta * 26.0, 1.0))
    else:
        tilt_steer = 0.0
    var steer_input := steer
    if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A): steer_input -= 1.0
    if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D): steer_input += 1.0
    if opt_tilt: steer_input = tilt_steer
    if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W): gas_held = true
    if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S): brake_held = true
    player_x = clamp(player_x + steer_input * (7.5 + upg[1] * 0.5) * delta * (0.35 + speed / max(top, 1.0) * 0.65), -4.1, 4.1)
    player.position.x = player_x
    player.rotation.z = -steer_input * 0.045 * (2.6 if PLAYER_MODELS[sel_car].get("bike", false) else 1.0)
    player.rotation.y = -steer_input * 0.06
    var accel: float = (speed - prev_speed) / maxf(delta, 0.001)
    prev_speed = speed
    player.rotation.x = clamp(-accel * 0.0016, -0.035, 0.05)
    var move := speed * delta
    dist += move
    if not best_flag and best_dist > 200.0 and dist >= best_dist:
        best_flag = true
        nm_pop_t = 1.6
        if hud.has("nm_pop"):
            hud["nm_pop"].text = "★ NEW BEST DISTANCE!"
            hud["nm_pop"].visible = true
    if dist >= next_mile:
        nm_pop_t = 1.2
        if hud.has("nm_pop"):
            hud["nm_pop"].text = "★ " + str(int(next_mile)) + " m!"
        next_mile += 500.0
    for seg in segments:
        seg.position.z += move
        if seg.position.z >= SEG_LEN:
            seg.position.z -= SEG_LEN * SEG_COUNT
            build_side_objects(seg)
    spawn_t -= delta
    if spawn_t <= 0.0 and speed > 6.0:
        spawn_traffic()
        spawn_t = MAP_DENS[sel_map] / max(speed, 8.0) * rng.randf_range(0.8, 1.3) * maxf(0.6, 1.0 - dist / 7000.0) * (1.45 - 0.45 * minf(dist / 1800.0, 1.0))
    coin_t -= delta
    if coin_t <= 0.0 and speed > 3.0:
        spawn_coin()
        coin_t = rng.randf_range(0.6, 1.3)
    var dead_t: Array = []
    for t in traffic:
        var n: Node3D = t.node
        var pz: float = n.position.z
        n.position.z += (speed - t.speed) * delta
        var tx: float = t.get("tx", -999.0)
        if tx > -100.0:
            var dxs: float = tx - n.position.x
            if absf(dxs) < 0.05:
                n.position.x = tx
                t["tx"] = -999.0
                t["cd"] = rng.randf_range(6.0, 14.0)
            else:
                n.position.x += signf(dxs) * minf(0.8 * delta, absf(dxs))
        else:
            var cdn: float = float(t.get("cd", 9.0)) - delta
            t["cd"] = cdn
            if cdn <= 0.0 and n.position.z < -25.0 and n.position.z > -150.0:
                var dirn: float = 2.4 if rng.randf() < 0.5 else -2.4
                var tgt: float = clampf(n.position.x + dirn, -3.6, 3.6)
                var lane_free := true
                for t2 in traffic:
                    if t2 != t:
                        var n2: Node3D = t2.node
                        if absf(n2.position.x - tgt) < 1.2 and absf(n2.position.z - n.position.z) < 15.0:
                            lane_free = false
                if lane_free and absf(tgt - n.position.x) > 0.5:
                    t["tx"] = tgt
                else:
                    t["cd"] = 4.0
        if bool(t.get("bike", false)) and n.get_child_count() > 0:
            var inner := n.get_child(0) as Node3D
            var sw: float = sin(Time.get_ticks_msec() / 1000.0 * 2.3 + float(t.get("ph", 0.0)))
            inner.position.x = float(t.get("bx", 0.0)) + sw * 0.10
            inner.rotation.z = sw * 0.055
        if not t.passed and pz < 0.5 and n.position.z >= 0.5:
            t.passed = true
            var adx: float = absf(n.position.x - player_x)
            var clear_nm: float = adx - (player_phw + float(t.get("hw", 1.0)))
            if clear_nm > NM_CLEAR_MIN and clear_nm < NM_CLEAR_MAX and speed > 5.0 and not bool(t.get("scraped", false)):
                near_miss += 1
                nm_combo = mini(nm_combo + 1, 5) if nm_combo_t > 0.0 else 1
                nm_combo_t = 4.0
                nm_best = maxi(nm_best, nm_combo)
                var nm_pts := 100 * nm_combo
                nm_points += nm_pts
                nitro = min(100.0, nitro + 12.0)
                play_sfx("nearmiss")
                nm_pop_t = 1.2
                if hud.has("nm_pop"):
                    if nm_combo > 1:
                        hud["nm_pop"].text = "NEAR MISS x%d COMBO +%d" % [nm_combo, nm_pts]
                    else:
                        hud["nm_pop"].text = "NEAR MISS +%d" % nm_pts
                    hud["nm_pop"].visible = true
        if n.position.z > 14.0:
            dead_t.append(t)
        elif speed > 0.5:
            var dz_thr: float = player_hl + float(t.get("hl", 2.1)) # asal contact: AABB half-lengths ka majmua (shrink hata diya)
            var dx_thr: float = (player_phw + float(t.get("hw", 1.0)) - 0.2) * 0.92
            if absf(n.position.z) < dz_thr and absf(n.position.x - player_x) < dx_thr:
                var deep: bool = absf(n.position.z) < dz_thr * 0.55 and absf(n.position.x - player_x) < dx_thr * 0.68
                if n.position.z > 0.7 and not deep:
                    n.position.z = dz_thr + 0.15
                    t.speed = minf(float(t.speed), maxf(speed - 2.0, 4.0))
                    cam_shake = maxf(cam_shake, 0.12)
                elif absf(n.position.z) < dz_thr * 0.5 and (dx_thr - absf(n.position.x - player_x)) < 0.42:
                    var push: float = 0.55 if n.position.x >= player_x else -0.55
                    n.position.x = clampf(n.position.x + push, -3.9, 3.9)
                    t["scraped"] = true
                    t["tx"] = -999.0
                    t["cd"] = rng.randf_range(6.0, 12.0)
                    speed = maxf(speed * 0.93, 6.0)
                    cam_shake = maxf(cam_shake, 0.16)
                    if sparks != null:
                        sparks.position = Vector3(player_x, 0.6, 0.0)
                        sparks.restart()
                elif sel_car == 4 and not shield_used:
                    shield_used = true
                    t["scraped"] = true
                    t["tx"] = -999.0
                    var push2: float = 0.8 if n.position.x >= player_x else -0.8
                    n.position.x = clampf(n.position.x + push2, -3.9, 3.9)
                    n.position.z = dz_thr + 0.3
                    speed = maxf(speed * 0.55, 6.0)
                    cam_shake = maxf(cam_shake, 0.35)
                    play_sfx("crash")
                    if sparks != null:
                        sparks.position = Vector3(player_x, 0.6, 0.0)
                        sparks.restart()
                    nm_pop_t = 1.6
                    if hud.has("nm_pop"):
                        hud["nm_pop"].text = "SHIELD USED! CRASH BACH GAYA"
                        hud["nm_pop"].visible = true
                    if hud.has("shield_lbl"):
                        (hud["shield_lbl"] as Label).text = "SHIELD: USED"
                else:
                    # Crash contact asal jagah par: traffic ko exact touch point par clamp karo (na overlap, na gap)
                    if n.position.z < 0.0:
                        n.position.z = -dz_thr
                    elif n.position.z > 0.0:
                        n.position.z = dz_thr
                    end_race(int(t.get("uid", -1)))
                    return
    for t in dead_t:
        traffic.erase(t)
        t.node.queue_free()
    hist_t += delta
    if hist_t >= 0.05:
        hist_t = 0.0
        var ta: Array = []
        for t in traffic:
            var n: Node3D = t.node
            ta.append([int(t.get("uid", -1)), int(t.get("mi", 0)), n.position.x, n.position.z])
        hist.append([player_x, steer_input, speed, ta])
        if hist.size() > 90: hist.pop_front()
    var dead_c: Array = []
    for c in coin_list:
        c.position.z += move
        c.rotation.y += delta * 3.0
        if c.position.z > -4.5 and c.position.z < 0.5 and absf(c.position.x - player_x) < 1.7 and speed > 0.5:
            c.position.x = move_toward(c.position.x, player_x, delta * 7.0)
            c.position.z = move_toward(c.position.z, 0.2, delta * 7.0)
            c.position.y = move_toward(c.position.y, 0.95, delta * 4.0)
        if abs(c.position.z) < 2.2 and abs(c.position.x - player_x) < 1.35 and speed > 0.5:
            coins += COIN_PICKUP_VALUE
            nitro = min(100.0, nitro + 3.0)
            play_sfx("coin")
            dead_c.append(c)
        elif c.position.z > 14.0:
            dead_c.append(c)
    for c in dead_c:
        coin_list.erase(c)
        c.queue_free()
    score = int(dist) + coins * COIN_SCORE + nm_points
    var boost := nitro_active and speed > 2.0
    for fl in flames:
        (fl as MeshInstance3D).visible = boost
        if boost:
            (fl as MeshInstance3D).scale = Vector3(1.0, randf_range(0.75, 1.3), 1.0)
    if boost and not prev_boost:
        play_sfx("nitro")
    prev_boost = boost
    if engine_player != null:
        if opt_sfx and not engine_player.playing:
            engine_player.play()
        var ep_tgt: float = 0.65 + (speed / max(top, 1.0)) * 1.5 + (0.3 if boost else 0.0)
        engine_player.pitch_scale = lerpf(engine_player.pitch_scale, ep_tgt, minf(delta * 2.6, 1.0))
        var ev_tgt: float = -15.0 + (speed / max(top, 1.0)) * 7.0 + float(sfx_vol - 80) * 0.25
        engine_player.volume_db = lerpf(engine_player.volume_db, ev_tgt, minf(delta * 2.6, 1.0))
    wheel_angle += speed * delta / 0.35
    var spin := Transform3D(Basis(Vector3(1, 0, 0), wheel_angle), Vector3.ZERO)
    for w in wheel_nodes:
        var wd: Dictionary = w
        var miw := wd["mi"] as MeshInstance3D
        if is_instance_valid(miw):
            var c: Vector3 = wd["c"]
            miw.transform = (wd["ot"] as Transform3D) * Transform3D(Basis(), c) * spin * Transform3D(Basis(), -c)
    var target_fov: float = 68.0 + (14.0 if boost else 0.0) + speed / top * 6.0
    camera.fov = lerp(camera.fov, target_fov, delta * 4.0)
    camera.position = Vector3(player_x * 0.55, 3.1, 7.6)
    if boost:
        camera.position += Vector3(randf_range(-0.03, 0.03), randf_range(-0.02, 0.02), 0)
    if cam_shake > 0.0:
        camera.position += Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0) * cam_shake * 0.3
        cam_shake -= delta
    camera.look_at(Vector3(player_x * 0.8, 0.8, -8), Vector3.UP)
    refresh_hud()

func style_btn(b: Button, col: Color) -> void:
    var sb := StyleBoxFlat.new()
    sb.bg_color = col
    sb.corner_radius_top_left = 14
    sb.corner_radius_top_right = 14
    sb.corner_radius_bottom_left = 14
    sb.corner_radius_bottom_right = 14
    sb.content_margin_left = 12
    sb.content_margin_right = 12
    sb.set_border_width_all(2)
    sb.border_color = col.lightened(0.5)
    sb.shadow_size = 7
    sb.shadow_color = Color(0, 0, 0, 0.4)
    sb.shadow_offset = Vector2(0, 3)
    b.add_theme_stylebox_override("normal", sb)
    var sb2 := sb.duplicate() as StyleBoxFlat
    sb2.bg_color = col.lightened(0.18)
    b.add_theme_stylebox_override("hover", sb2)
    var sbp := sb.duplicate() as StyleBoxFlat
    sbp.bg_color = col.lightened(0.32)
    sbp.border_color = Color(1, 1, 1, 0.75)
    sbp.shadow_size = 3
    sbp.shadow_offset = Vector2(0, 1)
    b.add_theme_stylebox_override("pressed", sbp)
    var sbd := sb.duplicate() as StyleBoxFlat
    sbd.bg_color = Color(0.10, 0.14, 0.22, 0.55)
    sbd.border_color = Color(0.30, 0.36, 0.48, 0.6)
    sbd.shadow_size = 0
    b.add_theme_stylebox_override("disabled", sbd)
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    b.add_theme_color_override("font_color", Color.WHITE)
    b.add_theme_color_override("font_disabled_color", Color(0.55, 0.60, 0.70))
    b.add_theme_font_size_override("font_size", 22)

func style_primary(b: Button) -> void:
    var sb := StyleBoxFlat.new()
    sb.bg_color = C_GOLD
    sb.set_corner_radius_all(16)
    sb.content_margin_left = 12
    sb.content_margin_right = 12
    sb.set_border_width_all(2)
    sb.border_color = Color(1.0, 0.87, 0.50)
    sb.shadow_size = 11
    sb.shadow_color = Color(0, 0, 0, 0.45)
    sb.shadow_offset = Vector2(0, 4)
    b.add_theme_stylebox_override("normal", sb)
    var sb2 := sb.duplicate() as StyleBoxFlat
    sb2.bg_color = Color(1.0, 0.82, 0.35)
    b.add_theme_stylebox_override("hover", sb2)
    var sbp2 := sb.duplicate() as StyleBoxFlat
    sbp2.bg_color = Color(1.0, 0.88, 0.48)
    sbp2.shadow_size = 4
    sbp2.shadow_offset = Vector2(0, 2)
    b.add_theme_stylebox_override("pressed", sbp2)
    var sbd2 := sb.duplicate() as StyleBoxFlat
    sbd2.bg_color = Color(0.35, 0.30, 0.18, 0.6)
    sbd2.border_color = Color(0.45, 0.40, 0.25, 0.6)
    sbd2.shadow_size = 0
    b.add_theme_stylebox_override("disabled", sbd2)
    b.add_theme_color_override("font_disabled_color", Color(0.62, 0.60, 0.52))
    b.add_theme_color_override("font_color", Color(0.03, 0.06, 0.12))
    b.add_theme_font_size_override("font_size", 28)

func style_angled_action(button: Button, primary := false, chevrons := true) -> void:
    var empty := StyleBoxEmpty.new()
    empty.content_margin_right = 40.0 if chevrons else 0.0
    for key in ["normal", "hover", "pressed", "disabled"]:
        button.add_theme_stylebox_override(key, empty)
    for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
        button.add_theme_color_override(key, C_BG if primary else C_WHITE)
    button.add_theme_color_override("font_disabled_color", C_MUT)
    var background := Control.new()
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    background.show_behind_parent = true
    button.add_child(background)
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.draw.connect(func() -> void:
        var w := button.size.x
        var h := button.size.y
        var slant := clampf(h * 0.22, 8.0, 18.0)
        var shape := PackedVector2Array([
            Vector2(slant + 1, 1), Vector2(w - 1, 1),
            Vector2(w - slant - 1, h - 1), Vector2(1, h - 1),
        ])
        var accent := C_GOLD if not button.disabled else C_MUT
        var fill := accent if primary else Color(0.055, 0.065, 0.078)
        if button.is_pressed():
            fill = fill.darkened(0.25)
        elif button.is_hovered():
            fill = fill.lightened(0.13)
        background.draw_colored_polygon(shape, fill)
        var edge := shape.duplicate()
        edge.append(shape[0])
        background.draw_polyline(edge, accent, 2.0, true)
        if not chevrons:
            return
        background.draw_colored_polygon(PackedVector2Array([
            Vector2(w - 59, 1), shape[1], shape[2], Vector2(w - 77, h - 1),
        ]), accent)
        var x := w - 39.0
        var y := h * 0.5
        for dx in [-5.0, 5.0]:
            background.draw_polyline(PackedVector2Array([
                Vector2(x + dx - 4.0, y - 7.0), Vector2(x + dx + 3.0, y),
                Vector2(x + dx - 4.0, y + 7.0),
            ]), C_BG, 3.0, true)
    )
    button.resized.connect(background.queue_redraw)
    button.mouse_entered.connect(background.queue_redraw)
    button.mouse_exited.connect(background.queue_redraw)
    button.button_down.connect(background.queue_redraw)
    button.button_up.connect(background.queue_redraw)

func mk_btn(txt: String, col: Color, w := 300.0, h := 58.0) -> Button:
    var b := Button.new()
    b.text = txt
    b.custom_minimum_size = Vector2(w, h)
    style_btn(b, col)
    b.pressed.connect(func() -> void: play_sfx("click"))
    return b

func mk_lbl(txt: String, size := 20, col := Color.WHITE) -> Label:
    var l := Label.new()
    l.text = txt
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", col)
    l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
    l.add_theme_constant_override("shadow_offset_x", 2)
    l.add_theme_constant_override("shadow_offset_y", 2)
    return l

func header(parent: Control, txt: String, x: float, col := Color.WHITE) -> Label:
    var t := mk_lbl(txt, 32, col)
    display_font(t)
    t.position = Vector2(x, 24)
    parent.add_child(t)
    var bar := ColorRect.new()
    bar.color = C_GOLD
    bar.position = Vector2(x + 2, 72)
    bar.size = Vector2(150, 5)
    parent.add_child(bar)
    return t

func panel(parent: Control, pos: Vector2, size: Vector2) -> Panel:
    var p := Panel.new()
    var sb := StyleBoxFlat.new()
    sb.bg_color = Color(0.055, 0.065, 0.078, 0.94)
    sb.set_corner_radius_all(8)
    sb.set_border_width_all(2)
    sb.border_color = Color(1.0, 0.72, 0.20, 0.60)
    p.add_theme_stylebox_override("panel", sb)
    p.position = pos
    p.size = size
    p.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(p)
    return p

func hl_btn(b: Button) -> void:
    var sb := (b.get_theme_stylebox("normal") as StyleBoxFlat).duplicate() as StyleBoxFlat
    sb.set_border_width_all(4)
    sb.border_color = Color(0.98, 0.85, 0.08)
    b.add_theme_stylebox_override("normal", sb)

func mk_screen(sname: String, bg: Color) -> Control:
    var c := Control.new()
    c.set_anchors_preset(Control.PRESET_FULL_RECT)
    if bg.a > 0.0:
        var r := ColorRect.new()
        r.color = bg
        r.set_anchors_preset(Control.PRESET_FULL_RECT)
        c.add_child(r)
    c.visible = false
    ui.add_child(c)
    screens[sname] = c
    return c

func back_btn(parent: Control) -> Button:
    var b := mk_btn("< BACK", C_PANEL, 130, 48)
    b.position = Vector2(16, 12)
    b.pressed.connect(func() -> void: show_screen("menu"))
    parent.add_child(b)
    return b

func coins_lbl(parent: Control, key: String) -> void:
    var l := mk_lbl("", 22, C_GOLD)
    l.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    l.position = Vector2(-320, 14)
    l.size = Vector2(300, 34)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    parent.add_child(l)
    hud[key] = l

func gfont(c: Control, num: bool = false) -> void:
    if num and font_num != null:
        c.add_theme_font_override("font", font_num)
    elif font_game != null:
        c.add_theme_font_override("font", font_game)

func display_font(control: Control) -> void:
    control.add_theme_font_override("font", font_display)

func build_ui() -> void:
    # Use the bundled display face for headings and major actions only.
    var display := FontVariation.new()
    display.base_font = preload("res://fonts/exo2_italic.ttf")
    display.variation_opentype = { "wght": 850 }
    font_display = display
    var ui_font := SystemFont.new()
    ui_font.font_names = PackedStringArray(["Roboto", "Arial", "Noto Sans"])
    font_game = ui_font
    font_num = ui_font
    ui = CanvasLayer.new()
    add_child(ui)
    build_welcome()
    build_menu()
    build_maps()
    build_garage()
    build_cars()
    build_missions()
    build_daily()
    build_settings()
    build_review()
    build_hud()
    build_pause()
    build_results()

func add_welcome_hero(screen: Control) -> void:
    var source := preload("res://bg/welcome_hero.jpg")
    var source_size := source.get_size()
    var hero := AtlasTexture.new()
    hero.atlas = source
    hero.filter_clip = true
    # JPG is file-cropped to the content band (no baked black bands), so full region.
    hero.region = Rect2(Vector2.ZERO, source_size)
    var art := TextureRect.new()
    art.texture = hero
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    art.mouse_filter = Control.MOUSE_FILTER_IGNORE
    screen.add_child(art)
    art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var fade := Gradient.new()
    fade.colors = PackedColorArray([
        Color(0.01, 0.02, 0.05, 0.0),
        Color(0.01, 0.02, 0.05, 0.85),
    ])
    var fade_texture := GradientTexture2D.new()
    fade_texture.gradient = fade
    fade_texture.fill_from = Vector2(0.0, 0.0)
    fade_texture.fill_to = Vector2(0.0, 1.0)
    var shade := TextureRect.new()
    shade.texture = fade_texture
    shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    screen.add_child(shade)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.anchor_top = 0.72

func build_welcome() -> void:
    var s := mk_screen("welcome", Color(0, 0, 0, 0))
    add_welcome_hero(s)
    var wordmark := HBoxContainer.new()
    wordmark.position = Vector2(VW / 2 - 400, 33)
    wordmark.size = Vector2(800, 94)
    wordmark.alignment = BoxContainer.ALIGNMENT_CENTER
    wordmark.add_theme_constant_override("separation", 14)
    wordmark.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(wordmark)
    var street := mk_lbl("STREET", 68, C_WHITE)
    var rush := mk_lbl("RUSH", 68, C_GOLD)
    for word in [street, rush]:
        display_font(word)
        word.mouse_filter = Control.MOUSE_FILTER_IGNORE
        wordmark.add_child(word)
    w_sub = Label3D.new()
    w_sub.text = "WELCOME BACK, RACER!"
    w_sub.font_size = 92
    w_sub.pixel_size = 0.006
    w_sub.modulate = Color(0.80, 0.90, 1.0)
    w_sub.outline_size = 10
    w_sub.outline_modulate = Color(0.02, 0.02, 0.05)
    w_sub.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    w_sub.position = Vector3(0, 3.30, 0)
    w_sub.visible = false
    add_child(w_sub)
    w_title = Label3D.new()
    w_title.text = "STREET RUSH"
    w_title.font_size = 200
    w_title.pixel_size = 0.0055
    w_title.modulate = Color(0.93, 0.96, 1.0)
    w_title.outline_size = 16
    w_title.outline_modulate = Color(0.04, 0.16, 0.45)
    if font_game != null:
        w_title.font = font_game
        w_sub.font = font_game
    w_title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    w_title.position = Vector3(0, 4.20, 0)
    w_title.visible = false
    add_child(w_title)
    w_tag = Label3D.new()
    w_tag.text = ""
    w_tag.font_size = 64
    w_tag.pixel_size = 0.005
    w_tag.modulate = Color(0.49, 0.83, 0.99)
    w_tag.outline_size = 8
    w_tag.outline_modulate = Color(0.02, 0.02, 0.05)
    w_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    w_tag.position = Vector3(0, 2.45, 0)
    w_tag.visible = false
    add_child(w_tag)
    w_tap = mk_btn("TAP TO CONTINUE", C_GOLD, 460, 84)
    style_angled_action(w_tap)
    display_font(w_tap)
    gfont(w_tap)
    w_tap.add_theme_font_override("font", preload("res://fonts/exo2_italic.ttf"))
    w_tap.add_theme_font_size_override("font_size", 30)
    w_tap.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
    w_tap.offset_left = -230
    w_tap.offset_right = 230
    w_tap.offset_top = -116
    w_tap.offset_bottom = -32
    w_tap.pressed.connect(func() -> void: show_screen("menu"))
    s.add_child(w_tap)

func sheet_w() -> float:
    return minf(VW * 0.55, 900.0)

func build_menu() -> void:
    var s := mk_screen("menu", Color(0, 0, 0, 0))
    var backdrop := TextureRect.new()
    backdrop.texture = preload("res://bg/menu_bg3.jpg")
    backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(backdrop)
    var mlogo := TextureRect.new()
    mlogo.texture = load("res://bg/logo.png")
    mlogo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    mlogo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    mlogo.position = Vector2(VW - 460, 20)
    mlogo.size = Vector2(432, 92)
    mlogo.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(mlogo)
    panel(s, Vector2(24, 20), Vector2(335, 47))
    hud["menu_high"] = mk_lbl("", 19, C_WHITE)
    hud["menu_high"].position = Vector2(38, 30)
    s.add_child(hud["menu_high"])
    hud["menu_coins"] = mk_lbl("", 19, C_GOLD)
    hud["menu_coins"].position = Vector2(200, 30)
    hud["menu_coins"].size.x = 145
    hud["menu_coins"].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    s.add_child(hud["menu_coins"])
    hud["daily_btn"] = mk_btn("DAILY", C_PANEL, 335, 44)
    hud["daily_btn"].position = Vector2(24, 76)
    hud["daily_btn"].add_theme_font_size_override("font_size", 17)
    hud["daily_btn"].pressed.connect(func() -> void: show_screen("daily"))
    s.add_child(hud["daily_btn"])
    var nav_width := (VW - 96.0) / 5.0
    var nav_x := 24.0
    for item in [["PLAY", "hud"], ["GARAGE", "garage"], ["SHOWROOM", "cars"], ["MISSIONS", "missions"], ["SETTINGS", "settings"]]:
        var is_play: bool = item[0] == "PLAY"
        var target: String = item[1]
        var button := mk_btn(item[0], C_PANEL, nav_width, 70)
        style_angled_action(button, is_play, false)
        display_font(button)
        button.add_theme_font_size_override("font_size", 29 if is_play else 23)
        button.position = Vector2(nav_x, 624)
        button.pressed.connect(func() -> void:
            if is_play:
                start_race()
            else:
                flow_mode = false
                show_screen(target))
        s.add_child(button)
        nav_x += nav_width + 12.0
    hud["exit_toast"] = mk_lbl("Press Back again to exit", 20, Color(0.92, 0.95, 1.0))
    hud["exit_toast"].position = Vector2(VW / 2 - 200, 574)
    hud["exit_toast"].size = Vector2(400, 36)
    hud["exit_toast"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hud["exit_toast"].add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    hud["exit_toast"].add_theme_constant_override("outline_size", 6)
    hud["exit_toast"].visible = false
    s.add_child(hud["exit_toast"])

func build_maps() -> void:
    var s := mk_screen("maps", Color(0.024, 0.03, 0.042, 0.98))
    var mbk := mk_btn("< BACK", Color(0.20, 0.25, 0.35), 130, 48)
    mbk.position = Vector2(16, 12)
    mbk.pressed.connect(func() -> void: show_screen("cars" if flow_mode else "menu"))
    s.add_child(mbk)
    header(s, "SELECT MAP", 170)
    coins_lbl(s, "maps_coins")
    var preview := TextureRect.new()
    preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    preview.position = Vector2(26, 91)
    preview.size = Vector2(VW * 0.55 - 42, 588)
    preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(preview)
    hud["map_preview"] = preview
    panel(s, Vector2(26, 621), Vector2(VW * 0.55 - 42, 58))
    hud["maps_sum"] = mk_lbl("", 23, C_WHITE)
    hud["maps_sum"].position = Vector2(46, 633)
    hud["maps_sum"].size = Vector2(VW * 0.55 - 70, 38)
    s.add_child(hud["maps_sum"])
    var grid := GridContainer.new()
    grid.columns = 2
    grid.position = Vector2(VW * 0.55 + 8, 91)
    grid.add_theme_constant_override("h_separation", 12)
    grid.add_theme_constant_override("v_separation", 12)
    s.add_child(grid)
    hud["map_cards"] = grid
    var race := mk_btn("RACE", Color(1.0, 0.78, 0.05), (VW * 0.45 - 34), 68)
    style_primary(race)
    style_angled_action(race, true, false)
    display_font(race)
    gfont(race)
    race.add_theme_font_size_override("font_size", 32)
    race.position = Vector2(VW * 0.55 + 8, 611)
    race.pressed.connect(func() -> void: start_race())
    s.add_child(race)

func preview_panel(parent: Control, pos: Vector2, size: Vector2) -> Panel:
    var plate := panel(parent, pos, size)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.075, 0.075, 0.083, 0.95)
    style.border_color = Color(0.39, 0.38, 0.36)
    style.set_border_width_all(1)
    style.set_corner_radius_all(7)
    plate.add_theme_stylebox_override("panel", style)
    return plate

func preview_heading(parent: Control, text: String, pos: Vector2, font_size: int) -> Label:
    var label := mk_lbl(text, font_size, C_WHITE)
    label.add_theme_font_override("font", preload("res://fonts/exo2_italic.ttf"))
    label.add_theme_color_override("font_outline_color", Color(0.025, 0.025, 0.03, 0.9))
    label.add_theme_constant_override("outline_size", 5)
    label.position = pos
    parent.add_child(label)
    return label

func build_garage() -> void:
    var s := mk_screen("garage", Color(0, 0, 0, 0))
    back_btn(s)
    preview_heading(s, "GARAGE", Vector2(165, 14), 42)
    coins_lbl(s, "garage_coins")

    # Performance panel on the right; the car remains the hero in the open centre.
    preview_panel(s, Vector2(VW - 500, 118), Vector2(474, 372))
    preview_heading(s, "PERFORMANCE", Vector2(VW - 454, 138), 29)
    hud["garage_rows"] = VBoxContainer.new()
    hud["garage_rows"].position = Vector2(VW - 474, 198)
    hud["garage_rows"].add_theme_constant_override("separation", 20)
    s.add_child(hud["garage_rows"])

    # Ownership / paint controls are grouped in one anchored bottom-left panel.
    preview_panel(s, Vector2(36, 535), Vector2(435, 153))
    hud["garage_car"] = mk_lbl("", 23, C_WHITE)
    gfont(hud["garage_car"])
    hud["garage_car"].position = Vector2(57, 549)
    s.add_child(hud["garage_car"])
    var paint_title := mk_lbl("PAINT FINISH", 15, C_GOLD)
    gfont(paint_title)
    paint_title.position = Vector2(57, 617)
    s.add_child(paint_title)
    hud["paint_row"] = HBoxContainer.new()
    hud["paint_row"].position = Vector2(173, 602)
    hud["paint_row"].add_theme_constant_override("separation", 16)
    s.add_child(hud["paint_row"])

    var ch := mk_btn("CHANGE VEHICLE", C_PANEL, 405, 64)
    style_angled_action(ch)
    display_font(ch)
    gfont(ch)
    ch.add_theme_font_size_override("font_size", 21)
    ch.position = Vector2(VW - 456, 513)
    ch.pressed.connect(func() -> void:
        flow_mode = false
        show_screen("cars"))
    s.add_child(ch)

func build_cars() -> void:
    var s := mk_screen("cars", Color(0, 0, 0, 0))
    var cbk := mk_btn("< BACK", Color(0.20, 0.25, 0.35), 130, 48)
    cbk.position = Vector2(16, 12)
    cbk.pressed.connect(func() -> void:
        flow_mode = false
        show_screen("menu"))
    s.add_child(cbk)
    hud["cars_title"] = preview_heading(s, "SHOWROOM", Vector2(165, 14), 42)
    coins_lbl(s, "cars_coins")
    hud["car_name"] = mk_lbl("", 36, Color.WHITE)
    gfont(hud["car_name"])
    hud["car_name"].position = Vector2(48, 104)
    s.add_child(hud["car_name"])
    hud["car_sub"] = mk_lbl("", 19, Color(0.85, 0.89, 0.95))
    hud["car_sub"].position = Vector2(48, 152)
    s.add_child(hud["car_sub"])
    preview_panel(s, Vector2(VW - 400, 115), Vector2(374, 193))
    var stats := VBoxContainer.new()
    stats.position = Vector2(VW - 380, 133)
    stats.add_theme_constant_override("separation", 15)
    s.add_child(stats)
    hud["car_bars"] = []
    hud["car_vals"] = []
    for sn in ["SPEED", "ACCEL", "HANDLING", "BRAKE"]:
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 10)
        var nl := mk_lbl(sn, 15, Color(0.85, 0.89, 0.95))
        nl.custom_minimum_size = Vector2(86, 24)
        row.add_child(nl)
        var bar := ProgressBar.new()
        bar.min_value = 0
        bar.max_value = 100
        bar.value = 0
        bar.custom_minimum_size = Vector2(151, 12)
        bar.show_percentage = false
        var cbg := StyleBoxFlat.new()
        cbg.bg_color = Color(0.19, 0.19, 0.20)
        cbg.set_corner_radius_all(4)
        bar.add_theme_stylebox_override("background", cbg)
        var cfl := StyleBoxFlat.new()
        cfl.bg_color = C_GOLD
        cfl.set_corner_radius_all(4)
        bar.add_theme_stylebox_override("fill", cfl)
        row.add_child(bar)
        hud["car_bars"].append(bar)
        var vl := mk_lbl("", 15, Color.WHITE)
        vl.custom_minimum_size = Vector2(96, 24)
        row.add_child(vl)
        hud["car_vals"].append(vl)
        stats.add_child(row)
    var prev := mk_btn("<", C_PANEL, 56, 56)
    prev.position = Vector2(24, 338)
    round_btn(prev, 28)
    prev.add_theme_font_size_override("font_size", 30)
    prev.pressed.connect(func() -> void: browse_car(-1))
    s.add_child(prev)
    var nxt := mk_btn(">", C_PANEL, 56, 56)
    nxt.position = Vector2(VW - 82, 338)
    round_btn(nxt, 28)
    nxt.add_theme_font_size_override("font_size", 30)
    nxt.pressed.connect(func() -> void: browse_car(1))
    s.add_child(nxt)
    hud["car_action"] = mk_btn("", C_PANEL, 370, 66)
    style_angled_action(hud["car_action"])
    display_font(hud["car_action"])
    hud["car_action"].position = Vector2(VW - 396, 434)
    hud["car_action"].pressed.connect(func() -> void: car_action_pressed())
    s.add_child(hud["car_action"])
    hud["car_cards"] = HBoxContainer.new()
    hud["car_cards"].position = Vector2(28, 550)
    hud["car_cards"].add_theme_constant_override("separation", 10)
    s.add_child(hud["car_cards"])
    var hint := mk_lbl("DRAG TO ROTATE", 16, Color(0.72, 0.82, 0.94))
    hint.position = Vector2(35, 512)
    hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
    hint.add_theme_constant_override("outline_size", 6)
    s.add_child(hint)


func format_number(value: int) -> String:
    var raw := str(value)
    var out := ""
    var count := 0
    for i in range(raw.length() - 1, -1, -1):
        out = raw.substr(i, 1) + out
        count += 1
        if count == 3 and i > 0:
            out = "," + out
            count = 0
    return out

func build_missions() -> void:
    var s := mk_screen("missions", Color(0.035, 0.043, 0.055, 0.98))
    back_btn(s)
    header(s, "MISSIONS", VW / 2 - 170)
    coins_lbl(s, "mis_coins")
    panel(s, Vector2(96, 92), Vector2(VW - 192, 362))
    hud["mis_rows"] = VBoxContainer.new()
    hud["mis_rows"].position = Vector2(120, 104)
    hud["mis_rows"].add_theme_constant_override("separation", 7)
    s.add_child(hud["mis_rows"])
    panel(s, Vector2(96, 458), Vector2(VW - 192, 250))
    var wh := mk_lbl("WEEKLY MISSIONS", 22, C_GOLD)
    gfont(wh)
    wh.position = Vector2(120, 466)
    s.add_child(wh)
    hud["wk_rows"] = VBoxContainer.new()
    hud["wk_rows"].position = Vector2(120, 496)
    hud["wk_rows"].add_theme_constant_override("separation", 4)
    s.add_child(hud["wk_rows"])

func build_daily() -> void:
    var s := mk_screen("daily", Color(0.027, 0.063, 0.122, 0.94))
    back_btn(s)
    header(s, "DAILY REWARDS", VW / 2 - 210)
    panel(s, Vector2(24, 104), Vector2(VW - 48, 176))
    var rl := mk_lbl("Daily login reward", 22, Color(0.88, 0.92, 0.97))
    rl.position = Vector2(48, 128)
    s.add_child(rl)
    hud["daily_lbl"] = mk_lbl("", 26, Color(0.98, 0.80, 0.08))
    hud["daily_lbl"].position = Vector2(48, 168)
    s.add_child(hud["daily_lbl"])
    hud["daily_claim"] = mk_btn("CLAIM +500", C_GOLD, 300, 66)
    style_primary(hud["daily_claim"])
    style_angled_action(hud["daily_claim"], true, false)
    display_font(hud["daily_claim"])
    hud["daily_claim"].position = Vector2(VW - 348, 156)
    hud["daily_claim"].pressed.connect(func() -> void:
        var now_u := int(Time.get_unix_time_from_system())
        if last_daily != Time.get_date_string_from_system() and now_u >= last_claim_unix + 20 * 3600:
            last_daily = Time.get_date_string_from_system()
            last_claim_unix = now_u
            bank += 500
            save_game()
            refresh_labels())
    s.add_child(hud["daily_claim"])
    var th := mk_lbl("DAILY TASKS", 24, Color(0.98, 0.80, 0.08))
    gfont(th)
    th.position = Vector2(48, 308)
    s.add_child(th)
    hud["daily_rows"] = VBoxContainer.new()
    hud["daily_rows"].position = Vector2(48, 352)
    hud["daily_rows"].add_theme_constant_override("separation", 12)
    s.add_child(hud["daily_rows"])

func build_settings() -> void:
    var s := mk_screen("settings", Color(0.035, 0.043, 0.055, 0.98))
    panel(s, Vector2(24, 88), Vector2(minf(VW - 48, 630), 530))
    back_btn(s)
    header(s, "SETTINGS", 170)
    hud["set_rows"] = VBoxContainer.new()
    hud["set_rows"].position = Vector2(42, 112)
    hud["set_rows"].add_theme_constant_override("separation", 11)
    s.add_child(hud["set_rows"])
    var note := mk_lbl("Volume sliders turant apply hote hain. Graphics Low = shadows + glow off (slow phone par smooth).", 17, Color(0.66, 0.72, 0.84))
    note.position = Vector2(VW / 2 - 380, 640)
    note.size = Vector2(760, 60)
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    s.add_child(note)

func hold_btn(txt: String, col: Color, pos: Vector2, size: Vector2) -> Button:
    var b := mk_btn(txt, col, size.x, size.y)
    b.position = pos
    b.modulate.a = 0.93
    b.toggle_mode = true
    b.mouse_filter = Control.MOUSE_FILTER_IGNORE # visual only; touches tracked manually in _input for real multi-touch
    return b

func style_hold(b: Button, col: Color) -> void:
    var sb := (b.get_theme_stylebox("normal") as StyleBoxFlat).duplicate() as StyleBoxFlat
    sb.bg_color = col.darkened(0.08)
    sb.set_border_width_all(3)
    sb.border_color = col.lightened(0.55)
    sb.shadow_size = 12
    sb.shadow_color = Color(0, 0, 0, 0.5)
    sb.shadow_offset = Vector2(0, 5)
    sb.corner_detail = 12
    b.add_theme_stylebox_override("normal", sb)
    var sp := sb.duplicate() as StyleBoxFlat
    sp.bg_color = col.lightened(0.22)
    sp.border_color = Color(1, 1, 1, 0.85)
    sp.shadow_size = 5
    sp.shadow_offset = Vector2(0, 2)
    b.add_theme_stylebox_override("hover", sp)
    b.add_theme_stylebox_override("pressed", sp)
    b.add_theme_color_override("font_color", Color.WHITE)

func tex_hold(b: Button, base: String) -> void:
    var st := StyleBoxTexture.new()
    st.texture = load("res://ui/" + base + ".png")
    st.content_margin_left = 0
    st.content_margin_right = 0
    st.content_margin_top = 0
    st.content_margin_bottom = 0
    b.add_theme_stylebox_override("normal", st)
    b.add_theme_stylebox_override("hover", st)
    var sp := StyleBoxTexture.new()
    sp.texture = load("res://ui/" + base + "_p.png")
    sp.content_margin_left = 0
    sp.content_margin_right = 0
    sp.content_margin_top = 0
    sp.content_margin_bottom = 0
    b.add_theme_stylebox_override("pressed", sp)
    b.text = ""

func round_btn(b: Button, r: int) -> void:
    for sn in ["normal", "hover", "pressed"]:
        var sb := (b.get_theme_stylebox(sn) as StyleBoxFlat).duplicate() as StyleBoxFlat
        sb.set_corner_radius_all(r)
        b.add_theme_stylebox_override(sn, sb)

func build_hud() -> void:
    var s := mk_screen("hud", Color(0, 0, 0, 0))
    var pause := mk_btn("II", Color(0.06, 0.09, 0.16), 64, 54)
    pause.position = Vector2(VW - 88, 20)
    pause.pressed.connect(func() -> void:
        state = "pause"
        show_screen("pause"))
    s.add_child(pause)
    panel(s, Vector2(24, 20), Vector2(252, 94))
    var scap := mk_lbl("★ SCORE", 16, Color(0.98, 0.80, 0.08))
    scap.position = Vector2(38, 25)
    s.add_child(scap)
    hud["hud_score"] = mk_lbl("0", 31, Color(0.98, 0.80, 0.08))
    gfont(hud["hud_score"], true)
    hud["hud_score"].position = Vector2(38, 45)
    hud["hud_score"].size = Vector2(230, 40)
    s.add_child(hud["hud_score"])
    hud["hud_dist"] = mk_lbl("0.00 km", 19, Color.WHITE)
    hud["hud_dist"].position = Vector2(38, 82)
    s.add_child(hud["hud_dist"])
    hud["hud_mid"] = mk_lbl("", 20, Color(0.98, 0.80, 0.08))
    hud["hud_mid"].set_anchors_preset(Control.PRESET_TOP_RIGHT)
    hud["hud_mid"].position = Vector2(-440, 22)
    hud["hud_mid"].size = Vector2(330, 34)
    hud["hud_mid"].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    s.add_child(hud["hud_mid"])
    hud["hud_hint"] = mk_lbl("Hold RACE • Steer with < > • NITRO for boost • HORN bhi hai!", 19, Color(0.98, 0.80, 0.08))
    hud["hud_hint"].position = Vector2(24, 110)
    hud["hud_hint"].add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
    hud["hud_hint"].add_theme_constant_override("outline_size", 6)
    s.add_child(hud["hud_hint"])
    hud["fps_lbl"] = mk_lbl("", 18, Color(0.98, 0.80, 0.08))
    hud["fps_lbl"].position = Vector2(24, 148)
    hud["fps_lbl"].visible = true
    s.add_child(hud["fps_lbl"])
    hud["nm_pop"] = mk_lbl("NEAR MISS +100", 30, Color(0.98, 0.85, 0.08))
    gfont(hud["nm_pop"])
    hud["nm_pop"].position = Vector2(VW / 2 - 250, 123)
    hud["nm_pop"].size = Vector2(500, 46)
    hud["nm_pop"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hud["nm_pop"].add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08))
    hud["nm_pop"].add_theme_constant_override("outline_size", 8)
    hud["nm_pop"].visible = false
    s.add_child(hud["nm_pop"])
    hud["count_lbl"] = mk_lbl("", 120, Color(1.0, 0.82, 0.10))
    hud["count_lbl"].position = Vector2(VW / 2 - 300, 210)
    hud["count_lbl"].size = Vector2(600, 170)
    hud["count_lbl"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hud["count_lbl"].add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08))
    hud["count_lbl"].add_theme_constant_override("outline_size", 14)
    hud["count_lbl"].visible = false
    s.add_child(hud["count_lbl"])
    panel(s, Vector2(VW / 2 - 104, 18), Vector2(208, 94))
    speed_segs.clear()
    speed_seg_cols.clear()
    var center := Vector2(VW / 2, 103)
    for i in range(28):
        var angle := deg_to_rad(196.0 + 148.0 * (float(i) + 0.5) / 28.0)
        var segment := ColorRect.new()
        segment.size = Vector2(5, 10)
        segment.pivot_offset = segment.size / 2.0
        segment.position = center + Vector2(cos(angle) * 86.0, sin(angle) * 75.0) - segment.pivot_offset
        segment.rotation = angle + PI / 2.0
        segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
        s.add_child(segment)
        speed_segs.append(segment)
        speed_seg_cols.append(C_GOLD)
    hud["hud_speed"] = mk_lbl("0", 44, Color.WHITE)
    gfont(hud["hud_speed"], true)
    hud["hud_speed"].position = Vector2(VW / 2 - 70, 43)
    hud["hud_speed"].size = Vector2(140, 48)
    hud["hud_speed"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    s.add_child(hud["hud_speed"])
    var kmh := mk_lbl("km/h", 14, C_WHITE)
    kmh.position = Vector2(VW / 2 - 40, 90)
    kmh.size = Vector2(80, 18)
    kmh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    s.add_child(kmh)
    hud["speed_fill"] = ColorRect.new()
    hud["speed_fill"].visible = false
    s.add_child(hud["speed_fill"])
    var bl := hold_btn("<", Color(0.05, 0.08, 0.15), Vector2(24, 568), Vector2(128, 126))
    style_hold(bl, C_PANEL)
    s.add_child(bl)
    hud_controls["steer_l"] = bl
    var br := hold_btn(">", Color(0.05, 0.08, 0.15), Vector2(164, 568), Vector2(128, 126))
    style_hold(br, C_PANEL)
    s.add_child(br)
    hud_controls["steer_r"] = br
    var brk := hold_btn("BRAKE", Color(0.38, 0.09, 0.12), Vector2(VW - 204, 474), Vector2(180, 94))
    style_hold(brk, C_PANEL)
    s.add_child(brk)
    hud_controls["brake"] = brk
    var hrn := hold_btn("HORN", Color(0.16, 0.20, 0.30), Vector2(24, 480), Vector2(118, 72))
    style_hold(hrn, C_PANEL)
    s.add_child(hrn)
    hud_controls["horn"] = hrn
    var gas := hold_btn("RACE", Color(0.07, 0.45, 0.22), Vector2(VW - 204, 580), Vector2(180, 114))
    style_primary(gas)
    display_font(gas)
    s.add_child(gas)
    hud_controls["race"] = gas
    var nit := hold_btn("NITRO", Color(0.05, 0.28, 0.42), Vector2(VW - 204, 370), Vector2(180, 92))
    style_hold(nit, C_PANEL)
    s.add_child(nit)
    hud_controls["nitro"] = nit
    var nbg := ColorRect.new()
    nbg.color = Color(0.10, 0.13, 0.22, 0.8)
    nbg.position = Vector2(VW - 190, 446)
    nbg.size = Vector2(152, 8)
    nbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(nbg)
    hud["nitro_bar"] = ColorRect.new()
    hud["nitro_bar"].color = C_GOLD
    hud["nitro_bar"].position = Vector2(VW - 190, 446)
    hud["nitro_bar"].size = Vector2(152, 8)
    hud["nitro_bar"].mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(hud["nitro_bar"])
    hud["shield_lbl"] = mk_lbl("", 16, Color(0.55, 0.95, 0.65))
    hud["shield_lbl"].position = Vector2(VW / 2 + 270, 110)
    hud["shield_lbl"].size = Vector2(270, 30)
    hud["shield_lbl"].horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    hud["shield_lbl"].add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
    hud["shield_lbl"].add_theme_constant_override("outline_size", 5)
    hud["shield_lbl"].visible = false
    s.add_child(hud["shield_lbl"])

func build_pause() -> void:
    var s := mk_screen("pause", Color(0.01, 0.02, 0.09, 0.48))
    panel(s, Vector2(VW - 424, 140), Vector2(384, 400))
    var t := mk_lbl("PAUSED", 40, Color.WHITE)
    display_font(t)
    t.position = Vector2(VW - 404, 168)
    t.size = Vector2(344, 54)
    t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    s.add_child(t)
    var vb := VBoxContainer.new()
    vb.position = Vector2(VW - 402, 248)
    vb.add_theme_constant_override("separation", 14)
    s.add_child(vb)
    var res := mk_btn("RESUME", C_GOLD, 340, 62)
    style_primary(res)
    style_angled_action(res, true, false)
    display_font(res)
    res.pressed.connect(func() -> void:
        state = "race"
        show_screen("hud"))
    vb.add_child(res)
    var rst := mk_btn("RESTART", C_PANEL, 340, 62)
    rst.pressed.connect(func() -> void: start_race())
    vb.add_child(rst)
    var home := mk_btn("MAIN MENU", C_PANEL, 340, 62)
    home.pressed.connect(func() -> void: show_screen("menu"))
    vb.add_child(home)

func build_results() -> void:
    var s := mk_screen("results", Color(0.01, 0.02, 0.09, 0.45))
    var rbg := TextureRect.new()
    rbg.texture = load("res://bg/results_bg.jpg")
    rbg.set_anchors_preset(Control.PRESET_FULL_RECT)
    rbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    rbg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    rbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(rbg)
    panel(s, Vector2(36, 84), Vector2(720, 500))
    var t := mk_lbl("RACE RESULTS", 38, C_GOLD)
    t.position = Vector2(58, 110)
    t.size = Vector2(720, 50)
    display_font(t)
    s.add_child(t)
    hud["res_score"] = mk_lbl("", 60, C_WHITE)
    display_font(hud["res_score"])
    hud["res_score"].position = Vector2(58, 164)
    hud["res_score"].size = Vector2(720, 70)
    hud["res_score"].horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    s.add_child(hud["res_score"])
    var card_pos := [Vector2(52, 252), Vector2(404, 252), Vector2(52, 350), Vector2(404, 350)]
    var card_cap := ["DISTANCE", "MAX SPEED", "COINS EARNED", "NEAR-MISS"]
    var card_key := ["res_d", "res_s", "res_c", "res_n"]
    for ci in range(4):
        panel(s, card_pos[ci], Vector2(336, 86))
        var cap := mk_lbl(card_cap[ci], 18, C_MUT)
        cap.position = card_pos[ci] + Vector2(18, 10)
        s.add_child(cap)
        var val := mk_lbl("", 27, C_GOLD if ci == 2 else Color.WHITE)
        gfont(val, true)
        val.position = card_pos[ci] + Vector2(18, 34)
        val.size = Vector2(300, 40)
        s.add_child(val)
        hud[card_key[ci]] = val
    hud["res_lbl"] = mk_lbl("", 20, C_GOLD)
    hud["res_lbl"].position = Vector2(342, 182)
    hud["res_lbl"].size = Vector2(385, 30)
    hud["res_lbl"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    s.add_child(hud["res_lbl"])
    var retry := mk_btn("↻   RETRY", C_GOLD, 340, 66)
    style_primary(retry)
    style_angled_action(retry, true, false)
    display_font(retry)
    retry.position = Vector2(52, 486)
    retry.pressed.connect(func() -> void: start_race())
    s.add_child(retry)
    var home := mk_btn("MAIN MENU", C_PANEL, 160, 66)
    home.add_theme_font_size_override("font_size", 16)
    home.position = Vector2(406, 486)
    home.pressed.connect(func() -> void: show_screen("menu"))
    s.add_child(home)

func bank_live_race() -> void:
    if not race_live:
        return
    race_live = false
    bank += int(coins * BANK_PER_PICKUP * map_reward())
    tot_dist += dist
    tot_coins += coins
    tot_nearmiss += near_miss
    tot_nitro += nitro_used
    add_day_stats()
    add_week_stats()
    best_speed = max(best_speed, int(max_spd * 3.6))
    best_survive = max(best_survive, race_time)
    best_dist = maxf(best_dist, dist)
    if score > int(map_best[sel_map]): map_best[sel_map] = score
    save_game()

func show_screen(sname: String) -> void:
    if sname != "hud" and sname != "pause" and sname != "over" and sname != "results":
        state = sname
    active_touches.clear()
    gas_held = false
    brake_held = false
    nitro_on = false
    steer = 0.0
    if hud_controls.size() > 0:
        sync_touch_flags()
    if sname != "hud" and engine_player != null and engine_player.playing:
        engine_player.stop()
    var world_vis := sname in ["hud", "pause", "over", "results", "review"]
    for fn in get_tree().get_nodes_in_group("flyover_parts"):
        (fn as Node3D).visible = world_vis
    for fn in get_tree().get_nodes_in_group("start_line"):
        (fn as Node3D).visible = world_vis
    orbit_touch = -1
    if sname == "cars" or sname == "garage":
        manual_pitch = 0.0
        drag_idle = 0.0
    if sname == "hud":
        if screens.has("pause") and screens["pause"].visible:
            resume_hint_t = 1.5
        player.rotation.y = 0.0
        if hud_controls.has("steer_l"):
            (hud_controls["steer_l"] as Button).visible = not opt_tilt
            (hud_controls["steer_r"] as Button).visible = not opt_tilt
        if hud.has("hud_hint"):
            hud["hud_hint"].text = "Phone tilt karo steer ke liye - RACE dabao - NITRO boost - HORN bhi hai!" if opt_tilt else "Hold RACE \u2022 Steer with < > \u2022 NITRO for boost \u2022 HORN bhi hai!"
    if show_car != sel_car:
        show_car = sel_car
        refresh_player_model()
    var showcase := sname in ["menu", "cars", "garage", "welcome"]
    var preview := sname in ["garage", "cars"]
    if preview_key != null:
        preview_key.visible = preview
        preview_fill.visible = preview
        preview_key.light_color = Color(1.0, 0.84, 0.67) if sname == "garage" else Color(0.98, 0.97, 0.92)
        preview_fill.light_color = Color(0.70, 0.82, 1.0)
        preview_fill.light_energy = 0.9
        preview_shadow.visible = preview
        sun.visible = not preview
        camera.environment = preview_environment if preview else null
    if platform != null:
        platform.visible = sname == "cars" and not flow_mode
        plat_ring.visible = platform.visible
        spot.visible = showcase and not preview
    if player != null:
        player.visible = (sname != "menu" and sname != "welcome")
    for fn in get_tree().get_nodes_in_group("garage_bg"):
        (fn as Node3D).visible = (sname == "garage")
    for fn in get_tree().get_nodes_in_group("showroom_bg"):
        (fn as Node3D).visible = (sname == "cars")
    for fn in get_tree().get_nodes_in_group("menu_bg"):
        (fn as Node3D).visible = (sname == "menu")
    for fn in get_tree().get_nodes_in_group("welcome_bg"):
        (fn as Node3D).visible = (sname == "welcome")
    for sg in segments:
        (sg as Node3D).visible = not (sname == "garage" or sname == "cars" or sname == "menu" or sname == "welcome")
    if showcase:
        player_x = 0.0
        if player != null:
            if sname == "cars": player.position = Vector3(0.4, 0.12, 1.55) + SHOW_OFF[show_car]
            elif sname == "welcome": player.position = Vector3(-0.3, 0.12, 2.25)
            elif sname == "garage": player.position = Vector3(0.2, 0.12, 1.25) + SHOW_OFF[sel_car]
            else: player.position = Vector3(0, 0.12, 0)
    elif camera != null:
        camera.h_offset = 0.0
        camera.v_offset = 0.0
    for k in screens.keys():
        screens[k].visible = (k == sname) or (sname in ["pause", "over", "results"] and k == "hud" and false)
    if w_title != null:
        w_title.visible = false
        w_sub.visible = false
    if w_tag != null:
        w_tag.visible = (sname == "welcome")
    for fl in flames:
        (fl as MeshInstance3D).visible = false
    if sname == "menu":
        bank_live_race()
        for t in traffic: t.node.queue_free()
        traffic.clear()
        for c in coin_list: c.queue_free()
        coin_list.clear()
    if sname not in ["hud", "pause", "review", "over", "results"]:
        for item in traffic:
            (item.node as Node3D).hide()
        for coin in coin_list:
            (coin as Node3D).hide()
    if sname == "maps": apply_map(sel_map)
    update_headlights()
    refresh_labels()

func update_headlights() -> void:
    var on: bool = sel_map == 3 and (state == "race" or state == "pause" or state == "over" or state == "results")
    for h in headlight_nodes:
        (h as Node3D).visible = on

func mission_prog(i: int) -> int:
    match i:
        0: return int(tot_dist)
        1: return tot_coins
        2: return best_speed
        3: return tot_nearmiss
        4: return int(tot_nitro)
        5: return int(best_survive)
    return 0

func refresh_hud() -> void:
    if not hud.has("hud_dist"): return
    if hud.has("shield_lbl"):
        var sl := hud["shield_lbl"] as Label
        sl.visible = sel_car == 4
        sl.text = "SHIELD: READY" if not shield_used else "SHIELD: USED"
        sl.add_theme_color_override("font_color", Color(0.55, 0.95, 0.65) if not shield_used else Color(0.75, 0.78, 0.82))
    hud["hud_dist"].text = "%.2f km" % (dist / 1000.0)
    hud["hud_mid"].text = "Coins: %d" % coins
    hud["hud_score"].text = "%d" % score
    hud["hud_speed"].text = "%d" % int(speed * 3.6)
    hud["hud_hint"].visible = (races_played < 3 and race_time < 6.0) or resume_hint_t > 0.0
    var nb: ColorRect = hud["nitro_bar"]
    nb.size.x = 152.0 * clampf(nitro / 100.0, 0.0, 1.0)
    var sf: ColorRect = hud["speed_fill"]
    var frac: float = clampf(speed * 3.6 / 240.0, 0.0, 1.0)
    sf.size = Vector2(260.0 * frac, 10)
    sf.color = Color(0.30, 0.90, 0.40).lerp(Color(1.0, 0.80, 0.10), clampf(frac * 1.6, 0.0, 1.0)).lerp(Color(1.0, 0.25, 0.20), clampf((frac - 0.75) * 4.0, 0.0, 1.0))
    var speed_fraction := clampf(speed * 3.6 / 280.0, 0.0, 1.0)
    var lit := int(round(speed_fraction * speed_segs.size()))
    for index in range(speed_segs.size()):
        speed_segs[index].color = speed_seg_cols[index] if index < lit else Color(0.23, 0.25, 0.29)

func refresh_labels() -> void:
    var ct := "Coins: %d" % bank
    for k in ["menu_coins", "garage_coins", "cars_coins", "mis_coins", "maps_coins"]:
        if hud.has(k): hud[k].text = ct
    if hud.has("menu_info"):
        hud["menu_info"].text = "High Score: %d   •   %s" % [high, CAR_NAMES[sel_car]]
    if hud.has("menu_high"):
        hud["menu_high"].text = "★ BEST %d" % high
    if hud.has("daily_btn"):
        hud["daily_btn"].text = "DAILY REWARD: CLAIM +500" if last_daily != Time.get_date_string_from_system() else "DAILY REWARD: CLAIMED"
    if hud.has("car_action"):
        if hud.has("cars_title"): hud["cars_title"].text = "SELECT CAR" if flow_mode else "SHOWROOM"
        var ci2 := show_car
        hud["car_name"].text = CAR_NAMES[ci2]
        var sub := "Top Speed %d km/h" % int((CAR_TOP[ci2] + float(upg[0]) * 1.2) * 3.6)
        if ci2 == sel_car: sub += "   •   ★ SELECTED"
        elif owned[ci2]: sub += "   •   OWNED"
        else: sub += "   •   Price: %d coins" % CAR_PRICE[ci2]
        hud["car_sub"].text = sub
        if ci2 == sel_car: hud["car_action"].text = "★ SELECTED"
        elif owned[ci2]: hud["car_action"].text = "SELECT"
        elif bank >= CAR_PRICE[ci2]: hud["car_action"].text = "BUY VEHICLE - %d COINS" % CAR_PRICE[ci2]
        else: hud["car_action"].text = "LOCKED - %d COINS" % CAR_PRICE[ci2]
        if flow_mode and owned[ci2]: hud["car_action"].text = "NEXT: SELECT MAP"
        var ab := hud["car_action"] as Button
        ab.disabled = not owned[ci2] and bank < CAR_PRICE[ci2]
        ab.add_theme_font_size_override("font_size", 20)
        ab.get_child(0).queue_redraw()
        var top_kmh := int((CAR_TOP[ci2] + float(upg[0]) * 1.2) * 3.6)
        var acc := 9.0 + float(upg[3]) * 0.9
        var han := 7.5 + float(upg[1]) * 0.5
        var brk := 34.0 + float(upg[2]) * 3.0
        var bars: Array = hud["car_bars"]
        var vals: Array = hud["car_vals"]
        bars[0].value = top_kmh / 240.0 * 100.0
        bars[1].value = acc / 14.0 * 100.0
        bars[2].value = han / 11.0 * 100.0
        bars[3].value = brk / 55.0 * 100.0
        vals[0].text = "%d km/h" % top_kmh
        vals[1].text = "%.1f" % acc
        vals[2].text = "%.1f" % han
        vals[3].text = "%d" % int(brk)
        var maxi := 0
        for j in range(1, 4):
            if bars[j].value > bars[maxi].value: maxi = j
        for j in range(4):
            (bars[j].get_theme_stylebox("fill") as StyleBoxFlat).bg_color = C_GOLD if j == maxi else C_GOLD.darkened(0.20)
    if hud.has("maps_sum"):
        hud["maps_sum"].text = "%s  •  %s  •  Reward x%.1f" % [MAP_NAMES[sel_map], MAP_DIFF[sel_map], MAP_REWARD[sel_map] * (1.5 if sel_map == featured_map() else 1.0)]
    if hud.has("garage_car"):
        hud["garage_car"].text = "%s  •  %s" % [CAR_NAMES[sel_car], CAR_PAINT_NAMES[sel_car][clampi(paint_idx, 0, 2)]]
    rebuild_dynamic()
    if hud.has("daily_lbl"):
        var avail := last_daily != Time.get_date_string_from_system() and int(Time.get_unix_time_from_system()) >= last_claim_unix + 20 * 3600
        hud["daily_lbl"].text = "Aaj ka reward: +500 coins" if avail else "Aaj ka reward mil gaya - kal phir aana!"
        hud["daily_claim"].disabled = not avail
    if hud.has("res_lbl"):
        if hud.has("res_d"):
            hud["res_d"].text = "%.2f km" % (dist / 1000.0)
            hud["res_s"].text = "%d km/h" % int(max_spd * 3.6)
            hud["res_c"].text = "+%d" % int(coins * BANK_PER_PICKUP * map_reward())
            hud["res_n"].text = "%d  (best x%d)" % [near_miss, nm_best]
        var res_txt := "BEST  " + format_number(high)
        if new_best:
            res_txt += "  •  NEW BEST"
        elif map_best_hit:
            res_txt += "  •  MAP BEST"
        hud["res_lbl"].text = res_txt
        res_target = score
        res_shown = 0.0
        if hud.has("res_score"): hud["res_score"].text = "0"

func clear_box(box: Container) -> void:
    for child in box.get_children():
        box.remove_child(child)
        child.queue_free()

func rebuild_dynamic() -> void:
    if hud.has("menu_maps"):
        clear_box(hud["menu_maps"])
        for i in range(5):
            var b := mk_btn(MAP_NAMES[i], SKY_TOP[i].darkened(0.25), (sheet_w() - 84.0) / 5.0, 46)
            b.add_theme_font_size_override("font_size", 18)
            if i == sel_map: hl_btn(b)
            var idx := i
            b.pressed.connect(func() -> void:
                apply_map(idx)
                refresh_labels())
            hud["menu_maps"].add_child(b)
    if hud.has("map_cards"):
        clear_box(hud["map_cards"])
        hud["map_preview"].texture = load(MAP_ART_PATHS[sel_map])
        var card_width := (VW * 0.45 - 46.0) / 2.0
        for index in [0, 3, 1, 2, 4]:
            var map_index: int = index
            var card := mk_btn("", C_PANEL, card_width, 154)
            card.clip_contents = true
            var thumb := TextureRect.new()
            thumb.texture = load(MAP_ART_PATHS[map_index])
            thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
            thumb.position = Vector2(3, 3)
            thumb.size = Vector2(card_width - 6, 148)
            thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(thumb)
            var caption_bg := ColorRect.new()
            caption_bg.color = Color(0.03, 0.04, 0.06, 0.92)
            caption_bg.position = Vector2(3, 116)
            caption_bg.size = Vector2(card_width - 6, 35)
            caption_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(caption_bg)
            var caption := mk_lbl(MAP_NAMES[map_index] + ("  ✓" if map_index == sel_map else ""), 19, C_GOLD if map_index == sel_map else C_WHITE)
            gfont(caption)
            caption.position = Vector2(12, 120)
            caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(caption)
            if map_index == sel_map: hl_btn(card)
            card.pressed.connect(func() -> void:
                apply_map(map_index)
                refresh_labels())
            hud["map_cards"].add_child(card)
    if hud.has("garage_rows"):
        clear_box(hud["garage_rows"])
        var names := ["Speed", "Handling", "Braking", "Acceleration"]
        for i in range(4):
            var row := HBoxContainer.new()
            row.add_theme_constant_override("separation", 12)
            var fx := ""
            if i == 0:
                var t0 := int((CAR_TOP[sel_car] + float(upg[0]) * 1.2) * 3.6)
                fx = "Top %d km/h" % t0 if upg[i] >= 5 else "Top %d → %d km/h" % [t0, int((CAR_TOP[sel_car] + float(upg[0] + 1) * 1.2) * 3.6)]
            elif i == 1:
                var h0 := 7.5 + float(upg[1]) * 0.5
                fx = "Steer %.1f" % h0 if upg[i] >= 5 else "Steer %.1f → %.1f" % [h0, h0 + 0.5]
            elif i == 2:
                var b0 := 34 + int(upg[2]) * 3
                fx = "Brake %d" % b0 if upg[i] >= 5 else "Brake %d → %d" % [b0, b0 + 3]
            else:
                var a0 := 9.0 + float(upg[3]) * 0.9
                fx = "Accel %.1f" % a0 if upg[i] >= 5 else "Accel %.1f → %.1f" % [a0, a0 + 0.9]
            var l := mk_lbl("%s  •  LEVEL %d\n%s" % [names[i], upg[i], fx], 17, C_WHITE)
            l.custom_minimum_size = Vector2(166, 50)
            row.add_child(l)
            var bar := ProgressBar.new()
            bar.min_value = 0
            bar.max_value = 5
            bar.value = upg[i]
            bar.custom_minimum_size = Vector2(96, 12)
            bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            bar.show_percentage = false
            var bbg := StyleBoxFlat.new()
            bbg.bg_color = Color(0.19, 0.19, 0.20)
            bbg.set_corner_radius_all(4)
            bar.add_theme_stylebox_override("background", bbg)
            var bfl := StyleBoxFlat.new()
            bfl.bg_color = C_GOLD
            bfl.set_corner_radius_all(4)
            bar.add_theme_stylebox_override("fill", bfl)
            row.add_child(bar)
            var cost: int = 100 + int(upg[i]) * 100
            var ub := mk_btn("MAX" if upg[i] >= 5 else "UPGRADE  %d" % cost, C_PANEL, 122, 48)
            style_btn(ub, Color(0.12, 0.12, 0.13))
            ub.add_theme_color_override("font_color", C_GOLD)
            ub.add_theme_font_size_override("font_size", 16)
            ub.disabled = upg[i] >= 5 or bank < cost
            var idx3 := i
            ub.pressed.connect(func() -> void:
                var c2: int = 100 + int(upg[idx3]) * 100
                if upg[idx3] < 5 and bank >= c2:
                    bank -= c2
                    upg[idx3] += 1
                    save_game()
                    refresh_labels())
            row.add_child(ub)
            hud["garage_rows"].add_child(row)
    if hud.has("paint_row"):
        clear_box(hud["paint_row"])
        for i in range(CAR_PAINTS[sel_car].size()):
            var pc: Color = CAR_PAINTS[sel_car][i]
            var pb := mk_btn("✓" if i == paint_idx else "", pc, 62, 62)
            round_btn(pb, 31)
            pb.add_theme_font_size_override("font_size", 22)
            if i == paint_idx: hl_btn(pb)
            if pc.get_luminance() > 0.55:
                pb.add_theme_color_override("font_color", Color(0.05, 0.05, 0.08))
            var idx4 := i
            pb.pressed.connect(func() -> void:
                paint_idx = idx4
                set_car_paint()
                save_game()
                refresh_labels())
            hud["paint_row"].add_child(pb)
    if hud.has("car_cards"):
        clear_box(hud["car_cards"])
        var cw: float = (VW - 56.0 - 10.0 * float(CAR_NAMES.size() - 1)) / float(CAR_NAMES.size())
        for i in range(CAR_NAMES.size()):
            var card := Panel.new()
            card.custom_minimum_size = Vector2(cw, 142)
            card.size = Vector2(cw, 142)
            card.mouse_filter = Control.MOUSE_FILTER_IGNORE
            var csb := StyleBoxFlat.new()
            csb.bg_color = Color(0.12, 0.12, 0.135, 0.96) if i == show_car else Color(0.075, 0.075, 0.083, 0.96)
            csb.set_corner_radius_all(7)
            csb.set_border_width_all(2)
            csb.border_color = C_GOLD if i == show_car else Color(0.32, 0.31, 0.29)
            card.add_theme_stylebox_override("panel", csb)
            hud["car_cards"].add_child(card)

            var topmark := ColorRect.new()
            topmark.color = C_GOLD if i == sel_car else (C_BLUE if i == show_car else Color(0.18, 0.30, 0.45))
            topmark.position = Vector2(12, 0)
            topmark.size = Vector2(cw - 24, 4)
            topmark.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(topmark)

            var thumb := TextureRect.new()
            thumb.texture = load("res://ui/preview_car_%d.png" % i)
            thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            thumb.position = Vector2(5, 5)
            thumb.size = Vector2(cw - 10, 76)
            thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(thumb)
            var title := mk_lbl(CAR_NAMES[i], 15, C_WHITE)
            gfont(title)
            title.position = Vector2(10, 76)
            title.size = Vector2(cw - 20, 28)
            title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
            title.clip_text = true
            title.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(title)

            var speed_lbl := mk_lbl("%d km/h" % int((CAR_TOP[i] + float(upg[0]) * 1.2) * 3.6), 15, C_MUT)
            speed_lbl.position = Vector2(8, 97)
            speed_lbl.size = Vector2(cw - 16, 24)
            speed_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
            speed_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(speed_lbl)

            var status := "★ SELECTED" if i == sel_car else ("OWNED" if owned[i] else "%s COINS" % format_number(CAR_PRICE[i]))
            var status_color := C_GOLD if i == sel_car else (C_BLUE if owned[i] else C_MUT)
            var status_lbl := mk_lbl(status, 14, status_color)
            status_lbl.position = Vector2(6, 117)
            status_lbl.size = Vector2(cw - 12, 21)
            status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
            status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(status_lbl)

            var click := Button.new()
            click.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
            click.flat = true
            click.focus_mode = Control.FOCUS_NONE
            click.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
            click.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
            click.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
            click.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
            var idx5: int = i
            click.pressed.connect(func() -> void:
                play_sfx("click")
                show_car = idx5
                refresh_player_model(show_car)
                refresh_labels())
            card.add_child(click)
    if hud.has("mis_rows"):
        clear_box(hud["mis_rows"])
        for i in range(6):
            var row := HBoxContainer.new()
            row.add_theme_constant_override("separation", 14)
            var prog := mission_prog(i)
            var done0: bool = prog >= int(MISS_TGT[i])
            var vb := VBoxContainer.new()
            vb.add_theme_constant_override("separation", 2)
            var tl := mk_lbl(MISS_TXT[i], 18, Color.WHITE)
            vb.add_child(tl)
            var mtxt := "%.1f / %.0f km" % [minf(float(prog), float(MISS_TGT[i])) / 1000.0, float(MISS_TGT[i]) / 1000.0] if i == 0 else "%d / %d" % [mini(prog, MISS_TGT[i]), MISS_TGT[i]]
            var sl := mk_lbl("%s   •   Reward %d coins" % [mtxt, MISS_RWD[i]], 15, C_MUT)
            vb.add_child(sl)
            vb.custom_minimum_size = Vector2(520, 52)
            row.add_child(vb)
            var bar := ProgressBar.new()
            bar.min_value = 0
            bar.max_value = MISS_TGT[i]
            bar.value = mini(prog, MISS_TGT[i])
            bar.custom_minimum_size = Vector2(300, 20)
            bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            bar.show_percentage = false
            var mbg := StyleBoxFlat.new()
            mbg.bg_color = Color(0.10, 0.14, 0.24, 0.9)
            mbg.set_corner_radius_all(5)
            bar.add_theme_stylebox_override("background", mbg)
            var mfl := StyleBoxFlat.new()
            mfl.bg_color = C_GOLD if done0 else C_BLUE
            mfl.set_corner_radius_all(5)
            bar.add_theme_stylebox_override("fill", mfl)
            row.add_child(bar)
            var mb := mk_btn("CLAIMED ✓" if claimed[i] else ("CLAIM" if done0 else "GO"), C_PANEL, 170, 48)
            if done0 and not claimed[i]:
                style_primary(mb)
                mb.add_theme_font_size_override("font_size", 20)
            mb.disabled = claimed[i]
            var idx6 := i
            mb.pressed.connect(func() -> void:
                if claimed[idx6]: return
                if mission_prog(idx6) >= MISS_TGT[idx6]:
                    claimed[idx6] = true
                    bank += MISS_RWD[idx6]
                    save_game()
                else:
                    show_screen("maps")
                refresh_labels())
            row.add_child(mb)
            hud["mis_rows"].add_child(row)
    if hud.has("wk_rows"):
        check_week_reset()
        clear_box(hud["wk_rows"])
        for i in range(5):
            var row := HBoxContainer.new()
            row.add_theme_constant_override("separation", 14)
            var prog := week_prog(i)
            var ptxt := ""
            if i == 0: ptxt = "%.1f / 25 km" % (minf(prog, WK_TGT[i]) / 1000.0)
            elif i == 3: ptxt = "%d / 120 sec" % int(minf(prog, WK_TGT[i]))
            else: ptxt = "%d / %d" % [int(minf(prog, WK_TGT[i])), int(WK_TGT[i])]
            var l := mk_lbl("%s  •  %s  •  +%d" % [WK_TXT[i], ptxt, WK_RWD[i]], 16, Color.WHITE)
            l.custom_minimum_size = Vector2(600, 30)
            row.add_child(l)
            var wbar := ProgressBar.new()
            wbar.min_value = 0
            wbar.max_value = WK_TGT[i]
            wbar.value = minf(prog, WK_TGT[i])
            wbar.custom_minimum_size = Vector2(190, 16)
            wbar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            wbar.show_percentage = false
            var wbg := StyleBoxFlat.new()
            wbg.bg_color = Color(0.10, 0.14, 0.24, 0.9)
            wbg.set_corner_radius_all(4)
            wbar.add_theme_stylebox_override("background", wbg)
            var wfl := StyleBoxFlat.new()
            wfl.bg_color = C_GOLD if prog >= WK_TGT[i] else C_BLUE
            wfl.set_corner_radius_all(4)
            wbar.add_theme_stylebox_override("fill", wfl)
            row.add_child(wbar)
            var done: bool = prog >= WK_TGT[i]
            var wb := mk_btn("CLAIMED ✓" if wk_claimed[i] else ("CLAIM" if done else "GO"), C_PANEL, 150, 30)
            if done and not wk_claimed[i]:
                style_primary(wb)
            wb.add_theme_font_size_override("font_size", 16)
            wb.disabled = wk_claimed[i]
            var idx9 := i
            wb.pressed.connect(func() -> void:
                if wk_claimed[idx9]: return
                if week_prog(idx9) >= WK_TGT[idx9]:
                    wk_claimed[idx9] = true
                    bank += WK_RWD[idx9]
                    save_game()
                else:
                    show_screen("maps")
                refresh_labels())
            row.add_child(wb)
            hud["wk_rows"].add_child(row)
        var all_done := true
        for i2 in range(5):
            if week_prog(i2) < WK_TGT[i2]: all_done = false
        var brow := HBoxContainer.new()
        brow.add_theme_constant_override("separation", 14)
        var bl2 := mk_lbl("SAARE WEEKLY COMPLETE  •  BONUS +%d" % WK_BONUS, 16, C_GOLD)
        bl2.custom_minimum_size = Vector2(600, 30)
        brow.add_child(bl2)
        var bb := mk_btn("CLAIMED ✓" if wk_bonus else ("CLAIM" if all_done else "GO"), C_PANEL, 150, 30)
        if all_done and not wk_bonus:
            style_primary(bb)
        bb.add_theme_font_size_override("font_size", 16)
        bb.disabled = wk_bonus
        bb.pressed.connect(func() -> void:
            if wk_bonus: return
            var ok := true
            for j in range(5):
                if week_prog(j) < WK_TGT[j]: ok = false
            if ok:
                wk_bonus = true
                bank += WK_BONUS
                save_game()
            else:
                show_screen("maps")
            refresh_labels())
        brow.add_child(bb)
        hud["wk_rows"].add_child(brow)
    if hud.has("daily_rows"):
        check_daily_reset()
        clear_box(hud["daily_rows"])
        for i in range(3):
            var row := HBoxContainer.new()
            row.add_theme_constant_override("separation", 14)
            var prog := daily_prog(i)
            var ptxt := "%.1f / %.0f km" % [minf(prog, DT_TGT[i]) / 1000.0, DT_TGT[i] / 1000.0] if i == 0 else "%d / %d" % [mini(int(prog), int(DT_TGT[i])), int(DT_TGT[i])]
            var l := mk_lbl("%s\n%s   \u2022   Reward %d coins" % [DT_TXT[i], ptxt, DT_RWD[i]], 19, Color.WHITE)
            l.custom_minimum_size = Vector2(560, 56)
            row.add_child(l)
            var dbar := ProgressBar.new()
            dbar.min_value = 0
            dbar.max_value = DT_TGT[i]
            dbar.value = minf(prog, DT_TGT[i])
            dbar.custom_minimum_size = Vector2(220, 18)
            dbar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            dbar.show_percentage = false
            var dbg := StyleBoxFlat.new()
            dbg.bg_color = Color(0.10, 0.14, 0.24, 0.9)
            dbg.set_corner_radius_all(5)
            dbar.add_theme_stylebox_override("background", dbg)
            var dfl := StyleBoxFlat.new()
            dfl.bg_color = C_GOLD if prog >= DT_TGT[i] else C_BLUE
            dfl.set_corner_radius_all(5)
            dbar.add_theme_stylebox_override("fill", dfl)
            row.add_child(dbar)
            var done: bool = prog >= DT_TGT[i]
            var db := mk_btn("CLAIMED \u2713" if dt_claimed[i] else ("CLAIM +%d" % DT_RWD[i] if done else "GO"), C_PANEL, 190, 52)
            if done and not dt_claimed[i]:
                style_primary(db)
                db.add_theme_font_size_override("font_size", 20)
            db.disabled = dt_claimed[i]
            var idx8 := i
            db.pressed.connect(func() -> void:
                if dt_claimed[idx8]: return
                if daily_prog(idx8) >= DT_TGT[idx8]:
                    dt_claimed[idx8] = true
                    bank += DT_RWD[idx8]
                    save_game()
                else:
                    show_screen("maps")
                refresh_labels())
            row.add_child(db)
            hud["daily_rows"].add_child(row)
    if hud.has("set_rows"):
        clear_box(hud["set_rows"])
        var sel_col := Color(0.05, 0.35, 0.65)
        var ah := mk_lbl("AUDIO", 18, C_GOLD)
        gfont(ah)
        hud["set_rows"].add_child(ah)
        for i in range(2):
            var row := HBoxContainer.new()
            row.add_theme_constant_override("separation", 12)
            var is_mus := i == 0
            var onv: bool = opt_music if is_mus else opt_sfx
            var tb := mk_btn("%s: %s" % ["Music" if is_mus else "Sound FX", "ON" if onv else "OFF"], sel_col if onv else C_PANEL, 190, 50)
            tb.add_theme_font_size_override("font_size", 19)
            var idxs := i
            tb.pressed.connect(func() -> void:
                if idxs == 0: opt_music = not opt_music
                else: opt_sfx = not opt_sfx
                apply_audio()
                save_game()
                refresh_labels())
            row.add_child(tb)
            var sl := HSlider.new()
            sl.min_value = 0
            sl.max_value = 100
            sl.step = 1
            sl.value = music_vol if is_mus else sfx_vol
            sl.custom_minimum_size = Vector2(250, 50)
            sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            var idxv := i
            sl.value_changed.connect(func(v: float) -> void:
                if idxv == 0: music_vol = int(v)
                else: sfx_vol = int(v)
                apply_audio()
                save_game())
            sl.drag_ended.connect(func(_vc: bool) -> void: refresh_labels())
            row.add_child(sl)
            var vl := mk_lbl("%d%%" % (music_vol if is_mus else sfx_vol), 18, Color.WHITE)
            vl.custom_minimum_size = Vector2(58, 50)
            vl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
            row.add_child(vl)
            hud["set_rows"].add_child(row)
        var dh := mk_lbl("DISPLAY & CONTROLS", 18, C_GOLD)
        gfont(dh)
        hud["set_rows"].add_child(dh)
        var grow := HBoxContainer.new()
        grow.add_theme_constant_override("separation", 10)
        var gfx_names := ["Low", "Medium", "High"]
        for gi in range(3):
            var gsel := gi == opt_gfx
            var gb2 := mk_btn(("Graphics: " if gi == 0 else "") + gfx_names[gi], sel_col if gsel else C_PANEL, 183, 50)
            gb2.add_theme_font_size_override("font_size", 18)
            var idxg := gi
            gb2.pressed.connect(func() -> void:
                opt_gfx = idxg
                apply_gfx()
                save_game()
                refresh_labels())
            grow.add_child(gb2)
        hud["set_rows"].add_child(grow)
        var crow := HBoxContainer.new()
        crow.add_theme_constant_override("separation", 10)
        for ci in range(2):
            var csel := (ci == 1) == opt_tilt
            var cb2 := mk_btn(("Controls: " if ci == 0 else "") + ("Buttons" if ci == 0 else "Sensor (Tilt)"), sel_col if csel else C_PANEL, 280, 50)
            cb2.add_theme_font_size_override("font_size", 18)
            var idxc := ci
            cb2.pressed.connect(func() -> void:
                opt_tilt = idxc == 1
                save_game()
                refresh_labels())
            crow.add_child(cb2)
        hud["set_rows"].add_child(crow)
        var rb2 := mk_btn("Crash Review: %s" % ("ON" if opt_review else "OFF"), sel_col if opt_review else C_PANEL, 570, 50)
        rb2.add_theme_font_size_override("font_size", 19)
        rb2.pressed.connect(func() -> void:
            opt_review = not opt_review
            save_game()
            refresh_labels())
        hud["set_rows"].add_child(rb2)
        var vb2 := mk_btn("Vibration: %s" % ("ON" if opt_vib else "OFF"), sel_col if opt_vib else C_PANEL, 570, 50)
        vb2.add_theme_font_size_override("font_size", 19)
        vb2.pressed.connect(func() -> void:
            opt_vib = not opt_vib
            save_game()
            refresh_labels())
        hud["set_rows"].add_child(vb2)
        var cred := mk_lbl("Test car: 'Rear-Engine Sports Coupe' by vinish.dev (CC BY 4.0) - Traffic: Mint.gg (CC0)", 13, Color(0.55, 0.62, 0.75))
        hud["set_rows"].add_child(cred)

func daily_prog(i: int) -> float:
    if i == 0: return day_dist
    if i == 1: return float(day_coins)
    return float(day_nm)

func check_daily_reset() -> void:
    if max_seen_unix > 0 and int(Time.get_unix_time_from_system()) < max_seen_unix - 600:
        return
    var today := Time.get_date_string_from_system()
    if daily_date != today:
        daily_date = today
        day_dist = 0.0
        day_coins = 0
        day_nm = 0
        dt_claimed = [false, false, false]

func add_day_stats() -> void:
    check_daily_reset()
    day_dist += dist
    day_coins += coins
    day_nm += near_miss

func cur_week_id() -> int:
    var days: int = int(Time.get_unix_time_from_system()) / 86400
    return (days + 3) / 7

func featured_map() -> int:
    return cur_week_id() % 5

func map_reward() -> float:
    return MAP_REWARD[sel_map] * (1.5 if sel_map == featured_map() else 1.0)

func check_week_reset() -> void:
    if max_seen_unix > 0 and int(Time.get_unix_time_from_system()) < max_seen_unix - 600:
        return
    var w := cur_week_id()
    if week_id != w:
        week_id = w
        wk_dist = 0.0
        wk_coins = 0
        wk_nm = 0
        wk_nitro = 0.0
        wk_surv = 0
        wk_claimed = [false, false, false, false, false]
        wk_bonus = false

func add_week_stats() -> void:
    check_week_reset()
    wk_dist += dist
    wk_coins += coins
    wk_nm += near_miss
    wk_nitro += nitro_used

func week_prog(i: int) -> float:
    match i:
        0: return wk_dist
        1: return float(wk_nm)
        2: return float(wk_coins)
        3: return wk_nitro
        4: return float(wk_surv)
    return 0.0

func save_game() -> void:
    max_seen_unix = maxi(max_seen_unix, int(Time.get_unix_time_from_system()))
    var cfg := ConfigFile.new()
    cfg.set_value("p", "bank", bank)
    cfg.set_value("p", "high", high)
    cfg.set_value("p", "sel_car", sel_car)
    cfg.set_value("p", "owned", owned)
    cfg.set_value("p", "paint", paint_idx)
    cfg.set_value("p", "upg", upg)
    cfg.set_value("p", "sel_map", sel_map)
    cfg.set_value("p", "claimed", claimed)
    cfg.set_value("p", "tot_dist", tot_dist)
    cfg.set_value("p", "tot_coins", tot_coins)
    cfg.set_value("p", "tot_nearmiss", tot_nearmiss)
    cfg.set_value("p", "tot_nitro", tot_nitro)
    cfg.set_value("p", "best_speed", best_speed)
    cfg.set_value("p", "best_survive", best_survive)
    cfg.set_value("p", "best_dist", best_dist)
    cfg.set_value("p", "last_daily", last_daily)
    cfg.set_value("p", "daily_date", daily_date)
    cfg.set_value("p", "day_dist", day_dist)
    cfg.set_value("p", "day_coins", day_coins)
    cfg.set_value("p", "day_nm", day_nm)
    cfg.set_value("p", "dt_claimed", dt_claimed)
    cfg.set_value("p", "map_best", map_best)
    cfg.set_value("p", "week_id", week_id)
    cfg.set_value("p", "wk_dist", wk_dist)
    cfg.set_value("p", "wk_coins", wk_coins)
    cfg.set_value("p", "wk_nm", wk_nm)
    cfg.set_value("p", "wk_nitro", wk_nitro)
    cfg.set_value("p", "wk_surv", wk_surv)
    cfg.set_value("p", "wk_claimed", wk_claimed)
    cfg.set_value("p", "wk_bonus", wk_bonus)
    cfg.set_value("p", "music", opt_music)
    cfg.set_value("p", "sfx", opt_sfx)
    cfg.set_value("p", "vib", opt_vib)
    cfg.set_value("p", "gfx", opt_gfx)
    cfg.set_value("p", "tilt", opt_tilt)
    cfg.set_value("p", "review", opt_review)
    cfg.set_value("p", "mvol", music_vol)
    cfg.set_value("p", "svol", sfx_vol)
    cfg.set_value("p", "races", races_played)
    cfg.set_value("p", "last_claim_unix", last_claim_unix)
    cfg.set_value("p", "max_seen_unix", max_seen_unix)
    var tmp_path := SAVE_PATH + ".tmp"
    cfg.save(tmp_path)
    var gpath := ProjectSettings.globalize_path(SAVE_PATH)
    var gtmp := ProjectSettings.globalize_path(tmp_path)
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.copy_absolute(gpath, gpath + ".bak")
        DirAccess.remove_absolute(gpath)
    DirAccess.rename_absolute(gtmp, gpath)

func load_game() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) != OK:
        if cfg.load(SAVE_PATH + ".bak") != OK: return
    bank = cfg.get_value("p", "bank", 500)
    bank = maxi(bank, 0)
    high = cfg.get_value("p", "high", 0)
    high = maxi(high, 0)
    sel_car = clampi(int(cfg.get_value("p", "sel_car", 0)), 0, CAR_NAMES.size() - 1)
    var loaded_owned: Array = cfg.get_value("p", "owned", [true, false, false, false, false])
    owned = []
    for k in range(CAR_NAMES.size()): owned.append(k == 0)
    for oi in range(mini(loaded_owned.size(), owned.size())):
        owned[oi] = bool(loaded_owned[oi])
    owned[0] = true
    if owned.size() > 5: owned[5] = true # TEST coupe (v6.4) hamesha owned
    if not owned[sel_car]: sel_car = 0
    paint_idx = clampi(int(cfg.get_value("p", "paint", 0)), 0, 2)
    upg = cfg.get_value("p", "upg", [0, 0, 0, 0])
    sel_map = cfg.get_value("p", "sel_map", 0)
    claimed = cfg.get_value("p", "claimed", [false, false, false, false, false, false])
    var cld: Array = [false, false, false, false, false, false]
    for ci3 in range(mini(claimed.size(), 6)): cld[ci3] = bool(claimed[ci3])
    claimed = cld
    tot_dist = cfg.get_value("p", "tot_dist", 0.0)
    tot_coins = cfg.get_value("p", "tot_coins", 0)
    tot_nearmiss = cfg.get_value("p", "tot_nearmiss", 0)
    tot_nitro = cfg.get_value("p", "tot_nitro", 0.0)
    best_speed = cfg.get_value("p", "best_speed", 0)
    best_survive = cfg.get_value("p", "best_survive", 0.0)
    best_dist = cfg.get_value("p", "best_dist", 0.0)
    last_daily = cfg.get_value("p", "last_daily", "")
    last_claim_unix = int(cfg.get_value("p", "last_claim_unix", 0))
    max_seen_unix = int(cfg.get_value("p", "max_seen_unix", 0))
    daily_date = cfg.get_value("p", "daily_date", "")
    day_dist = cfg.get_value("p", "day_dist", 0.0)
    day_coins = cfg.get_value("p", "day_coins", 0)
    day_nm = cfg.get_value("p", "day_nm", 0)
    var ldt: Array = cfg.get_value("p", "dt_claimed", [false, false, false])
    dt_claimed = [false, false, false]
    for di in range(mini(ldt.size(), 3)): dt_claimed[di] = bool(ldt[di])
    var lmb: Array = cfg.get_value("p", "map_best", [0, 0, 0, 0, 0])
    map_best = [0, 0, 0, 0, 0]
    for mbi in range(mini(lmb.size(), 5)): map_best[mbi] = maxi(int(lmb[mbi]), 0)
    week_id = int(cfg.get_value("p", "week_id", -1))
    wk_dist = cfg.get_value("p", "wk_dist", 0.0)
    wk_coins = int(cfg.get_value("p", "wk_coins", 0))
    wk_nm = int(cfg.get_value("p", "wk_nm", 0))
    wk_nitro = cfg.get_value("p", "wk_nitro", 0.0)
    wk_surv = int(cfg.get_value("p", "wk_surv", 0))
    var lwc: Array = cfg.get_value("p", "wk_claimed", [false, false, false, false, false])
    wk_claimed = [false, false, false, false, false]
    for wci in range(mini(lwc.size(), 5)): wk_claimed[wci] = bool(lwc[wci])
    wk_bonus = bool(cfg.get_value("p", "wk_bonus", false))
    opt_music = cfg.get_value("p", "music", true)
    opt_sfx = cfg.get_value("p", "sfx", true)
    opt_vib = cfg.get_value("p", "vib", true)
    opt_gfx = cfg.get_value("p", "gfx", 0)
    opt_tilt = bool(cfg.get_value("p", "tilt", false))
    music_vol = int(cfg.get_value("p", "mvol", 80))
    sfx_vol = int(cfg.get_value("p", "svol", 80))
    races_played = int(cfg.get_value("p", "races", 0))
    if races_played < 3 and int(cfg.get_value("p", "high", 0)) > 0: races_played = 3
    opt_review = bool(cfg.get_value("p", "review", true))
    sel_map = clampi(sel_map, 0, MAP_NAMES.size() - 1)
    opt_gfx = clampi(opt_gfx, 0, 2)
    if upg is Array and upg.size() == 4:
        for ui in range(4):
            upg[ui] = clampi(int(upg[ui]), 0, 5)
    else:
        upg = [0, 0, 0, 0]
    check_daily_reset()
    check_week_reset()
