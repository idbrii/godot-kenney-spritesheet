@tool
extends EditorImportPlugin


func _get_importer_name():
    return "iseesharp83.kenney.spritesheet.importer"


func _get_visible_name():
    return "Kenney Spritesheet"


func _get_recognized_extensions():
    return ["png"]


func _get_priority():
    return 0.5


func _get_import_order():
    return 0


func _get_save_extension():
    return "res"


func _get_resource_type():
    return "Resource"


func _get_import_options(path, _preset_index):
    var options := [
        {
            "name": "spritesheet_xml_file",
            "default_value": path.replacen(".png", ".xml"),
            "property_hint": PROPERTY_HINT_FILE,
            "hint_string": "*.xml"
        },
        {
            "name": "destination_folder",
            "default_value": path.get_basename(),
            "property_hint": PROPERTY_HINT_DIR
        },
    ]
    return options


func _get_option_visibility(_path, _option_name, _options):
    return true


func _import(source_file, save_path, options, _platform_variants, gen_files):
    var atlas = read_kenney_sprite_sheet(options.spritesheet_xml_file)
    var folder = options.destination_folder
    create_folder(folder)

    var full_image = ImageTexture.create_from_image(Image.load_from_file(source_file))

    if not full_image:
        printerr("Failed to load image file: " + source_file)
        return ERR_FILE_NOT_FOUND

    # Save the ImageTexture as a resource so it's referenced in each
    # AtlasTexture instead of embedded. That also ensures we maintain the
    # efficiency of spritesheets: a single texture that reduces draw calls.
    var image_res_path = source_file.get_slice(source_file.get_extension(), 0) + "tres"
    ResourceSaver.save(full_image, image_res_path)
    # Load to get a handle to the shared resource instead of the raw texture.
    full_image = load(image_res_path)

    create_atlas_textures(folder, full_image, atlas, gen_files)
    var result = ResourceSaver.save(Resource.new(), "%s.%s" % [save_path, _get_save_extension()])
    EditorInterface.get_resource_filesystem().scan()
    return result


func create_folder(folder):
    var dir := DirAccess.open("res://")
    if not dir.dir_exists(folder):
        if not dir.make_dir_recursive(folder) == OK:
            printerr("Failed to create folder: " + folder)


func create_atlas_textures(folder, full_image, atlas, gen_files):
    for sprite in atlas.sprites:
        if not create_atlas_texture(folder, full_image, sprite, gen_files):
            return false
    return true


func create_atlas_texture(folder, full_image, sprite, gen_files):
    var name = "%s/%s.%s" % [folder, sprite.name.get_basename(), "tres"]
    var texture
    if ResourceLoader.exists(name, "AtlasTexture"):
        texture = ResourceLoader.load(name, "AtlasTexture")
    else:
        texture = AtlasTexture.new()

    texture.atlas = full_image
    texture.region = Rect2(sprite.x, sprite.y, sprite.width, sprite.height)
    texture.filter_clip = true  # Kenney has no padding, so bleed from adjacent images.
    gen_files.push_back(name)
    return save_resource(name, texture)


func save_resource(name, texture):
    create_folder(name.get_base_dir())
    var status = ResourceSaver.save(texture, name)
    if status != OK:
        printerr("Failed to save resource " + name)
        return false
    return true


func read_kenney_sprite_sheet(source_file):
    var atlas = null
    var sprites = []
    var parser = XMLParser.new()
    if OK == parser.open(source_file):
        var read = parser.read()
        if read == OK:
            atlas = {}
            atlas["sprites"] = sprites
        while read != ERR_FILE_EOF:
            if parser.get_node_type() == XMLParser.NODE_ELEMENT:
                var node_name = parser.get_node_name()
                match node_name:
                    "TextureAtlas":
                        var image_path = parser.get_named_attribute_value("imagePath")
                        # Since we're a png importer, we know the image path.
                        # Could check image_path matches our imported file, but
                        # probably not useful.
                    "SubTexture":
                        var sprite = {}
                        sprite["name"] = parser.get_named_attribute_value("name")
                        sprite["x"] = float(parser.get_named_attribute_value("x"))
                        sprite["y"] = float(parser.get_named_attribute_value("y"))
                        sprite["width"] = float(parser.get_named_attribute_value("width"))
                        sprite["height"] = float(parser.get_named_attribute_value("height"))
                        sprites.append(sprite)
            read = parser.read()
    return atlas
