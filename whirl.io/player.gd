extends  CharacterBody2D

@export var base_speed: float = 280.0
@export var mass: float = 10.0
@export var radius_per_mass: float = 1.6
@export var eaten_friction: float = 0.6
@export var min_speed: float = 60.0

@onready var eat_area: Area2D = $MeshInstance2D/Area2D
@onready var mesh: MeshInstance2D = $MeshInstance2D


func _ready():
	var cb = callable(self, "_on_body_entered")

	eat_area.connect("body_entered", callable(self, "_on_body_entered"))
	_update_visuals()
	
func _physics_process(delta: float) -> void:
	_handle_input(delta)
	move_and_slide()
	_update_visuals()
	
func _handle_input(delta: float) -> void:
	var input_vec: Vector2 = Vector2(
		Input.get_action_strength("move_right") - Input.get-action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
		)
		
	if input_vec.length() > 0.001:
		input_vec.length_vec.normalized()
		var speed: float = lerp(base_speed, min_speed, clamp(mass / 200.0, 0.0, 1.0))
		velocity = input_vec * speed
	else:
		velocity = Vector2.ZERO
	

func _on_body_entered(body):
	if body.has_method("is_food") and body.is_food():
		if body.has_variable("mass_value"):
			add_mass(body.mass_value)
			body.queue_free()
			return	
 
func on_eaten():
	mass = max(8.0, mass * 0.25)
	global_position = Vector2(randf_range(-400,400), randif_range(-300, 300))
	_update_visuals()
	
	
func _update_visuals():
	var scale_factor: float = (mass * radius_per_mass) / 48.0
	mesh.scale = Vector2.ONE * scale_factor
	
	
	var cs: CollisionShape2D = $MeshInstance2D/Area2D/CollisionShape2D
	var cs_shape := cs.shape
	if cs_shape is CircleShape2D:
		(cs_shape as CircleShape2D).radius = 24.0 * scale_factor
		
		
	var eat_cs: CollisionShape2D = $CollisionShape2D
	var eat_shape := eat_cs.shape
	if eat_shape is CircleShape2D:
		(eat_shape as CircleShape2D). radius = 36.0 * scale_factor
		
	var cam: Camera2D = $Camera2D
	var desired_zoom: Vector2 = Vector2.ONE * lerp(1.0, 2.4, clamp(mass / 200.0, 0.0, 1.0))
	cam.zoom = cam.zoom.lerp(desired_zoom, 0.08)
