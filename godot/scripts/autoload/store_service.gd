extends Node

signal purchase_completed(success: bool, message_key: String)
signal restore_completed(success: bool, message_key: String)

const PRODUCT_ID := "lanternbound_full_journey"

var _billing_plugin: Object = null
var _billing_kind: String = ""
var _pending_purchase: bool = false
var _restore_requested: bool = false
var _native_price: String = ""

func _ready() -> void:
	_detect_billing_plugin()
	set_process(_billing_kind == "app_store")

func _process(_delta: float) -> void:
	if _billing_kind != "app_store" or _billing_plugin == null:
		set_process(false)
		return
	if not _billing_plugin.has_method("get_pending_event_count") or not _billing_plugin.has_method("pop_pending_event"):
		return
	while int(_billing_plugin.call("get_pending_event_count")) > 0:
		var ev = _billing_plugin.call("pop_pending_event")
		if ev is Dictionary:
			_handle_ios_event(ev as Dictionary)

func _handle_ios_event(ev: Dictionary) -> void:
	var ev_type := String(ev.get("type", ""))
	var ev_result := String(ev.get("result", ""))
	var pid := String(ev.get("product_id", ""))
	if ev_type == "purchase":
		if ev_result == "ok" and (pid == PRODUCT_ID or pid == ""):
			var gs := _gs()
			if gs != null:
				gs.set("full_unlocked", true)
				if gs.has_method("save_data"):
					gs.call("save_data")
			if _billing_plugin != null and _billing_plugin.has_method("finish_transaction") and pid != "":
				_billing_plugin.call("finish_transaction", pid)
			_pending_purchase = false
			emit_signal("purchase_completed", true, "iap.unlockedToast")
		elif ev_result != "progress":
			_pending_purchase = false
			emit_signal("purchase_completed", false, "iap.unavailable")
	elif ev_type == "restore":
		if ev_result == "ok" and (pid == PRODUCT_ID or pid == ""):
			var gs := _gs()
			if gs != null:
				gs.set("full_unlocked", true)
				if gs.has_method("save_data"):
					gs.call("save_data")
			emit_signal("restore_completed", true, "iap.unlockedToast")
		elif ev_result == "completed":
			if not is_full_unlocked():
				emit_signal("restore_completed", false, "iap.restoreEmpty")
		elif ev_result != "progress":
			emit_signal("restore_completed", false, "iap.restoreEmpty")

func _detect_billing_plugin() -> void:
	_billing_plugin = null
	_billing_kind = ""
	if Engine.has_singleton("GodotGooglePlayBilling"):
		_billing_plugin = Engine.get_singleton("GodotGooglePlayBilling")
		_billing_kind = "google_play"
		if _billing_plugin.has_signal("purchases_updated") and not _billing_plugin.is_connected("purchases_updated", _on_gp_purchases_updated):
			_billing_plugin.connect("purchases_updated", _on_gp_purchases_updated)
		if _billing_plugin.has_signal("purchase_error") and not _billing_plugin.is_connected("purchase_error", _on_gp_purchase_error):
			_billing_plugin.connect("purchase_error", _on_gp_purchase_error)
		if _billing_plugin.has_signal("query_purchases_response") and not _billing_plugin.is_connected("query_purchases_response", _on_gp_query_purchases):
			_billing_plugin.connect("query_purchases_response", _on_gp_query_purchases)
		if _billing_plugin.has_signal("connected") and not _billing_plugin.is_connected("connected", _on_gp_connected):
			_billing_plugin.connect("connected", _on_gp_connected)
		if _billing_plugin.has_method("startConnection"):
			_billing_plugin.call("startConnection")
	elif Engine.has_singleton("InAppStore"):
		_billing_plugin = Engine.get_singleton("InAppStore")
		_billing_kind = "app_store"

func _on_gp_connected() -> void:
	if _billing_plugin != null and _billing_plugin.has_method("queryPurchases"):
		_billing_plugin.call("queryPurchases", "inapp")

func _gs() -> Node:
	return get_node_or_null("/root/GameState")

func _on_gp_purchases_updated(purchases: Array) -> void:
	var unlocked_now := false
	var has_pending := false
	for p in purchases:
		if p is Dictionary and String(p.get("sku", p.get("product_id", ""))) == PRODUCT_ID:
			var p_state := int(p.get("purchase_state", 1))
			if p_state == 1:
				unlocked_now = true
				if _billing_plugin != null and _billing_plugin.has_method("acknowledgePurchase") and not bool(p.get("is_acknowledged", false)):
					_billing_plugin.call("acknowledgePurchase", String(p.get("purchase_token", "")))
			elif p_state == 2:
				has_pending = true
	if unlocked_now:
		var gs := _gs()
		if gs != null:
			gs.set("full_unlocked", true)
			if gs.has_method("save_data"):
				gs.call("save_data")
		_pending_purchase = false
		emit_signal("purchase_completed", true, "iap.unlockedToast")
	elif has_pending:
		_pending_purchase = true
	elif _pending_purchase:
		_pending_purchase = false
		emit_signal("purchase_completed", false, "iap.unavailable")

func _on_gp_purchase_error(_code: int, _msg: String) -> void:
	_pending_purchase = false
	emit_signal("purchase_completed", false, "iap.unavailable")

func _on_gp_query_purchases(query_result: Dictionary) -> void:
	var found := false
	if int(query_result.get("status", 1)) == 0:
		for p in query_result.get("purchases", []):
			if p is Dictionary and String(p.get("sku", p.get("product_id", ""))) == PRODUCT_ID:
				if int(p.get("purchase_state", 1)) == 1:
					found = true
					if _billing_plugin != null and _billing_plugin.has_method("acknowledgePurchase") and not bool(p.get("is_acknowledged", false)):
						_billing_plugin.call("acknowledgePurchase", String(p.get("purchase_token", "")))
	var was_restore_req := _restore_requested
	_restore_requested = false
	if found:
		var gs := _gs()
		if gs != null:
			gs.set("full_unlocked", true)
			if gs.has_method("save_data"):
				gs.call("save_data")
		emit_signal("restore_completed", true, "iap.unlockedToast")
	elif was_restore_req:
		emit_signal("restore_completed", false, "iap.restoreEmpty")

func is_full_unlocked() -> bool:
	var gs := _gs()
	return bool(gs.get("full_unlocked")) if gs != null else false

func has_native_billing() -> bool:
	return _billing_plugin != null

func get_price_text() -> String:
	if _native_price != "":
		return _native_price
	var gs := _gs()
	var cur := String(gs.get("lang")) if gs != null else "tr"
	return "₺149,99" if cur == "tr" else "$4.99"

func purchase_full_journey() -> void:
	if is_full_unlocked():
		emit_signal("purchase_completed", true, "iap.unlockedToast")
		return
	if not has_native_billing():
		_pending_purchase = false
		emit_signal("purchase_completed", false, "iap.unavailable")
		return
	_pending_purchase = true
	if _billing_kind == "google_play" and _billing_plugin.has_method("purchase"):
		_billing_plugin.call("purchase", PRODUCT_ID)
	elif _billing_kind == "app_store" and _billing_plugin.has_method("purchase"):
		_billing_plugin.call("purchase", {"product_id": PRODUCT_ID})
	else:
		_pending_purchase = false
		emit_signal("purchase_completed", false, "iap.unavailable")

func restore_purchases() -> void:
	if is_full_unlocked():
		_restore_requested = false
		emit_signal("restore_completed", true, "iap.unlockedToast")
		return
	if not has_native_billing():
		_restore_requested = false
		emit_signal("restore_completed", false, "iap.restoreEmpty")
		return
	_restore_requested = true
	if _billing_kind == "google_play" and _billing_plugin.has_method("queryPurchases"):
		_billing_plugin.call("queryPurchases", "inapp")
	elif _billing_kind == "app_store" and _billing_plugin.has_method("restore_purchases"):
		_billing_plugin.call("restore_purchases")
	else:
		_restore_requested = false
		emit_signal("restore_completed", false, "iap.restoreEmpty")

func grant_test_entitlement() -> void:
	if OS.is_debug_build() or OS.has_feature("editor"):
		var gs := _gs()
		if gs != null:
			gs.set("full_unlocked", true)
			if gs.has_method("save_data"):
				gs.call("save_data")
		emit_signal("purchase_completed", true, "iap.unlockedToast")

func reset_for_test() -> void:
	_pending_purchase = false
	_restore_requested = false
	_native_price = ""
