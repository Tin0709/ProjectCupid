extends Resource

@export_group("Round")
@export_range(5,600,1) var round_duration := 120.0
@export_range(50,500) var walk_speed := 175.0
@export_range(200,1000) var run_speed := 425.0
@export_range(80,500) var run_distance := 235.0
@export_group("Students")
@export_range(1,40) var npc_count := 16
@export_range(0,150) var npc_speed := 43.0
## Seconds between replacements for students who joined the parade.
@export_range(0.2,15) var spawn_interval := 2.8
@export_range(100,900) var interaction_range := 420.0
@export_range(0.4,5) var interaction_duration := 1.35
@export var rewards := PackedInt32Array([100,180,450])
@export var effort := PackedFloat32Array([1.0,1.35,1.8])
@export_group("Competition")
@export_range(0,12) var rival_count := 6
@export_range(0.1,3) var rival_difficulty := 1.0
@export_range(50,600) var rival_range := 230.0
@export_range(0.05,0.5) var tap_power := 0.16
@export_range(0.2,3) var penalty_duration := 0.85
@export var immunity := 2.25
@export var patrol_speed := 120.0
@export var dodge_duration := 0.85
@export var dodge_cooldown := 2.0
@export_group("Streak")
@export var energy_consumption := 8.0
@export var energy_regeneration := 2.5
@export var energy_penalty := 15.0
@export var combo_multiplier := 0.25
@export var combo_window := 8.0
@export_range(1,12) var fever_links := 3
@export var fever_duration := 8.0

@export_group("Timing")
@export_range(0,0.5,0.01) var resume_delay := 0.10
@export_range(0.15,2,0.01) var reaction_time := 0.60
@export_range(0,0.8,0.01) var join_delay := 0.14
@export_range(0.0,1.0,0.01) var extra_pressure := 0.24
@export_range(1,3) var max_contenders := 3
@export_group("Heart pickups")
@export_range(1,30,0.5) var heart_lifetime := 10.0
@export_range(10,120) var pickup_radius := 52.0
@export var heart_points := PackedInt32Array([25,65,125,210])
@export var heart_energy := PackedFloat32Array([7,14,22,32])
@export_range(1,4) var early_fever_tier := 3
