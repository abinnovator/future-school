@tool

extends Node3D

const DESK = preload("res://assets/school_desk.glb")
const TABLE = preload("res://assets/futuristic_roundtable.glb")
const TV = preload("res://assets/smart_tv_minimal_model_-_low_poly.glb")

const CENTER := Vector2(9.317139, -6.9107895)
const FLOOR_TOP := 11.334
const INNER_R := 21.14

func _ready() -> void:
	for child in get_children():
		child.free()
	build()

func build() -> void:
	var corridors := Node3D.new()
	corridors.name = "Corridors"
	add_child(corridors)
	# Open annular circulation space is retained around the courtyard.
	for i in range(4):
		var angle := i * PI / 2.0
		var p := CENTER + Vector2(cos(angle), sin(angle)) * 24.0
		var pad := _box("Circulation node %d" % (i+1), Vector3(7.0, .12, 7.0), Color("#b8e9ee"), Vector3(p.x, FLOOR_TOP + .06, p.y), corridors)
		pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rooms := Node3D.new()
	rooms.name = "Classrooms"
	add_child(rooms)
	var dirs := [Vector2(0,-1),Vector2(1,0),Vector2(0,1),Vector2(-1,0)]
	for i in range(4):
		_build_classroom(i+1, dirs[i], rooms)
	_build_auditorium()
	_build_workspace()
	var lighting := Node3D.new()
	lighting.name = "Lighting"
	add_child(lighting)
	var light := OmniLight3D.new()
	light.name = "Atrium ambient"
	light.position = Vector3(CENTER.x, FLOOR_TOP+5, CENTER.y)
	light.light_color = Color("#b8efff")
	light.light_energy = 2.0
	light.omni_range = 28
	lighting.add_child(light)

func _build_classroom(n: int, d: Vector2, parent: Node3D) -> void:
	var room := Node3D.new()
	room.name = "Classroom%d" % n
	parent.add_child(room)
	var tangent := Vector2(-d.y,d.x)
	var c := CENTER + d * 28.0
	# Wedge-shaped rooms occupy the outer ring, with a continuous inner corridor.
	var white := StandardMaterial3D.new()
	white.albedo_color=Color("#f4f7f8")
	var radial_len := 10.0
	var inner_depth := 22.0
	var outer_depth := 34.0
	for side in [-1,1]:
		var wall := CSGBox3D.new()
		wall.name="White wedge side wall"
		wall.size=Vector3(11.0,3.2,.28)
		wall.material=white
		wall.position=Vector3(c.x+tangent.x*side*5.5,FLOOR_TOP+1.6,c.y+tangent.y*side*5.5)
		wall.rotation.y=atan2(d.x,d.y)
		room.add_child(wall)
	# Outer wall closes the wedge; the inner side remains open to the corridor through a doorway gap.
	var back := CSGBox3D.new()
	back.name="White outer wall"
	back.size=Vector3(11.0,3.2,.28)
	back.material=white
	back.position=Vector3(c.x+d.x*6.0,FLOOR_TOP+1.6,c.y+d.y*6.0)
	back.rotation.y=atan2(d.x,d.y)
	room.add_child(back)
	var floor_panel := CSGBox3D.new()
	floor_panel.name="Classroom floor"
	floor_panel.size=Vector3(11.0,.12,inner_depth)
	floor_panel.material=white
	floor_panel.position=Vector3(c.x+d.x*2,FLOOR_TOP+.06,c.y+d.y*2)
	floor_panel.rotation.y=atan2(d.x,d.y)
	room.add_child(floor_panel)
	_box("Teaching wall",Vector3(9,.12,.25),Color("#17354d"),Vector3(c.x-d.x*4.5,FLOOR_TOP+2.0,c.y-d.y*4.5),room)
	var tv := TV.instantiate()
	tv.name = "Smart board"
	tv.position = Vector3(c.x-d.x*4.0,FLOOR_TOP+.9,c.y-d.y*4.0)
	tv.rotation.y = atan2(d.x,d.y)
	tv.scale = Vector3(.1,.1,.1)
	room.add_child(tv)
	for row in range(3):
		for col in range(3):
			var desk := DESK.instantiate()
			desk.name = "Student desk %d-%d" % [row+1,col+1]
			desk.position = Vector3(c.x+d.x*(1.4+row*2.5)+tangent.x*(col-1)*2.8,FLOOR_TOP,c.y+d.y*(1.4+row*2.5)+tangent.y*(col-1)*2.8)
			desk.rotation.y = atan2(-d.x,-d.y)
			desk.scale = Vector3(.01,.01,.01)
			room.add_child(desk)

func _build_auditorium() -> void:
	var room := Node3D.new()
	room.name = "Auditorium"
	add_child(room)
	var c := CENTER + Vector2(-.707,-.707)*28.0
	_box("Stage",Vector3(14,.55,5),Color("#224968"),Vector3(c.x,FLOOR_TOP+.275,c.y-5),room)
	var screen := TV.instantiate()
	screen.name="Presentation display"
	screen.position=Vector3(c.x,FLOOR_TOP+1.0,c.y-7)
	screen.scale=Vector3(.1,.1,.1)
	room.add_child(screen)
	for row in range(5):
		for col in range(5):
			_box("Audience seat",Vector3(1.15,.75,.8),Color("#22a8b8"),Vector3(c.x+(col-2)*2.1,FLOOR_TOP+.38,c.y+row*1.7),room)

func _build_workspace() -> void:
	var area := Node3D.new()
	area.name="CollaborativeWorkspace"
	add_child(area)
	var c := CENTER+Vector2(.707,-.707)*27.0
	for i in range(5):
		var a := TAU*i/5.0
		var item := TABLE.instantiate()
		item.name="Roundtable group %d" % (i+1)
		item.position=Vector3(c.x+cos(a)*5,FLOOR_TOP,c.y+sin(a)*5)
		item.scale=Vector3(.01,.01,.01)
		area.add_child(item)
	for i in range(4):
		var plant := _box("Planter",Vector3(.7,.7,.7),Color("#55b878"),Vector3(c.x+cos(i*PI/2)*9,FLOOR_TOP+.35,c.y+sin(i*PI/2)*9),area)

func _box(label: String, size: Vector3, color: Color, pos: Vector3, parent: Node3D, material: Material = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size=size
	var mat := material
	if mat == null:
		mat=StandardMaterial3D.new()
		(mat as StandardMaterial3D).albedo_color=color
	mesh.material=mat
	var node := MeshInstance3D.new()
	node.name=label
	node.mesh=mesh
	node.position=pos
	parent.add_child(node)
	return node
