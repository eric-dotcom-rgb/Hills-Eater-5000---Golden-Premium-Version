extends RigidBody2D

@export var power := 12000.0
@export var max_speed := 50.0
@export var wheelie_force := 2000.0
@export var chassis_reaction := 20000.0   #quanto si abbassa il codino in accelerazione

@onready var back_wheel: RigidBody2D = $"../back wheel"
@onready var front_wheel: RigidBody2D = $"../front wheel"
@onready var forcellone: RigidBody2D = $"../forcellone"
@onready var flipped_text: Label = $"../../CanvasLayer/flipped text"

@onready var pin_back: PinJoint2D = $"../forcellone/pin back"
@onready var pin_front: PinJoint2D = $"pin front"

var is_flipped := false
var flipped_time := 0.0

func _ready() -> void:
	pin_back.global_position = back_wheel.global_position
	pin_front.global_position = front_wheel.global_position

func _physics_process(_delta: float) -> void:
	# 1.acceleraz + trasf di peso realistico
	var gasss := Input.get_axis("backward", "forward")
	
	if gasss != 0:
		if abs(back_wheel.angular_velocity) < max_speed:
			back_wheel.apply_torque(gasss * power)
			
			#reazione opposta sul telaio:
			apply_torque(-gasss * chassis_reaction)
	
	# 2.impennata/air control
	var tilt := Input.get_axis("tilt up", "tilt down")
	if tilt != 0:
		apply_torque(tilt * wheelie_force)
	
	# 3.controllo capottamento
	var angle = abs(wrapf(rotation_degrees, -180.0, 180.0))
	if angle > 105.0 and linear_velocity.length() < 80.0:
		flipped_time += _delta
		if flipped_time >= 1.0:
			is_flipped = true
			flipped_text.visible = true
	else:
		flipped_time = 0.0
	
	# 4.reset senza rompere i pin
	if is_flipped and Input.is_action_just_pressed("reset"):
		straighten()

#funzione reset
func straighten() -> void:
	var spawn_pos := global_position + Vector2(0, -100)
	var parent_node := get_parent().get_parent()                              #nodo principale del livello
	var motorbike_scene := load("res://scenes/motorbike.tscn") as PackedScene
	
	flipped_text.visible = false
	
	var new_motorbike := motorbike_scene.instantiate()             #crea una moto nuova e intatta sopra il punto in cui sei caduto
	
	new_motorbike.global_position = spawn_pos
	parent_node.add_child(new_motorbike)
	
	get_parent().queue_free()                     #elimina la moto vecchia capovolta
