@icon("res://editor_icons/account.png")
extends TextureButton
@export var default_avatars : Array[Texture2D]
@onready var file_dialog: FileDialog = $"../FileDialog"
var avatar_instance = load("res://avatars/avatar_instance.tscn")
@onready var grid_container = $"../User/Avatar Selection/ScrollContainer/GridContainer"
var avatar_folder = "user://avatars"
var dir = DirAccess.open(avatar_folder)
var avatar_index = 0
var custom_avatars: Array[Texture2D] = []

func _ready() -> void:
	if Main.launcher_data.username == "":
		var random_avatar = randi_range(0, default_avatars.size()-1)
		Main.launcher_data.avatar = random_avatar
	
	if !DirAccess.dir_exists_absolute(avatar_folder):
		DirAccess.make_dir_absolute(avatar_folder)
		
	refresh_avatar()
	update_avatar()
func update_avatar():
	if Main.launcher_data.avatar < default_avatars.size():
		var tex = default_avatars[Main.launcher_data.avatar]
		texture_normal = tex
		$"../User/Avatar".texture = tex
	else:
		var custom_index = Main.launcher_data.avatar - default_avatars.size()
		if custom_index < custom_avatars.size():
			var tex = custom_avatars[custom_index]
			texture_normal = tex
			$"../User/Avatar".texture = tex

func refresh_avatar():
	for child in grid_container.get_children():
		child.queue_free()
	custom_avatars.clear()
	var avatar_index := 0
	
	for i in default_avatars.size():
		var new_avatar = avatar_instance.instantiate()
		new_avatar.index = avatar_index
		new_avatar.menu = self
		
		$"../User/Avatar Selection/ScrollContainer/GridContainer".add_child(new_avatar)
		avatar_index += 1
	
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir():
				if file_name.ends_with(".png") or file_name.ends_with(".jpg"):
					print("Avatar found: ", file_name)
					var image = Image.load_from_file(avatar_folder.path_join(file_name))
					if image:
						var texture = ImageTexture.create_from_image(image)
						custom_avatars.append(texture)
						var new_avatar = avatar_instance.instantiate()
						new_avatar.index = avatar_index
						new_avatar.custom_texture = texture
						new_avatar.menu = self
						
						$"../User/Avatar Selection/ScrollContainer/GridContainer".add_child(new_avatar)
						avatar_index += 1
			file_name = dir.get_next()
		dir.list_dir_end()
		
func _on_import_pressed() -> void:
	file_dialog.popup_centered()

func _on_file_dialog_file_selected(path: String) -> void:
	var file_name := path.get_file()
	var destination_path = avatar_folder + "/" + file_name
	var error := DirAccess.copy_absolute(path, destination_path)
	
	if error == OK:
		print("Image saved to: ", destination_path)
	else:
		push_error("FAILED TO IMPORT IMAGE")
	refresh_avatar()


func _on_create_pressed() -> void:
	pass
