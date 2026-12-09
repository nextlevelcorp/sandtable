class_name TestCase
extends RefCounted
## Base class for tests run by tests/run_tests.gd.

var errors: PackedStringArray = []


func check(condition: bool, message: String) -> void:
	if not condition:
		errors.append(message)


func check_near(actual: float, expected: float, tolerance: float, message: String) -> void:
	if absf(actual - expected) > tolerance:
		errors.append("%s (expected %.4f, got %.4f)" % [message, expected, actual])
