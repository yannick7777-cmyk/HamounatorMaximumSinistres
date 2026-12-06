extends Node2D
@onready var car = $ZiedBMW
func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_1: car.play_vehicle("car_idle")
		KEY_2: car.play_vehicle("car_accel")
		KEY_3: car.play_vehicle("car_brake")
		KEY_4: car.play_vehicle("car_reverse")
		KEY_E:
			if car.outside: car.enter_vehicle()
			else: car.exit_vehicle()
		KEY_W: car.play_driver("driver_walk")
		KEY_S: car.play_driver("driver_idle")
		KEY_R: car.play_driver("driver_run")
		KEY_D: car.apply_damage()
		KEY_X: car.destroy_vehicle()
		KEY_0: car.reset_visuals()
