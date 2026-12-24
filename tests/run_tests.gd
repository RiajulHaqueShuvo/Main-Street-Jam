extends SceneTree
## Runs the automatic checks. From the project folder:
##   godot --headless --path . --script res://tests/run_tests.gd
## Add "-- logic", "-- levels" or "-- flow" to run only one part.
## The program ends with code 0 when everything passed, and 1 when not.

const SUITES: Array[String] = ["logic", "levels", "flow"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	var passed: int = 0
	var failed: int = 0
	for suite_name: String in SUITES:
		if not wanted.is_empty() and not suite_name in wanted:
			continue
		var script: GDScript = load("res://tests/test_%s.gd" % suite_name) as GDScript
		if script == null or not script.can_instantiate():
			printerr("FAIL  tests/test_%s.gd could not be loaded" % suite_name)
			failed += 1
			continue
		var suite: Variant = script.new()
		suite.tree = self
		await suite.run()
		passed += suite.passed
		failed += suite.failed
	print("\n%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 or passed == 0 else 0)
