extends SceneTree
## Minimal headless test runner (DECISIONS.md O-014: in-repo runner first).
## Usage: godot --headless --path . -s tests/run_tests.gd
## Runs every tests/unit/test_*.gd; each public method starting with "test_" is a test.

const TEST_DIR := "res://tests/unit"

var _failures: int = 0
var _passed: int = 0


func _initialize() -> void:
	var dir := DirAccess.open(TEST_DIR)
	var files := Array(dir.get_files()).filter(func(f: String) -> bool: return f.begins_with("test_") and f.ends_with(".gd"))
	files.sort()
	for file: String in files:
		var script: GDScript = load(TEST_DIR + "/" + file)
		var suite: Object = script.new()
		for m in script.get_script_method_list():
			var name: String = m["name"]
			if not name.begins_with("test_"):
				continue
			suite.set("errors", PackedStringArray())
			suite.call(name)
			var errors: PackedStringArray = suite.get("errors")
			if errors.is_empty():
				_passed += 1
				print("PASS %s::%s" % [file, name])
			else:
				_failures += 1
				print("FAIL %s::%s\n  %s" % [file, name, "\n  ".join(errors)])
	print("\n%d passed, %d failed" % [_passed, _failures])
	quit(1 if _failures > 0 else 0)
