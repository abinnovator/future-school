extends Node3D

func _ready() -> void:
	# Imported Sketchfab meshes have no physics by default. Build static triangle
	# collision for the court surfaces, fences, hoops and field objects at runtime.
	await get_tree().process_frame
	for mesh_node in find_children("*", "MeshInstance3D", true, false):
		if mesh_node.mesh and not mesh_node.is_in_group("no_generated_collision"):
			mesh_node.create_trimesh_collision()
