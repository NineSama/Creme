extends CharacterBody3D

# --- Config ---
@export var gravity: float = -9.8
@onready var camera := $Camera3D
var target := Vector3.ZERO

# --- Player Config ---
@onready var mesh: MeshInstance3D = $MeshInstance3D
var color: Color
var move_speed: float = 8.0
var max_hp: int = 100
var current_hp: int = 100

# --- Dash Config ---
var dash_speed: float = 30.0
var dash_duration: float = 0.2
var dash_cooldown: float = 2.0
var dash_direction: Vector3 = Vector3.ZERO
var dash_state: bool = false
var dash_timer: float = 0.0

# --- Ability Config ---
@export var bolt: Ability
@export var projectile_scene: PackedScene

func _ready():
	if mesh.material_override == null:
		var mat = StandardMaterial3D.new()
		mesh.material_override = mat
	color = mesh.material_override.albedo_color

func _physics_process(delta: float) -> void:
	_update_target()
	if dash_state:
		_player_dash(delta)
	else:
		_handle_movement(delta)
	move_and_slide()

func _update_target() -> void:
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin: Vector3 = camera.project_ray_origin(mouse_pos)
	var ray_dir: Vector3    = camera.project_ray_normal(mouse_pos)

	if abs(ray_dir.y) > 0.001:
		var t: float = -ray_origin.y / ray_dir.y
		target = ray_origin + ray_dir * t
		
func _handle_movement(delta: float) -> void:
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = Vector3(input_dir.x, 0, input_dir.y).normalized()
	
	if direction:
		# store last direction, for dash_direction
		dash_direction = direction
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed 
	else:
		velocity.x = 0
		velocity.z = 0
	
	# Gravity on start
	if not is_on_floor():
		velocity.y += gravity * delta
		

func _player_dash(delta: float) -> void:
	velocity.x = dash_direction.x * dash_speed
	velocity.z = dash_direction.z * dash_speed
	
	# reduce dash_timer every frame, until dash ends
	dash_timer -= delta
	if dash_timer < 0:
		dash_state = false
		print("dash ended")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("dash") and not dash_state:
		dash_state = true
		dash_timer = dash_duration
		print("dash started")
	if event.is_action_pressed("bolt") and bolt:
		bolt.cast(self, target)
		print("bolt sent")

func take_damage(amount: int) -> void:
	current_hp -= amount
	hit_indicator()
	print("You have now : ", current_hp, " HP !")
	
	if current_hp <= 0:
		print("You have died !")

func hit_indicator():
	mesh.material_override.albedo_color = Color(0.45, 0.165, 0.132, 1.0)
	await get_tree().create_timer(0.1).timeout
	mesh.material_override.albedo_color = color
