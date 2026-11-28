extends SceneTree

# Unified E2E Runner for Lanternbound (Fener Yolu).
# Usage:
#   Godot_v4.7.2-stable_mono_win64_console.exe --headless --path <godot_dir> --script res://tests/e2e/run_e2e.gd -- [options]
# Options:
#   --tier=1|2|3|4|all    (default: all)
#   --dry-run             List planned cases & validate setup without executing gameplay
#   --opengl-smoke        Run focused OpenGL rendering + Poyraz shader + Audio smoke check
#   --filter=<substr>     Run only cases whose id or title contains <substr>
#   --report-json=<path>  Write JSON summary report
#   --report-md=<path>    Write Markdown summary report

const HARNESS_PATH := "res://tests/e2e/e2e_harness.gd"
const TIER_SCRIPTS := {
	1: "res://tests/e2e/test_tier1_features.gd",
	2: "res://tests/e2e/test_tier2_boundaries.gd",
	3: "res://tests/e2e/test_tier3_pairwise.gd",
	4: "res://tests/e2e/test_tier4_scenarios.gd",
}

var _tier_arg: String = "all"
var _dry_run: bool = false
var _opengl_smoke: bool = false
var _filter: String = ""
var _report_json: String = ""
var _report_md: String = ""
var _parse_error: String = ""

func _init() -> void:
	for raw in OS.get_cmdline_user_args():
		var arg := String(raw)
		if arg == "--dry-run":
			_dry_run = true
		elif arg == "--opengl-smoke":
			_opengl_smoke = true
		elif arg.begins_with("--tier="):
			_tier_arg = arg.substr(7).strip_edges().to_lower()
		elif arg.begins_with("--filter="):
			_filter = arg.substr(9).strip_edges()
		elif arg.begins_with("--report-json="):
			_report_json = arg.substr(14).strip_edges()
		elif arg.begins_with("--report-md="):
			_report_md = arg.substr(12).strip_edges()
		else:
			_parse_error = "Unknown CLI argument: %s" % arg
			return

	if not (_tier_arg in ["1", "2", "3", "4", "all"]):
		_parse_error = "Invalid --tier value: '%s' (expected 1|2|3|4|all)" % _tier_arg

func _initialize() -> void:
	if _parse_error != "":
		printerr("[E2E][FATAL] %s" % _parse_error)
		quit(2)
		return
	call_deferred("_async_main")

func _selected_tiers() -> Array[int]:
	if _tier_arg == "all":
		return [1, 2, 3, 4]
	return [int(_tier_arg)]

func _async_main() -> void:
	var t_start := Time.get_ticks_msec()
	var h_script = load(HARNESS_PATH)
	if h_script == null:
		printerr("[E2E][FATAL] Failed to load harness: %s" % HARNESS_PATH)
		quit(2)
		return

	var h = h_script.new(self)
	if h == null:
		printerr("[E2E][FATAL] Failed to instantiate harness")
		quit(2)
		return

	var suites := {}
	var tiers := _selected_tiers()
	for t in tiers:
		var path := String(TIER_SCRIPTS[t])
		var sc = load(path)
		if sc == null:
			printerr("[E2E][FATAL] Failed to load tier %d script: %s" % [t, path])
			quit(2)
			return
		var inst = sc.new()
		if inst == null or not inst.has_method("get_case_defs") or not inst.has_method("run"):
			printerr("[E2E][FATAL] Tier %d script missing get_case_defs()/run(): %s" % [t, path])
			quit(2)
			return
		suites[t] = inst

	var engine_ver := String(Engine.get_version_info().get("string", "unknown"))
	var adapter_name := RenderingServer.get_video_adapter_name()
	var user_dir := OS.get_user_data_dir()
	print("============================================================")
	print("Lanternbound E2E Runner | Engine %s | Adapter: %s" % [engine_ver, adapter_name if adapter_name != "" else "Headless"])
	print("User Data Dir: %s" % user_dir)
	print("Selected Tiers: %s | DryRun=%s | OpenGLSmoke=%s | Filter='%s'" % [str(tiers), str(_dry_run), str(_opengl_smoke), _filter])
	print("============================================================")

	if _dry_run:
		var total_planned := 0
		for t in tiers:
			var defs: Array = suites[t].call("get_case_defs")
			var matched := 0
			for d in defs:
				var cid := String(d["id"])
				var title := String(d["title"])
				if _filter == "" or cid.to_lower().contains(_filter.to_lower()) or title.to_lower().contains(_filter.to_lower()):
					if not _opengl_smoke or _is_opengl_smoke_case(cid):
						matched += 1
						print("  [DRY-RUN][T%d] %s — %s" % [t, cid, title])
			total_planned += matched
			print("Tier %d planned cases: %d" % [t, matched])
		print("Total planned cases: %d" % total_planned)
		_write_reports([], t_start, engine_ver, adapter_name, user_dir, true)
		quit(0)
		return

	# Mandatory save backup/isolation even if invoked directly without run_e2e.ps1
	h.call("init_save_isolation")

	if _opengl_smoke:
		await _run_opengl_smoke(h, suites, tiers)
	else:
		for t in tiers:
			print("\n--- Running Tier %d ---" % t)
			await suites[t].call("run", h, _filter)

	await h.call("teardown_main")
	h.call("restore_save_isolation")

	var results: Array = h.call("get_results")
	var summary := _print_summary(results, t_start)
	_write_reports(results, t_start, engine_ver, adapter_name, user_dir, false)

	var exit_code := 0 if int(summary["failed"]) == 0 else 1
	if int(summary.get("final_orphans", 0)) > 0 and exit_code == 0:
		printerr("[E2E][FAIL] Final orphan node count > 0: %d" % int(summary.get("final_orphans", 0)))
		exit_code = 1
	if results.is_empty():
		printerr("[E2E][FATAL] Zero test cases executed!")
		exit_code = 2
	quit(exit_code)

func _is_opengl_smoke_case(cid: String) -> bool:
	return cid in ["T1_CORE_01", "T1_POY_01", "T1_POY_02", "T1_POY_03", "T1_POY_04", "T1_POY_05", "T1_AUD_05", "T4_SCEN_06", "T4_SCEN_16"]

func _run_opengl_smoke(h: Variant, suites: Dictionary, tiers: Array[int]) -> void:
	print("\n--- Running OpenGL Smoke Subset ---")
	for t in tiers:
		var defs: Array = suites[t].call("get_case_defs")
		for d in defs:
			var cid := String(d["id"])
			if _is_opengl_smoke_case(cid):
				if _filter == "" or cid.to_lower().contains(_filter.to_lower()):
					await h.call("run_case", t, cid, String(d["title"]), d["fn"])

func _print_summary(results: Array, t_start: int) -> Dictionary:
	var by_tier := {}
	var total_pass := 0
	var total_fail := 0
	var max_orphans := 0

	for r in results:
		var t := int(r["tier"])
		if not by_tier.has(t):
			by_tier[t] = {"pass": 0, "fail": 0}
		if bool(r["passed"]):
			by_tier[t]["pass"] += 1
			total_pass += 1
		else:
			by_tier[t]["fail"] += 1
			total_fail += 1
		max_orphans = maxi(max_orphans, int(r["orphan_nodes"]))

	var final_orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var elapsed_ms := Time.get_ticks_msec() - t_start

	print("\n==================== E2E SUMMARY ====================")
	var tier_keys := by_tier.keys()
	tier_keys.sort()
	for t in tier_keys:
		var p := int(by_tier[t]["pass"])
		var f := int(by_tier[t]["fail"])
		print("  Tier %d: %d passed, %d failed (total %d)" % [t, p, f, p + f])
	print("  TOTAL : %d passed, %d failed (total %d) in %d ms" % [total_pass, total_fail, results.size(), elapsed_ms])
	print("  ORPHAN NODES: final=%d, peak=%d" % [final_orphans, max_orphans])
	print("=====================================================")
	return {"passed": total_pass, "failed": total_fail, "final_orphans": final_orphans, "peak_orphans": max_orphans, "elapsed_ms": elapsed_ms}

func _write_reports(results: Array, t_start: int, engine_ver: String, adapter_name: String, user_dir: String, is_dry_run: bool) -> void:
	var elapsed_ms := Time.get_ticks_msec() - t_start
	var passed := 0
	var failed := 0
	for r in results:
		if bool(r["passed"]): passed += 1
		else: failed += 1

	if _report_json != "":
		var payload := {
			"engine_version": engine_ver,
			"adapter": adapter_name,
			"user_data_dir": user_dir,
			"dry_run": is_dry_run,
			"opengl_smoke": _opengl_smoke,
			"tier_arg": _tier_arg,
			"elapsed_ms": elapsed_ms,
			"passed": passed,
			"failed": failed,
			"total": results.size(),
			"final_orphan_nodes": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
			"cases": results,
		}
		var jf := FileAccess.open(_report_json, FileAccess.WRITE)
		if jf != null:
			jf.store_string(JSON.stringify(payload, "\t"))
			jf.close()
			print("JSON report written: %s" % _report_json)
		else:
			printerr("[E2E][WARN] Failed to write JSON report to: %s" % _report_json)

	if _report_md != "":
		var lines: Array[String] = []
		lines.append("# Lanternbound E2E Report")
		lines.append("")
		lines.append("- **Engine**: `%s`" % engine_ver)
		lines.append("- **Adapter**: `%s`" % (adapter_name if adapter_name != "" else "Headless"))
		lines.append("- **Tier**: `%s` | **Dry Run**: `%s` | **OpenGL Smoke**: `%s`" % [_tier_arg, str(is_dry_run), str(_opengl_smoke)])
		lines.append("- **Total**: %d passed, %d failed (%d total) in %d ms" % [passed, failed, results.size(), elapsed_ms])
		lines.append("")
		lines.append("| Tier | Case | Status | Duration (ms) | Orphans | Notes |")
		lines.append("|---|---|---|---|---|---|")
		for r in results:
			var st := "PASS" if bool(r["passed"]) else "FAIL"
			var notes := "; ".join(r["failures"]) if not bool(r["passed"]) else "OK"
			lines.append("| T%d | `%s` %s | **%s** | %d | %d | %s |" % [int(r["tier"]), String(r["id"]), String(r["title"]), st, int(r["duration_ms"]), int(r["orphan_nodes"]), notes.replace("|", "\\|")])
		var mf := FileAccess.open(_report_md, FileAccess.WRITE)
		if mf != null:
			mf.store_string("\n".join(lines) + "\n")
			mf.close()
			print("Markdown report written: %s" % _report_md)
		else:
			printerr("[E2E][WARN] Failed to write Markdown report to: %s" % _report_md)
