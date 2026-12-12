extends RigidBody2D

@export var power := 1800.0
@export var max_speed := 35.0
@export var wheelie_force := 500.0

@onready var back_wheel: RigidBody2D = $"../back wheel"
@onready var front_wheel: RigidBody2D = $"../front wheel"
@onready var flipped_text: Label = $"../../CanvasLayer/flipped text"

@onready var pin_back: PinJoint2D = $"../forcellone/pin back"
@onready var pin_front: PinJoint2D = $"../pin front wheel"

var is_flipped := false
var flipped_time := 0.0

#func _ready() -> void:
	# Centra matematicamente i perni al centro esatto delle ruote all'avvio!
	#pin_back.global_position = back_wheel.global_position
	#pin_front.global_position = front_wheel.global_position

func _physics_process(_delta: float) -> void:
	var gasss := Input.get_axis("ui_left", "ui_right")
	
	if gasss != 0:
		if abs(back_wheel.angular_velocity) < max_speed:
			back_wheel.apply_torque(gasss * power)
			apply_torque(-gasss * 12000.0)
	
	var tilt := Input.get_axis("ui_up", "ui_down")
	
	if tilt != 0:
		apply_torque(tilt * wheelie_force)
	
	var angle = abs(wrapf(rotation_degrees, -180.0, 180.0))
	
	if angle > 105.0 and linear_velocity.length() < 80.0:
		flipped_time += _delta
		
		if flipped_time >= 1.0:
			is_flipped = true
			flipped_text.visible = true

	if is_flipped and Input.is_action_just_pressed("reset"):
		straighten()

func straighten() -> void:
	var base_pos := global_position + Vector2(0, -140)
	
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	back_wheel.linear_velocity = Vector2.ZERO
	back_wheel.angular_velocity = 0.0
	front_wheel.linear_velocity = Vector2.ZERO
	front_wheel.angular_velocity = 0.0
	
	global_position = base_pos
	rotation = 0.0
	back_wheel.global_position = base_pos + Vector2(-45, 25)
	back_wheel.rotation = 0.0
	front_wheel.global_position = base_pos + Vector2(45, 25)
	front_wheel.rotation = 0.0
	
	angular_damp = 15.0
	apply_central_impulse(Vector2(0, -100))
	
	is_flipped = false
	flipped_time = 0.0
	flipped_text.visible = false
	
	await get_tree().create_timer(0.6).timeout
	angular_damp = 0.0
