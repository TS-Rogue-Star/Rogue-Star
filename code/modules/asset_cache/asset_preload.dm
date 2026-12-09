/////////////////////////////////////////////////////////////////////////
// Created by Lira for Rogue Star December 2026: Asset Preload Logging //
/////////////////////////////////////////////////////////////////////////

#define ASSET_PRELOAD_REPORT_TIMEOUT (60 SECONDS)

/datum/asset_preload_manifest
	var/list/versions
	var/list/icon_resources = list()
	var/id
	var/entries_json

/datum/asset_preload_manifest/New(list/offered)
	var/list/names = list()
	for(var/name in offered)
		names += name
	sortTim(names, GLOBAL_PROC_REF(cmp_text_asc))
	versions = list()
	var/list/entries = list()
	for(var/name in names)
		var/datum/asset_cache_item/item = offered[name]
		versions[name] = item.md5
		var/list/entry = list(name, item.md5)
		if(item.is_generated_icon)
			icon_resources[name] = item.resource
			entry += icon_reference_name(name)
		entries += list(entry)
	entries_json = json_encode(entries)
	id = md5(entries_json)

/datum/asset_preload_manifest/proc/icon_reference_name(name)
	var/dot = findlasttext(name, ".")
	var/extension = dot ? copytext(name, dot) : ".png"
	return "rs-preload-ref-[versions[name]][extension]"

/proc/get_asset_preload_manifest(list/offered)
	var/static/datum/asset_preload_manifest/last_manifest
	if(last_manifest && length(last_manifest.versions) == length(offered))
		var/matches = TRUE
		for(var/name in offered)
			var/datum/asset_cache_item/item = offered[name]
			if(last_manifest.versions[name] != item.md5 || item.is_generated_icon != (name in last_manifest.icon_resources))
				matches = FALSE
				break
		if(matches)
			return last_manifest
	last_manifest = new(offered)
	return last_manifest

/client
	var/asset_preload_started = FALSE
	var/asset_preload_running = FALSE
	var/asset_preload_rescan_pending = FALSE
	var/list/asset_preload_direct_offers
	var/list/asset_preload_retry_versions
	var/asset_preload_job = 0
	var/asset_preload_references_sent = FALSE
	var/asset_preload_manifest_sent = FALSE
	var/asset_preload_audit_offers
	var/asset_preload_deadline = 0
	var/list/asset_preload_partial_passed
	var/list/asset_preload_partial_failures
	var/datum/asset_preload_manifest/pending_asset_manifest

/client/proc/preload_assets(rescan = FALSE)
	if(!length(SSassets.preload) || (asset_preload_started && !rescan))
		return
	if(asset_preload_running || pending_asset_manifest)
		asset_preload_rescan_pending = TRUE
		return
	asset_preload_started = TRUE
	asset_preload_running = TRUE
	var/list/retry_versions
	if(rescan)
		retry_versions = asset_preload_retry_versions
		if(byond_version < 516 && !length(retry_versions))
			retry_versions = sent_assets
	getFilesSlow(src, SSassets.preload, FALSE, retry_versions = retry_versions, rescan = rescan)

/client/proc/report_asset_preload(datum/asset_preload_manifest/manifest, acknowledged, audit_offers)
	if(pending_asset_manifest)
		interrupt_asset_preload("superseded", FALSE)
	pending_asset_manifest = manifest
	asset_preload_audit_offers = audit_offers
	asset_preload_references_sent = FALSE
	var/job = ++asset_preload_job
	if(!length(manifest.versions))
		finish_asset_preload("verification=no_offers")
		return
	if(!acknowledged || byond_version < 516 || !winexists(src, "asset_preload_report"))
		var/list/retry_names = (!acknowledged || byond_version >= 516) ? manifest.versions : list()
		finish_asset_preload("verification=unknown reason=[!acknowledged ? "queue_timeout" : "unavailable"]", retry_names = retry_names)
		return
	asset_preload_deadline = world.time + ASSET_PRELOAD_REPORT_TIMEOUT
	show_asset_preload_report()
	addtimer(CALLBACK(src, PROC_REF(asset_preload_timeout), job), ASSET_PRELOAD_REPORT_TIMEOUT)

/client/proc/show_asset_preload_report()
	var/static/verifier = 'code/modules/asset_cache/preload_report.js'
	var/static/verifier_name
	if(!verifier_name)
		verifier_name = "rs-preload-report-[md5(verifier)].js"
	if(!asset_preload_references_sent)
		src << browse_rsc(verifier, verifier_name)
	var/recheck = !isnull(asset_preload_audit_offers) || (asset_preload_retry_versions && length(pending_asset_manifest.versions & asset_preload_retry_versions) > 0)
	var/page = "<!doctype html><meta charset='utf-8'><script src='[verifier_name]' data-manifest='[pending_asset_manifest.id]' data-job='[asset_preload_job]' data-references='[asset_preload_references_sent]' data-recheck='[recheck]'></script>"
	asset_preload_manifest_sent = FALSE
	src << browse(page, "window=asset_preload_report")

/client/proc/asset_preload_timeout(job)
	if(job != asset_preload_job || !pending_asset_manifest)
		return
	var/remaining = asset_preload_deadline - world.time
	if(remaining > 0)
		addtimer(CALLBACK(src, PROC_REF(asset_preload_timeout), job), remaining)
		return
	interrupt_asset_preload("report_timeout")

/client/proc/interrupt_asset_preload(reason, run_pending = TRUE)
	var/datum/asset_preload_manifest/manifest = pending_asset_manifest
	if(!manifest)
		return
	var/result = "verification=unknown reason=[reason]"
	var/list/retry_names = manifest.versions
	var/checked = length(asset_preload_partial_passed) + length(asset_preload_partial_failures)
	if(checked)
		result += " checked=[checked]/[length(manifest.versions)]"
		if(length(asset_preload_partial_passed))
			retry_names = manifest.versions - asset_preload_partial_passed
		if(length(asset_preload_partial_failures))
			result += " failed=[json_encode(asset_preload_partial_failures)]"
	finish_asset_preload(result, run_pending, retry_names, asset_preload_partial_failures)

/client/proc/finish_asset_preload(result, run_pending = TRUE, list/retry_names, list/failed_names)
	var/datum/asset_preload_manifest/manifest = pending_asset_manifest
	if(!manifest)
		return
	var/repair_audit = FALSE
	if(islist(retry_names))
		LAZYREMOVE(asset_preload_retry_versions, manifest.versions)
		for(var/name in retry_names)
			var/version = manifest.versions[name]
			if(sent_assets[name] == version)
				LAZYSET(asset_preload_retry_versions, name, version)
				if(name in failed_names)
					sent_assets -= name
				if(!isnull(asset_preload_audit_offers))
					repair_audit = TRUE
	var/count = length(manifest.versions)
	var/offers = isnull(asset_preload_audit_offers) ? count : asset_preload_audit_offers
	var/audit = isnull(asset_preload_audit_offers) ? "" : " audit_catalog=[count]"
	pending_asset_manifest = null
	asset_preload_audit_offers = null
	asset_preload_partial_passed = null
	asset_preload_partial_failures = null
	log_asset("Preload client=[key] offered=[offers] manifest=[manifest.id][audit] [result]")
	if(run_pending)
		asset_preload_running = FALSE
		if(asset_preload_rescan_pending || repair_audit)
			asset_preload_rescan_pending = FALSE
			INVOKE_ASYNC(src, PROC_REF(preload_assets), TRUE)

/client/proc/receive_asset_preload_report(job, manifest_id, baseline, changes, checked, history)
	var/datum/asset_preload_manifest/manifest = pending_asset_manifest
	if(!manifest || manifest.id != manifest_id || job != "[asset_preload_job]")
		return
	if(baseline == "manifest")
		if(!asset_preload_manifest_sent && !length(changes))
			asset_preload_manifest_sent = TRUE
			asset_preload_deadline = world.time + ASSET_PRELOAD_REPORT_TIMEOUT
			src << output(list2params(list(job, manifest.id, manifest.entries_json)), "asset_preload_report:receivePreloadManifest")
		return
	if(baseline == "history_match" && !length(changes) && isnull(asset_preload_audit_offers))
		finish_asset_preload("baseline=known verification=history_match verified_updates=unknown")
		return
	if(baseline == "unavailable")
		interrupt_asset_preload("browser_unavailable")
		return
	var/catalog_size = length(manifest.versions)
	if(!(baseline in list("known", "unknown", "references", "progress")) || length(changes) > catalog_size * 10)
		return
	var/list/updated = list()
	var/list/added = list()
	var/list/failed = list()
	var/list/requested = list()
	var/list/passed
	var/previous_index = 0
	if(length(changes))
		for(var/entry in splittext(changes, ","))
			var/action = copytext(entry, 1, 2)
			var/index = text2num(copytext(entry, 2))
			if(!isnum(index) || index != round(index) || index <= previous_index || index > catalog_size)
				return
			previous_index = index
			var/name = manifest.versions[index]
			switch(action)
				if("r")
					if(baseline != "references" || !(name in manifest.icon_resources))
						return
					requested += name
				if("u")
					updated += name
				if("a")
					added += name
				if("s")
					if(baseline != "progress")
						return
					LAZYADD(passed, name)
				if("f")
					failed += name
				else
					return
	if(baseline == "progress")
		var/completed = length(passed) + length(failed)
		if(length(updated) || length(added) || completed != text2num(checked) || completed >= catalog_size)
			return
		if(completed <= length(asset_preload_partial_passed) + length(asset_preload_partial_failures))
			return
		asset_preload_partial_passed = passed
		asset_preload_partial_failures = failed
		asset_preload_deadline = world.time + ASSET_PRELOAD_REPORT_TIMEOUT
		return
	if(baseline == "references")
		if(asset_preload_references_sent || !length(requested) || length(updated) || length(added) || length(failed))
			return
		asset_preload_references_sent = TRUE
		asset_preload_deadline = world.time + ASSET_PRELOAD_REPORT_TIMEOUT
		for(var/name in requested)
			src << browse_rsc(manifest.icon_resources[name], manifest.icon_reference_name(name))
		show_asset_preload_report()
		return
	if(baseline == "unknown" && (length(updated) || length(added)))
		return
	var/result = "baseline=[baseline] verified_updates=[baseline == "known" ? "[length(updated)]" : "unknown"]"
	if(history in list("write_failed", "fallback", "unavailable"))
		result += " history=[history]"
	if(length(updated))
		result += " updated=[json_encode(updated)]"
	if(length(added))
		result += " added=[json_encode(added)]"
	if(length(failed))
		result += " failed=[json_encode(failed)]"
	finish_asset_preload(result, retry_names = failed, failed_names = failed)

#undef ASSET_PRELOAD_REPORT_TIMEOUT
