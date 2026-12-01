# Return Fire's in-level HUD words (S7.1, issue #134, wiki document 181). The engine's PlaceholderHud words are neutral. The port's old
# placeholder text (objective, key help, vehicle and hit points, vehicles left, frame rate) and its Return Fire wording
# (tools/data/ui_strings.json) were removed at the user's request (2026-12-01): the traced panel shows the vehicle, and the win banner keeps the
# engine's wording. Run:
#   godot --headless --path . --script tools/tests/hud_strings_pack_check.gd
extends SceneTree

var _failures := 0


func _check(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		_failures += 1


func _init() -> void:
	var pack := Pack.new()
	_check(pack.load_from("res://packs/original_pc"), "pack loads")
	_check(pack.lobbed_missile_data.get("frames", []).size() == 12, "projectiles/lobbed_missile.json (jeep_missile.json before S7.1)")

	var level := LevelData.new()
	level.load_from(pack.level_dir("RFMAP001"))
	var root := Node2D.new()
	get_root().add_child(root)
	var mc := MatchController.new()
	mc.players = 1
	mc.computer_fills_sides = false
	root.add_child(mc)
	mc.setup(pack, level, pack.pack_dir, root)
	mc.skip_start_hangar()
	var hud := PlaceholderHud.new()
	root.add_child(hud)
	hud.setup(mc, true)
	for i in 3:
		await process_frame
	var shown := []
	for l in hud.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and String(l.text) != "":
			shown.append(String(l.text))
	_check(shown.is_empty(), "a Return Fire match shows no placeholder text (%s)" % [shown])
	var t := PlaceholderHud.text(pack, "win_banner", {"side": level.side_colour(0).to_upper()})
	_check(t == "TAN WINS  -  flag captured", "the win banner (%s)" % t)
	mc.queue_free()
	print("hud_strings_pack_check: %s" % ("PASS" if _failures == 0 else "%d FAILED" % _failures))
	quit(0 if _failures == 0 else 1)
