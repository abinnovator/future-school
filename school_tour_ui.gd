extends CanvasLayer

const AREAS := [
	{"camera":"Sports2", "title":"Sports and Wellbeing", "description":"Students can develop interests in sport while continuing core subjects. Coaching and fitness can connect learning to mathematics, performance data, science, movement, and health."},
	{"camera":"Ecofriendly", "title":"Sustainability", "description":"The roof combines grass and solar panels. With enough panel area, sunlight, storage, and careful energy use, solar could supply a large share of the school's clean electricity. This model shows the idea, not a guaranteed output."},
	{"camera":"Collaboration", "title":"Collaborative Workspace", "description":"The central garden brings students together with plants, tables, and benches for group work and time outdoors. The shared space supports collaboration while keeping nature part of the school day."},
	{"camera":"Open_learning", "title":"Flexible Learning and Student Choice", "description":"Students can adjust their timetables to make time for sports, arts, music, and technology alongside core subjects. Flexible learning spaces support making, discussion, practice, presentations, and projects linked to personal interests."}
]

var school: Node3D
var title_label: Label
var description_label: Label
var buttons: HBoxContainer

func _ready() -> void:
	school = get_parent() as Node3D
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_ui()
	_show_area(1)

func _build_ui() -> void:
	var panel := PanelContainer.new()
	panel.name = "TourPanel"
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 24
	panel.offset_top = 20
	panel.offset_right = -24
	panel.offset_bottom = 164
	add_child(panel)
	var vertical := VBoxContainer.new()
	panel.add_child(vertical)
	var heading := Label.new()
	heading.text = "PROJECT EVOLVE  |  THE SCHOOL OF 2050"
	heading.add_theme_font_size_override("font_size", 20)
	vertical.add_child(heading)
	var introduction := Label.new()
	introduction.text = "A school designed to connect learning, creativity, technology, wellbeing, and nature."
	introduction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vertical.add_child(introduction)
	buttons = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	vertical.add_child(buttons)
	for i in range(AREAS.size()):
		var button := Button.new()
		button.text = AREAS[i].title
		button.pressed.connect(_show_area.bind(i))
		buttons.add_child(button)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 18)
	vertical.add_child(title_label)
	description_label = Label.new()
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vertical.add_child(description_label)

func _show_area(index: int) -> void:
	if index < 0 or index >= AREAS.size():
		return
	var area: Dictionary = AREAS[index]
	var camera := school.get_node_or_null(NodePath(area.camera)) as Camera3D
	if camera:
		camera.current = true
	title_label.text = area.title
	description_label.text = area.description
