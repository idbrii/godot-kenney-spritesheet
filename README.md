# Kenney Spritesheet

[![Tested on Godot Version](https://img.shields.io/badge/Godot-4.7-blue)](https://godotengine.org/download/)
_May work on Godot 4.1+._

Kenney has many [UI](https://kenney.nl/assets/tag:interface) and
[sprite](https://kenney.nl/assets/category:2D) assets that come with a
spritesheet png and a [Sparrow Texture Atlas
xml](https://wiki.sparrow-framework.org/manual/textures_and_images) file that
lists the locations of the sprites in that spritesheet. This plugin imports
that xml file to generate a folder full of AtlasTextures that you can use like
individual pngs without losing the performance benefits of spritesheets.


### Much Improved over Kenney Spritesheet Importer

This version fixes the old Kenney Spritesheet Importer by iseesharp83:

* Resource files all reference an imported texture.
* No texture data is packed inside resource files.
* Not an image importer so you can set import settings for the spritesheet image.


## Usage

1. Copy the xml and png to your Godot project.
    * For example, spritesheet_complete.png and spritesheet_complete.xml.
1. Select the xml file.
    * For example, spritesheet_complete.xml.
1. Open the Import tab (Editor > Editor Docs > Import).
1. In the "Import As" dropdown, select "Kenney Spritesheet".
1. If desired, change the "Destination Folder" to where you'd like the files. There will be many files, so I recommend an empty folder.
1. Click "Reimport".


![Find the Import tab and change to Kenney Spritesheet](https://github.com/user-attachments/assets/358a3070-d06d-4be7-92ab-da85d001d23a)

You may need to restart the editor to see thumbnails:

<img width="322" alt="'Select Resource' shows thumbnails" src="https://github.com/user-attachments/assets/8c6d21d9-a665-4fe2-8fec-6f9e0a775871" />
<img width="216" alt="'FileSystem' shows thumbnails" src="https://github.com/user-attachments/assets/789bd415-49f9-4bf4-8d82-131ab0168474" />


## Files

The import takes the spritesheet and xml (with `<TextureAtlas>` and
`<SubTexture>` nodes) and creates AtlasTexture resource files in the
destination folder. They'll be named according to the names supplied in the xml
file. You can then use these textures in your project just like individual
pngs, except Godot will only upload a single texture to the GPU.


## Troubleshooting

### Resource names don't match

If your imported files have names that don't match their content (eg., the `keyboard.tres` file shows a mouse for kenney-input-prompts), then try checking the "Flip Ordering" checkbox and click "Reimport". Some Kenney assets use inverted y coordinates in their xml, so this option changes how we map the xml to sprites.

### Error "Input xml \[...\] specified missing atlas"

* Did you copy both the png and xml into the same directory? The xml contains the name of the png file, but we assume it's in the same directory as the xml.
* Did you rename either file? The png and xml names must match. So if you had `interfacePack.png` and `interfacePack.xml`, but you want to rename it to `interface_pack.png` then rename the xml to `interface_pack.xml`.


## History

Based on [Kenney Spritesheet Importer](https://bitbucket.org/iseesharp83workspace/kenney-spritesheet-importer-godot-plugin)<sup>no longer online</sup> by iseesharp83.
