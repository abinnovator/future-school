extends Node3D

@export var steps := 32
@export var rise := 0.34
@export var run := 0.40
@export var width := 3.0
@export var base_height := 11.25
@export var base_position := Vector3(7.0, 0.0, 5.0)

func _ready() -> void:
	for i in range(steps):
		var height := rise * (i + 1)
		var step := StaticBody3D.new()
		step.name = "Stair_%02d" % (i + 1)
		step.position = base_position + Vector3(0, base_height + height / 2.0, run * i)
		add_child(step)
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(width, height, run + 0.03)
		box.material = _material()
		mesh.mesh = box
		step.add_child(mesh)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		step.add_child(collision)

func _material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#f5f7f8")
	mat.roughness = 0.32
	return mat
