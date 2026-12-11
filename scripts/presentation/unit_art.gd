class_name UnitArt
extends RefCounted
## Builds SpriteFrames from baked sprite sheets (ART_BIBLE.md §7-8).
## Sheets: 256x256 frames, left to right, wrapping after 8 columns; feet at (128, 240).

const FRAME_SIZE: int = 256
const COLUMNS: int = 8
const FEET: Vector2 = Vector2(128.0, 240.0)

## state -> [frame count, fps, loop]
const STATES: Dictionary = {
	&"idle": [8, 8.0, true],
	&"walk": [8, 10.0, true],
	&"attack": [10, 12.0, false],
	&"hit": [6, 12.0, false],
	&"victory": [8, 8.0, false],
}

const UNIT_SHEETS: Dictionary = {
	&"rom_inf_hastatus": "res://assets/_placeholder/characters/rom/inf_hastatus/rom_inf_hastatus_%s_se.png",
	&"car_inf_iberian": "res://assets/_placeholder/characters/car/inf_iberian/car_inf_iberian_%s_se.png",
}

## No cavalry art exists yet (O-011): cavalry formations reuse the infantry sheets of their
## faction at a larger scale until real sprites arrive. Placeholder only.
const FALLBACK_SHEETS: Dictionary = {
	&"rom_cav_equites": &"rom_inf_hastatus",
	&"rom_cav_allied": &"rom_inf_hastatus",
	&"car_cav_iberian_celtic": &"car_inf_iberian",
	&"car_cav_numidian": &"car_inf_iberian",
}

static var _cache: Dictionary = {}


static func sprite_frames(unit_type: StringName) -> SpriteFrames:
	unit_type = FALLBACK_SHEETS.get(unit_type, unit_type)
	if _cache.has(unit_type):
		return _cache[unit_type]
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var pattern: String = UNIT_SHEETS[unit_type]
	for state: StringName in STATES:
		var info: Array = STATES[state]
		var sheet: Texture2D = load(pattern % state)
		frames.add_animation(state)
		frames.set_animation_speed(state, info[1])
		frames.set_animation_loop(state, info[2])
		for i in int(info[0]):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2((i % COLUMNS) * FRAME_SIZE, (i / COLUMNS) * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
			frames.add_frame(state, atlas)
	_cache[unit_type] = frames
	return frames
