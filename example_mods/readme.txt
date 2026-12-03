Psych's mods/ folder.

If you're a beginner, we recommend you extract modTemplate.zip to get started on developing your mod.
Read the Psych GitHub wiki here:
https://github.com/ShadowMario/FNF-PsychEngine/wiki
Use `.hx` files for mod scripts.

You can also add or edit specific files without the mod template, you just have to re-create the path to said file.

MOD STRUCTURE:
New mods may use this organized layout:

data/            charts, characters, custom events, languages and settings
shared/images/   images and atlases
shared/music/    music
shared/songs/    song audio and chart folders
stages/          stage data and stage scripts
weeks/           week files
scripts/         general HScript files
shaders/         fragment and vertex shaders
videos/          videos
_modpack.json    mod metadata
_modpack.png     mod icon

The original Psych Engine layout is still supported for compatibility.
For example, files requested as images/name.png can be placed in either
images/name.png or shared/images/name.png inside the mod.
