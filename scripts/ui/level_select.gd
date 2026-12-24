extends Control
## Shows all 30 levels, one row for each place of the town.

const STAR: Texture2D = preload("res://assets/ui/star.png")
const EMPTY_STAR: Texture2D = preload("res://assets/ui/star_empty.png")
const LOCK: Texture2D = preload("res://assets/ui/lock.png")

@onready var _places: VBoxContainer = %Places


func _ready() -> void:
	(%BackButton as Button).pressed.connect(_go_back)
	SceneRouter.back_requested.connect(_go_back)
	($Background as StreetBackground).set_street(0.0, 1.0)
	for place: int in PlaceCatalog.NAMES.size():
		_add_place(place)


func _add_place(place: int) -> void:
	var title: Label = Label.new()
	title.text = PlaceCatalog.NAMES[place]
	_places.add_child(title)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	_places.add_child(row)
	for i: int in PlaceCatalog.LEVELS_PER_PLACE:
		row.add_child(_create_button(place * PlaceCatalog.LEVELS_PER_PLACE + i + 1))


func _create_button(level_number: int) -> Button:
	var button: Button = Button.new()
	button.name = "Level%d" % level_number
	button.custom_minimum_size = Vector2(0, 152)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.theme_type_variation = &"LevelButton"
	if not SaveManager.is_unlocked(level_number):
		button.disabled = true
		button.icon = LOCK
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return button
	button.text = str(level_number)
	button.pressed.connect(_open_level.bind(level_number))
	var stars: HBoxContainer = HBoxContainer.new()
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(stars)
	stars.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	stars.offset_top = -56
	stars.offset_bottom = -16
	for i: int in 3:
		var star: TextureRect = TextureRect.new()
		star.texture = STAR if i < SaveManager.stars_of(level_number) else EMPTY_STAR
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.custom_minimum_size = Vector2(38, 38)
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stars.add_child(star)
	return button


func _open_level(level_number: int) -> void:
	AudioManager.play("button")
	SceneRouter.go_to_game(level_number)


func _go_back() -> void:
	AudioManager.play("button")
	SceneRouter.go_to_main_menu()
