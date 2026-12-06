extends Node2D
## Visual controller only: movement, collisions and gameplay belong to the host game.
signal driver_changed(outside: bool)
signal state_changed(animation: String)
const META_PATH = "res://assets/zied_bmw/animations.json"
@onready var vehicle: AnimatedSprite2D = $Vehicle
@onready var driver: AnimatedSprite2D = $Driver
@onready var smoke: AnimatedSprite2D = $Smoke
@onready var fire: AnimatedSprite2D = $Fire
@onready var blast: AnimatedSprite2D = $Explosion
var meta: Dictionary
var damage_level := 0
var outside := false
var busy := false
var destroyed := false
func _ready() -> void:
	meta = JSON.parse_string(FileAccess.get_file_as_string(META_PATH))
	vehicle.animation_finished.connect(_vehicle_finished)
	blast.animation_finished.connect(_blast_finished)
	play_vehicle("car_idle")
func _play(sprite: AnimatedSprite2D, anim: String) -> void:
	var data: Dictionary = meta["animations"][anim]
	var off: Array = data["godot_offset"]
	sprite.offset = Vector2(off[0], off[1])
	sprite.show()
	sprite.play(anim)
func play_vehicle(anim: String) -> void:
	if busy or destroyed or damage_level > 0 or outside: return
	if not ["car_idle", "car_drive", "car_accel", "car_brake", "car_reverse"].has(anim): return
	_play(vehicle, anim)
	state_changed.emit(anim)
func exit_vehicle() -> void:
	if busy or destroyed or outside or damage_level > 0: return
	busy = true
	_play(vehicle, "driver_exit")
func enter_vehicle() -> void:
	if busy or destroyed or not outside or damage_level > 0: return
	busy = true
	driver.hide()
	_play(vehicle, "driver_enter")
func play_driver(anim: String) -> void:
	if outside and not busy and driver.sprite_frames.has_animation(anim): _play(driver, anim)
func apply_damage() -> void:
	if busy or destroyed or outside: return
	if damage_level == 3:
		destroy_vehicle()
		return
	damage_level += 1
	busy = true
	_play(vehicle, ["damage_light", "damage_medium", "damage_heavy"][damage_level - 1])
	if damage_level >= 2: _play(smoke, "smoke")
	if damage_level >= 3: _play(fire, "fire")
func destroy_vehicle() -> void:
	if busy or destroyed or outside: return
	busy = true
	destroyed = true
	smoke.stop()
	smoke.hide()
	fire.stop()
	fire.hide()
	_play(blast, "explosion")
func _blast_finished() -> void:
	blast.hide()
	_play(vehicle, "wreck_idle")
	busy = false
	state_changed.emit("wreck_idle")
func _vehicle_finished() -> void:
	match String(vehicle.animation):
		"car_accel": play_vehicle("car_drive")
		"car_brake": play_vehicle("car_idle")
		"driver_exit":
			outside = true
			_play(vehicle, "car_empty")
			_play(driver, "driver_idle")
			busy = false
			driver_changed.emit(true)
		"driver_enter":
			outside = false
			busy = false
			play_vehicle("car_idle")
			driver_changed.emit(false)
		"damage_light", "damage_medium", "damage_heavy":
			vehicle.pause()
			busy = false
func reset_visuals() -> void:
	busy = false
	destroyed = false
	outside = false
	damage_level = 0
	for sprite in [driver, smoke, fire, blast]:
		sprite.stop()
		sprite.hide()
	play_vehicle("car_idle")
	driver_changed.emit(false)
