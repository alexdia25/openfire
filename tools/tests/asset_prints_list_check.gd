# The original pack's fingerprints (issue #141): packs/registry/original_pc_prints.json lists a hash of every file, of every image's drawn pixels
# and of every sound's samples in packs/original_pc (AssetPrints, the engine's editor/asset_prints.gd), and only those hashes are committed. A
# game made with the engine checks its builds against this list (openfire-nettest's CI) to prove they hold none of Return Fire's assets.
# This check fails when the local pack has a print the list lacks (the importer changed its output): write it again with
#   godot --headless --path . --script res://addons/openfire_engine/tools/asset_prints.gd -- write <abs path>/packs/original_pc <abs path>/packs/registry/original_pc_prints.json
# (it keeps the prints the list already held). With no imported pack (CI) there is nothing to compare, and it passes.
#   godot --headless --path . --script res://tools/tests/asset_prints_list_check.gd
extends SceneTree

const PACK := "res://packs/original_pc"
const LIST := "res://packs/registry/original_pc_prints.json"

var _failures := 0


func _check(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		_failures += 1


func _init() -> void:
	var list: Variant = JSON.parse_string(FileAccess.get_file_as_string(LIST))
	_check(list is Dictionary and int(list.get("version", 0)) == AssetPrints.VERSION, "the list is committed and reads")
	if not list is Dictionary:
		quit(1)
		return
	_check(list["file"].size() > 1000 and list["pixels"].size() > 1000 and list["pcm"].size() > 10, "it holds the pack's prints (%d file, %d pixel, %d sound)"
			% [list["file"].size(), list["pixels"].size(), list["pcm"].size()])
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(PACK)):
		print("no imported pack: nothing to compare (CI)")
	else:
		var now := AssetPrints.of_dir(ProjectSettings.globalize_path(PACK))
		var missing := 0
		for kind in ["file", "pixels", "pcm"]:
			for h in now[kind]:
				if not list[kind].has(h):
					missing += 1
					if missing <= 10:
						print("  not listed: %s %s" % [kind, now[kind][h]])
		_check(missing == 0, "every print of the imported pack is listed (%d missing; write the list again)" % missing)
	print("asset_prints_list_check: %s" % ("PASS" if _failures == 0 else "%d FAILED" % _failures))
	quit(0 if _failures == 0 else 1)
