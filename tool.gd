
@tool
extends Node3D

@export var panel_scene: PackedScene
@export var radius: float = 35.0
@export var panel_count: int = 24

@export_tool_button("Generate Panels")
var generate = generate_panels


func generate_panels():
	if panel_scene == null:
		return

	var old = get_node_or_null("GeneratedPanels")
	if old:
		old.free()

	var container = Node3D.new()
	container.name = "GeneratedPanels"
	add_child(container)
	container.owner = get_tree().edited_scene_root

	# Configure the circles
	var circle_count = 3
	var panels_per_circle = 32
	var circle_spacing = 5.0

	for circle in range(circle_count):

		var current_radius = radius - (circle * circle_spacing)

		for i in range(panels_per_circle):
			var angle = TAU * float(i) / float(panels_per_circle)

			var panel = panel_scene.instantiate()
			container.add_child(panel)

			panel.transform = Transform3D.IDENTITY

			panel.position = Vector3(
				current_radius * cos(angle),
				0,
				current_radius * sin(angle)
			)

			panel.rotation.y = -angle + PI / 2.0

			panel.owner = get_tree().edited_scene_root
