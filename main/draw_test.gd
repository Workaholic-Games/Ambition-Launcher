extends TextureRect

var drawing = false
var cursor_color = Color.BLACK
var cursor_size : float = 20.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	texture =  DrawableTexture2D.new()
	texture.setup(500,500, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.WHITE, false)

func _on_gui_input(event):
	if event is InputEventMouseButton:
		drawing = !drawing
		print("DRAW")
	if event is InputEventMouseMotion and drawing:
		print("DRAWING")
		var rect = Rect2(event.position.x - cursor_size / 2, event.position.y - cursor_size / 2, cursor_size, cursor_size)
		texture.blit_rect(rect, preload("res://main/circle.svg"), cursor_color)


func _on_color_picker_button_color_changed(color: Color) -> void:
	cursor_color = color



func _on_h_slider_value_changed(value: float) -> void:
	cursor_size = value

func _on_save_as_pressed() -> void:
	$"../FileDialog".show()
	$"../FileDialog".mode = 4
