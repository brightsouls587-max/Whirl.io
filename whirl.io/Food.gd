extends Area2D

@export var mass_value := 1.0

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))

func is_food() -> bool:
	return true

func _on_body_entered(body):
	if body.has_method("add_mass"):
		body.add_mass(mass_value)
		queue_free()
