extends Node2D

@export var food_scene: PackedScene
@export var bot_scene: PackedScene
@export var world_bounds := Rect2(Vector2(-1200, -800), Vector2(2400, 1600))
@export var initial_food := 300
@export var max_food := 400
@export var food_respawn_time := 0.5
@export var bot_count := 12

@onready var player := $Player
@onready var food_container := $FoodContainer
@onready var bot_container := $BotContainer
@onready var hud := $HUD

var respawn_timer := Timer.new()

func _ready():
	randomize()
	# spawn food
	for i in range(initial_food):
		_spawn_food()

	# spawn bots
	for i in range(bot_count):
		var b = bot_scene.instantiate()
		b.global_position = _rand_point_in_bounds()
		bot_container.add_child(b)
		b.add_to_group("bots")

	# timer
	respawn_timer.wait_time = food_respawn_time
	respawn_timer.one_shot = false
	respawn_timer.autostart = true
	respawn_timer.connect("timeout", Callable(self, "_on_respawn_timeout"))
	add_child(respawn_timer)

func _on_respawn_timeout():
	if food_container.get_child_count() < max_food:
		_spawn_food()

func _spawn_food():
	var f = food_scene.instantiate()
	f.global_position = _rand_point_in_bounds()
	food_container.add_child(f)
	f.add_to_group("food")

func _rand_point_in_bounds() -> Vector2:
	return Vector2(
		randf_range(world_bounds.position.x, world_bounds.end.x),
		randf_range(world_bounds.position.y, world_bounds.end.y)
	)

func _process(delta):
	_update_leaderboard()

func _update_leaderboard():
	# collect all players+bots, sort by mass and send to HUD
	var players := []
	# add main player
	players.append({"name":"YOU","mass":player.mass, "ref":player})
	for b in bot_container.get_children():
		if b and b.has_method("mass"):
			players.append({"name":"Bot","mass":b.mass, "ref":b})
	players.sort_custom(self, "_sort_by_mass_desc")
	hud.update_leaderboard(players)

func _sort_by_mass_desc(a, b):
	return int(b["mass"] - a["mass"])
