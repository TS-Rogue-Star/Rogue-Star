////////////////////////////////////////////////////////////////////////////////////
// Updated by Lira for Rogue Star September 2026: Atlas Transparency Persistence ///
////////////////////////////////////////////////////////////////////////////////////
// Updated by Lira for Rogue Star October 2026: Character Designer Cache Recovery //
////////////////////////////////////////////////////////////////////////////////////

//DEFINITIONS FOR ASSET DATUMS START HERE.

/datum/asset/simple/tgui
	// keep_local_name = TRUE
	assets = list(
		"tgui.bundle.js" = file("tgui/public/tgui.bundle.js"),
		"tgui.bundle.css" = file("tgui/public/tgui.bundle.css"),
	)


/datum/asset/simple/headers
	assets = list(
		"alarm_green.gif" 			= 'icons/program_icons/alarm_green.gif',
		"alarm_red.gif" 			= 'icons/program_icons/alarm_red.gif',
		"batt_5.gif" 				= 'icons/program_icons/batt_5.gif',
		"batt_20.gif" 				= 'icons/program_icons/batt_20.gif',
		"batt_40.gif" 				= 'icons/program_icons/batt_40.gif',
		"batt_60.gif" 				= 'icons/program_icons/batt_60.gif',
		"batt_80.gif" 				= 'icons/program_icons/batt_80.gif',
		"batt_100.gif" 				= 'icons/program_icons/batt_100.gif',
		"charging.gif" 				= 'icons/program_icons/charging.gif',
		"downloader_finished.gif" 	= 'icons/program_icons/downloader_finished.gif',
		"downloader_running.gif" 	= 'icons/program_icons/downloader_running.gif',
		"ntnrc_idle.gif"			= 'icons/program_icons/ntnrc_idle.gif',
		"ntnrc_new.gif"				= 'icons/program_icons/ntnrc_new.gif',
		"power_norm.gif"			= 'icons/program_icons/power_norm.gif',
		"power_warn.gif"			= 'icons/program_icons/power_warn.gif',
		"sig_high.gif" 				= 'icons/program_icons/sig_high.gif',
		"sig_low.gif" 				= 'icons/program_icons/sig_low.gif',
		"sig_lan.gif" 				= 'icons/program_icons/sig_lan.gif',
		"sig_none.gif" 				= 'icons/program_icons/sig_none.gif',
		"smmon_0.gif" 				= 'icons/program_icons/smmon_0.gif',
		"smmon_1.gif" 				= 'icons/program_icons/smmon_1.gif',
		"smmon_2.gif" 				= 'icons/program_icons/smmon_2.gif',
		"smmon_3.gif" 				= 'icons/program_icons/smmon_3.gif',
		"smmon_4.gif" 				= 'icons/program_icons/smmon_4.gif',
		"smmon_5.gif" 				= 'icons/program_icons/smmon_5.gif',
		"smmon_6.gif" 				= 'icons/program_icons/smmon_6.gif',
		// "borg_mon.gif"				= 'icons/program_icons/borg_mon.gif'
	)

// /datum/asset/simple/radar_assets
// 	assets = list(
// 		"ntosradarbackground.png"	= 'icons/UI_Icons/tgui/ntosradar_background.png',
// 		"ntosradarpointer.png"		= 'icons/UI_Icons/tgui/ntosradar_pointer.png',
// 		"ntosradarpointerS.png"		= 'icons/UI_Icons/tgui/ntosradar_pointer_S.png'
// 	)

// /datum/asset/spritesheet/simple/pda
// 	name = "pda"
// 	assets = list(
// 		"atmos"			= 'icons/pda_icons/pda_atmos.png',
// 		"back"			= 'icons/pda_icons/pda_back.png',
// 		"bell"			= 'icons/pda_icons/pda_bell.png',
// 		"blank"			= 'icons/pda_icons/pda_blank.png',
// 		"boom"			= 'icons/pda_icons/pda_boom.png',
// 		"bucket"		= 'icons/pda_icons/pda_bucket.png',
// 		"medbot"		= 'icons/pda_icons/pda_medbot.png',
// 		"floorbot"		= 'icons/pda_icons/pda_floorbot.png',
// 		"cleanbot"		= 'icons/pda_icons/pda_cleanbot.png',
// 		"crate"			= 'icons/pda_icons/pda_crate.png',
// 		"cuffs"			= 'icons/pda_icons/pda_cuffs.png',
// 		"eject"			= 'icons/pda_icons/pda_eject.png',
// 		"flashlight"	= 'icons/pda_icons/pda_flashlight.png',
// 		"honk"			= 'icons/pda_icons/pda_honk.png',
// 		"mail"			= 'icons/pda_icons/pda_mail.png',
// 		"medical"		= 'icons/pda_icons/pda_medical.png',
// 		"menu"			= 'icons/pda_icons/pda_menu.png',
// 		"mule"			= 'icons/pda_icons/pda_mule.png',
// 		"notes"			= 'icons/pda_icons/pda_notes.png',
// 		"power"			= 'icons/pda_icons/pda_power.png',
// 		"rdoor"			= 'icons/pda_icons/pda_rdoor.png',
// 		"reagent"		= 'icons/pda_icons/pda_reagent.png',
// 		"refresh"		= 'icons/pda_icons/pda_refresh.png',
// 		"scanner"		= 'icons/pda_icons/pda_scanner.png',
// 		"signaler"		= 'icons/pda_icons/pda_signaler.png',
// 		"skills"		= 'icons/pda_icons/pda_skills.png',
// 		"status"		= 'icons/pda_icons/pda_status.png',
// 		"dronephone"	= 'icons/pda_icons/pda_dronephone.png',
// 		"emoji"			= 'icons/pda_icons/pda_emoji.png'
// 	)

// /datum/asset/spritesheet/simple/paper
// 	name = "paper"
// 	assets = list(
// 		"stamp-clown" = 'icons/stamp_icons/large_stamp-clown.png',
// 		"stamp-deny" = 'icons/stamp_icons/large_stamp-deny.png',
// 		"stamp-ok" = 'icons/stamp_icons/large_stamp-ok.png',
// 		"stamp-hop" = 'icons/stamp_icons/large_stamp-hop.png',
// 		"stamp-cmo" = 'icons/stamp_icons/large_stamp-cmo.png',
// 		"stamp-ce" = 'icons/stamp_icons/large_stamp-ce.png',
// 		"stamp-hos" = 'icons/stamp_icons/large_stamp-hos.png',
// 		"stamp-rd" = 'icons/stamp_icons/large_stamp-rd.png',
// 		"stamp-cap" = 'icons/stamp_icons/large_stamp-cap.png',
// 		"stamp-qm" = 'icons/stamp_icons/large_stamp-qm.png',
// 		"stamp-law" = 'icons/stamp_icons/large_stamp-law.png',
// 		"stamp-chap" = 'icons/stamp_icons/large_stamp-chap.png',
// 		"stamp-mime" = 'icons/stamp_icons/large_stamp-mime.png',
// 		"stamp-centcom" = 'icons/stamp_icons/large_stamp-centcom.png',
// 		"stamp-syndicate" = 'icons/stamp_icons/large_stamp-syndicate.png'
// 	)


// /datum/asset/simple/irv
// 	assets = list(
// 		"jquery-ui.custom-core-widgit-mouse-sortable-min.js" = 'html/IRV/jquery-ui.custom-core-widgit-mouse-sortable-min.js',
// 	)

// /datum/asset/group/irv
// 	children = list(
// 		/datum/asset/simple/jquery,
// 		/datum/asset/simple/irv
// 	)

/datum/asset/simple/generic
	assets = list(
		"search.js" = 'html/search.js',
		"panels.css" = 'html/panels.css',
		"loading.gif" = 'html/images/loading.gif',
		"ntlogo.png" = 'html/images/ntlogo.png',
		"talonlogo.png" = 'html/images/talonlogo.png', //RS Add
		"sglogo.png" = 'html/images/sglogo.png',
		"talisman.png" = 'html/images/talisman.png',
		"paper_bg.png" = 'html/images/paper_bg.png',
		"no_image32.png" = 'html/images/no_image32.png',
	)

/datum/asset/simple/changelog
	assets = list(
		"88x31.png" = 'html/88x31.png',
		"bug-minus.png" = 'html/bug-minus.png',
		"cross-circle.png" = 'html/cross-circle.png',
		"hard-hat-exclamation.png" = 'html/hard-hat-exclamation.png',
		"image-minus.png" = 'html/image-minus.png',
		"image-plus.png" = 'html/image-plus.png',
		"map-pencil.png" = 'html/map-pencil.png',
		"music-minus.png" = 'html/music-minus.png',
		"music-plus.png" = 'html/music-plus.png',
		"tick-circle.png" = 'html/tick-circle.png',
		"wrench-screwdriver.png" = 'html/wrench-screwdriver.png',
		"spell-check.png" = 'html/spell-check.png',
		"burn-exclamation.png" = 'html/burn-exclamation.png',
		"chevron.png" = 'html/chevron.png',
		"chevron-expand.png" = 'html/chevron-expand.png',
		"changelog.css" = 'html/changelog.css',
		"changelog.js" = 'html/changelog.js',
		"changelog.html" = 'html/changelog.html'
	)

// /datum/asset/group/goonchat
// 	children = list(
// 		/datum/asset/simple/jquery,
// 		/datum/asset/simple/goonchat,
// 		/datum/asset/spritesheet/goonchat,
// 		/datum/asset/simple/fontawesome
// 	)

/datum/asset/simple/jquery
	assets = list(
		"jquery.min.js"            = 'code/modules/tooltip/jquery.min.js',
	)

// /datum/asset/simple/goonchat
// 	assets = list(
// 		"json2.min.js"             = 'code/modules/goonchat/browserassets/js/json2.min.js',
// 		"browserOutput.js"         = 'code/modules/goonchat/browserassets/js/browserOutput.js',
// 		"browserOutput.css"	       = 'code/modules/goonchat/browserassets/css/browserOutput.css',
// 		"browserOutput_white.css"  = 'code/modules/goonchat/browserassets/css/browserOutput_white.css',
// 	)

/datum/asset/simple/fontawesome
	assets = list(
		"fa-regular-400.ttf" = 'html/font-awesome/webfonts/fa-regular-400.ttf',
		"fa-solid-900.ttf" = 'html/font-awesome/webfonts/fa-solid-900.ttf',
		"fa-v4compatibility.ttf" = 'html/font-awesome/webfonts/fa-v4compatibility.ttf',
		"font-awesome.css"    = 'html/font-awesome/css/all.min.css',
		"v4shim.css"          = 'html/font-awesome/css/v4-shims.min.css'
	) //RS Edit: Changes Font Awesome files as part of upgrade to 5.14.0 to 6.7.2  Port of TGStation PR88791 (Lira, July 2025)

/datum/asset/simple/tgfont
	assets = list(
		"tgfont.eot" = file("tgui/packages/tgfont/dist/tgfont.eot"),
		"tgfont.woff2" = file("tgui/packages/tgfont/dist/tgfont.woff2"),
		"tgfont.css" = file("tgui/packages/tgfont/dist/tgfont.css"),
	)


// /datum/asset/spritesheet/goonchat
// 	name = "chat"

// /datum/asset/spritesheet/goonchat/register()
// 	InsertAll("emoji", 'icons/emoji.dmi')

// 	// pre-loading all lanugage icons also helps to avoid meta
// 	InsertAll("language", 'icons/misc/language.dmi')
// 	// catch languages which are pulling icons from another file
// 	for(var/path in typesof(/datum/language))
// 		var/datum/language/L = path
// 		var/icon = initial(L.icon)
// 		if (icon != 'icons/misc/language.dmi')
// 			var/icon_state = initial(L.icon_state)
// 			Insert("language-[icon_state]", icon, icon_state=icon_state)

// 	..()

// /datum/asset/simple/permissions
// 	assets = list(
// 		"padlock.png"	= 'html/padlock.png'
// 	)

// /datum/asset/simple/notes
// 	assets = list(
// 		"high_button.png" = 'html/high_button.png',
// 		"medium_button.png" = 'html/medium_button.png',
// 		"minor_button.png" = 'html/minor_button.png',
// 		"none_button.png" = 'html/none_button.png',
// 	)

/datum/asset/simple/arcade
	assets = list(
		"boss1.gif" = 'icons/UI_Icons/Arcade/boss1.gif',
		"boss2.gif" = 'icons/UI_Icons/Arcade/boss2.gif',
		"boss3.gif" = 'icons/UI_Icons/Arcade/boss3.gif',
		"boss4.gif" = 'icons/UI_Icons/Arcade/boss4.gif',
		"boss5.gif" = 'icons/UI_Icons/Arcade/boss5.gif',
		"boss6.gif" = 'icons/UI_Icons/Arcade/boss6.gif',
		)

// /datum/asset/spritesheet/simple/achievements
// 	name ="achievements"
// 	assets = list(
// 		"default" = 'icons/UI_Icons/Achievements/default.png',
// 		"basemisc" = 'icons/UI_Icons/Achievements/basemisc.png',
// 		"baseboss" = 'icons/UI_Icons/Achievements/baseboss.png',
// 		"baseskill" = 'icons/UI_Icons/Achievements/baseskill.png',
// 		"bbgum" = 'icons/UI_Icons/Achievements/Boss/bbgum.png',
// 		"colossus" = 'icons/UI_Icons/Achievements/Boss/colossus.png',
// 		"hierophant" = 'icons/UI_Icons/Achievements/Boss/hierophant.png',
// 		"legion" = 'icons/UI_Icons/Achievements/Boss/legion.png',
// 		"miner" = 'icons/UI_Icons/Achievements/Boss/miner.png',
// 		"swarmer" = 'icons/UI_Icons/Achievements/Boss/swarmer.png',
// 		"tendril" = 'icons/UI_Icons/Achievements/Boss/tendril.png',
// 		"featofstrength" = 'icons/UI_Icons/Achievements/Misc/featofstrength.png',
// 		"helbital" = 'icons/UI_Icons/Achievements/Misc/helbital.png',
// 		"jackpot" = 'icons/UI_Icons/Achievements/Misc/jackpot.png',
// 		"meteors" = 'icons/UI_Icons/Achievements/Misc/meteors.png',
// 		"timewaste" = 'icons/UI_Icons/Achievements/Misc/timewaste.png',
// 		"upgrade" = 'icons/UI_Icons/Achievements/Misc/upgrade.png',
// 		"clownking" = 'icons/UI_Icons/Achievements/Misc/clownking.png',
// 		"clownthanks" = 'icons/UI_Icons/Achievements/Misc/clownthanks.png',
// 		"rule8" = 'icons/UI_Icons/Achievements/Misc/rule8.png',
// 		"snail" = 'icons/UI_Icons/Achievements/Misc/snail.png',
// 		"mining" = 'icons/UI_Icons/Achievements/Skills/mining.png',
// 	)

// /datum/asset/spritesheet/simple/pills
// 	name ="pills"
// 	assets = list(
// 		"pill1" = 'icons/UI_Icons/Pills/pill1.png',
// 		"pill2" = 'icons/UI_Icons/Pills/pill2.png',
// 		"pill3" = 'icons/UI_Icons/Pills/pill3.png',
// 		"pill4" = 'icons/UI_Icons/Pills/pill4.png',
// 		"pill5" = 'icons/UI_Icons/Pills/pill5.png',
// 		"pill6" = 'icons/UI_Icons/Pills/pill6.png',
// 		"pill7" = 'icons/UI_Icons/Pills/pill7.png',
// 		"pill8" = 'icons/UI_Icons/Pills/pill8.png',
// 		"pill9" = 'icons/UI_Icons/Pills/pill9.png',
// 		"pill10" = 'icons/UI_Icons/Pills/pill10.png',
// 		"pill11" = 'icons/UI_Icons/Pills/pill11.png',
// 		"pill12" = 'icons/UI_Icons/Pills/pill12.png',
// 		"pill13" = 'icons/UI_Icons/Pills/pill13.png',
// 		"pill14" = 'icons/UI_Icons/Pills/pill14.png',
// 		"pill15" = 'icons/UI_Icons/Pills/pill15.png',
// 		"pill16" = 'icons/UI_Icons/Pills/pill16.png',
// 		"pill17" = 'icons/UI_Icons/Pills/pill17.png',
// 		"pill18" = 'icons/UI_Icons/Pills/pill18.png',
// 		"pill19" = 'icons/UI_Icons/Pills/pill19.png',
// 		"pill20" = 'icons/UI_Icons/Pills/pill20.png',
// 		"pill21" = 'icons/UI_Icons/Pills/pill21.png',
// 		"pill22" = 'icons/UI_Icons/Pills/pill22.png',
// 	)

// //this exists purely to avoid meta by pre-loading all language icons.
// /datum/asset/language/register()
// 	for(var/path in typesof(/datum/language))
// 		set waitfor = FALSE
// 		var/datum/language/L = new path ()
// 		L.get_icon()

/datum/asset/spritesheet/pipes
	name = "pipes"

/datum/asset/spritesheet/pipes/register()
	for(var/each in list('icons/obj/pipe-item.dmi', 'icons/obj/pipes/disposal.dmi'))
		InsertAll("", each, global.alldirs)
	..()

//VOREStation Add
/datum/asset/spritesheet/vore
	parent_type = /datum/asset/spritesheet/vore_persistent // RS Add: Vore Sprite Sheet Persistence (Lira, September 2026)
	name = "vore"

// RS Edit: Overlay caching and DMI improvements (Lira, June 2026)
/datum/asset/spritesheet/vore/register()
	var/list/source_files = vore_fullscreen_icon_files()
	if(load_vore_cache(source_files))
		return
	for(var/vore_icon in source_files)
		if(!length(icon_states(vore_icon)))
			continue
		var/icon/downscaled = icon(vore_icon)
		downscaled.Scale(240, 240)
		InsertAllUnique("", downscaled)
	..()
	save_vore_cache()

/datum/asset/spritesheet/vore_colorized //This should be getting loaded in the TGUI vore panel but the game refuses to do so, for some reason. It only loads the vore spritesheet.
	parent_type = /datum/asset/spritesheet/vore_persistent // RS Add: Vore Sprite Sheet Persistence (Lira, September 2026)
	name = "colorizedvore"

// RS Edit: Overlay caching and DMI improvements (Lira, June 2026)
/datum/asset/spritesheet/vore_colorized/register()
	var/list/source_files = vore_fullscreen_icon_files(TRUE)
	if(load_vore_cache(source_files))
		return
	for(var/vore_icon in source_files)
		if(!length(icon_states(vore_icon)))
			continue
		var/icon/downscaledVC = icon(vore_icon)
		downscaledVC.Scale(240, 240)
		InsertAllUnique("", downscaledVC)
	..()
	save_vore_cache()


/datum/asset/spritesheet/synthesizer
	name = "synthesizer"

/datum/asset/spritesheet/synthesizer/register()
	for (var/datum/category_item/synthesizer/path as anything in subtypesof(/datum/category_item/synthesizer))
		var/icon_file
		var/icon_state
		var/icon/I
		var/atom/item = initial(path.build_path)
		icon_file = initial(item.icon)
		icon_state = initial(item.icon_state)
		I = icon(icon_file, icon_state, SOUTH)
		I.Scale(128, 128)
		Insert(initial(path.id), I)
	..()


//VOREStation Add End

// RS Add Start: Character Designer - Species and Prosthetics (Lira, August 2026)

#define CUSTOM_MARKING_ATLAS_SPRITE_SIZE 1
#define CUSTOM_MARKING_ATLAS_SPRITE_INDEX 2
#define CUSTOM_MARKING_ATLAS_SIZE_COUNT 1
#define CUSTOM_MARKING_ATLAS_SIZE_ICON 2
#define CUSTOM_MARKING_ATLAS_SIZE_STRIPPED 3
#define CUSTOM_MARKING_ATLAS_MANIFEST_REVISION 4
#define CUSTOM_MARKING_ATLAS_MAX_DIMENSION 2048
#define CUSTOM_MARKING_ATLAS_PERSISTENT_CACHE_REVISION 3
#define CUSTOM_MARKING_ATLAS_TRANSPARENCY_REVISION 1

/datum/asset/spritesheet/custom_marking_designer
	name = "custom_marking_designer"
	var/accepting_assets = TRUE
	var/finalized = FALSE
	var/assets_registered = FALSE
	var/finalization_failure_reason = null
	var/construction_failure_reason = null
	var/list/sheet_asset_names_by_size_id = list()
	var/list/sheet_dimensions_by_size_id = list()
	var/construction_state_released = FALSE
	var/finalized_frame_count = 0
	var/finalized_sheet_count = 0
	var/list/finalized_asset_names = null
	var/list/finalized_sheet_diagnostics = null
	var/list/finalized_manifest = null
	var/finalized_manifest_asset_name = null
	var/next_sprite_id = 0
	var/requested_frame_count = 0
	var/reused_frame_count = 0
	var/list/payloads_by_sprite = list()
	var/list/payloads_by_canonical_key = list()
	var/list/payloads_by_asset_id = list()
	var/list/canonical_keys_by_asset_id = list()
	var/list/family_statistics = list()
	var/list/family_by_size_id = list()
	var/list/shard_index_by_bucket = list()
	var/list/prosthetic_catalog = list()
	var/persistent_cache_enabled = TRUE
	var/persistent_cache_path_override = null
	var/persistent_cache_validation_pending = FALSE
	var/persistent_cache_validation_failed = FALSE
	var/persistent_cache_loaded = FALSE
	var/persistent_cache_write_succeeded = FALSE
	var/persistent_cache_failure_reason = null
	var/list/persistent_cache_file_records = null
	var/list/persistent_cache_used_keys = null
	var/list/transparent_icon_keys = list()
	var/list/persistent_cache_transparent_keys = null
	var/persistent_cache_transparency_dirty = FALSE

/datum/asset/spritesheet/custom_marking_designer/register()
	if(!finalized)
		return FALSE
	if(assets_registered)
		return TRUE
	if(!ensure_stripped())
		return FALSE
	for(var/size_id in sizes)
		var/list/size = sizes[size_id]
		if(!register_atlas_resource(sheet_asset_names_by_size_id[size_id], size[CUSTOM_MARKING_ATLAS_SIZE_STRIPPED]))
			return FALSE
	var/asset_name = "spritesheet_[name].css"
	var/css_path = get_construction_path(asset_name)
	fdel(css_path)
	if(!text2file(generate_css(), css_path))
		return fail_finalization("could not write stylesheet '[asset_name]'")
	var/css_resource = fcopy_rsc(css_path)
	fdel(css_path)
	if(!register_atlas_resource(asset_name, css_resource))
		return FALSE
	assets_registered = TRUE
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/ensure_stripped(sizes_to_strip = sizes)
	for(var/size_id in sizes_to_strip)
		var/list/size = sizes[size_id]
		if(size?[CUSTOM_MARKING_ATLAS_SIZE_STRIPPED] && islist(sheet_dimensions_by_size_id[size_id]))
			continue
		var/icon/source = size?[CUSTOM_MARKING_ATLAS_SIZE_ICON]
		if(!isicon(source))
			return fail_finalization("sheet '[size_id]' has no construction icon")
		var/list/states = icon_states(source)
		if(states.len != size[CUSTOM_MARKING_ATLAS_SIZE_COUNT])
			return fail_finalization("sheet '[size_id]' does not contain all of its frames ([states.len]/[size[CUSTOM_MARKING_ATLAS_SIZE_COUNT]])")
		for(var/state_index = 2 to states.len)
			var/list/sprite = sprites[states[state_index]]
			if(!islist(sprite) || sprite[CUSTOM_MARKING_ATLAS_SPRITE_SIZE] != size_id || sprite[CUSTOM_MARKING_ATLAS_SPRITE_INDEX] != state_index - 1)
				return fail_finalization("sheet '[size_id]' has incorrect frame order at [state_index]")
		var/sheet_path = get_construction_path("[name]_[size_id].png")
		if(!fcopy(source, sheet_path))
			return fail_finalization("could not write sheet '[size_id]'")
		var/error = rustg_dmi_strip_metadata(sheet_path)
		if(length(error))
			fdel(sheet_path)
			return fail_finalization("could not strip sheet '[size_id]': [error]")
		var/list/dimensions = get_png_dimensions(sheet_path)
		if(!islist(dimensions))
			fdel(sheet_path)
			return fail_finalization("could not read PNG dimensions for sheet '[size_id]'")
		var/sheet_digest = rustg_hash_file(RUSTG_HASH_MD5, sheet_path)
		var/sheet_resource = fcopy_rsc(sheet_path)
		fdel(sheet_path)
		if(!isfile(sheet_resource) || !istext(sheet_digest) || length(sheet_digest) != 32 || md5(sheet_resource) != sheet_digest)
			return fail_finalization("could not retain matching PNG resource for sheet '[size_id]'")
		var/width = dimensions["width"]
		var/height = dimensions["height"]
		if(!isnum(width) || !isnum(height) || width <= 0 || height <= 0 || width % source.Width() || height % source.Height())
			return fail_finalization("sheet '[size_id]' has invalid PNG dimensions")
		if((width / source.Width()) * (height / source.Height()) < size[CUSTOM_MARKING_ATLAS_SIZE_COUNT])
			return fail_finalization("sheet '[size_id]' does not contain all of its frames")
		size[CUSTOM_MARKING_ATLAS_SIZE_STRIPPED] = sheet_resource
		sheet_asset_names_by_size_id[size_id] = "[name]_[size_id]_[md5(sheet_resource)].png"
		sheet_dimensions_by_size_id[size_id] = list("width" = width, "height" = height)
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/get_png_dimensions(png_path)
	var/png_base64 = rustg_hash_file(RUSTG_HASH_BASE64, png_path)
	if(!istext(png_base64) || length(png_base64) < 44)
		return null
	var/base64_alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	var/list/header_bytes = list()
	for(var/offset = 1 to 29 step 4)
		var/value = 0
		for(var/index = offset to offset + 3)
			var/symbol = findtextEx(base64_alphabet, copytext(png_base64, index, index + 1)) - 1
			if(symbol < 0)
				return null
			value = (value << 6) | symbol
		header_bytes += list((value >> 16) & 255, (value >> 8) & 255, value & 255)
	var/list/png_signature = list(137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82)
	for(var/index = 1 to png_signature.len)
		if(header_bytes[index] != png_signature[index])
			return null
	var/width = 0
	var/height = 0
	for(var/index = 17 to 20)
		width = width * 256 + header_bytes[index]
		height = height * 256 + header_bytes[index + 4]
	if(width <= 0 || height <= 0)
		return null
	return list("width" = width, "height" = height)

/datum/asset/spritesheet/custom_marking_designer/proc/get_construction_path(asset_name)
	return "data/spritesheets/[world.realtime]_[rand(100000, 999999)]_[asset_name]"

/datum/asset/spritesheet/custom_marking_designer/proc/fail_finalization(reason)
	finalization_failure_reason = reason
	return FALSE

/datum/asset/spritesheet/custom_marking_designer/proc/register_atlas_resource(asset_name, resource)
	if(!SSassets || !islist(SSassets.cache))
		return fail_finalization("the asset subsystem is unavailable")
	if(!isfile(resource))
		return fail_finalization("resource '[asset_name]' is unavailable")
	var/resource_md5 = md5(resource)
	if(!istext(resource_md5) || length(resource_md5) != 32)
		return fail_finalization("resource '[asset_name]' could not be hashed")
	var/datum/asset_cache_item/cached_asset = SSassets.cache[asset_name]
	if(!istype(cached_asset) || !cached_asset.resource || cached_asset.md5 != resource_md5)
		cached_asset = register_asset(asset_name, resource)
	if(!istype(cached_asset) || !cached_asset.resource || cached_asset.md5 != resource_md5)
		return fail_finalization("resource '[asset_name]' could not be registered")
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/send(client/C)
	if(!is_ready())
		return FALSE
	return send_asset_list(C, finalized_asset_names)

/datum/asset/spritesheet/custom_marking_designer/get_url_mappings()
	. = list()
	if(!is_ready())
		return
	for(var/asset_name in finalized_asset_names)
		.[asset_name] = get_asset_url(asset_name)

/datum/asset/spritesheet/custom_marking_designer/generate_css()
	return "/* Custom Marking Designer atlas; frames are addressed by payload coordinates. */"

/datum/asset/spritesheet/custom_marking_designer/proc/has_assets()
	if(finalized)
		return finalized_frame_count > 0 && finalized_sheet_count > 0
	return islist(sprites) && sprites.len

/datum/asset/spritesheet/custom_marking_designer/proc/is_ready()
	return finalized && assets_registered && construction_state_released && !persistent_cache_validation_pending && finalized_frame_count > 0 && finalized_sheet_count > 0

/datum/asset/spritesheet/custom_marking_designer/proc/can_accept_assets()
	return accepting_assets && !finalized && !construction_failure_reason

/datum/asset/spritesheet/custom_marking_designer/proc/get_frame_count()
	return finalized ? finalized_frame_count : (islist(sprites) ? sprites.len : 0)

/datum/asset/spritesheet/custom_marking_designer/proc/get_sheet_count()
	return finalized ? finalized_sheet_count : (islist(sizes) ? sizes.len : 0)

/datum/asset/spritesheet/custom_marking_designer/proc/get_requested_frame_count()
	return requested_frame_count

/datum/asset/spritesheet/custom_marking_designer/proc/get_reused_frame_count()
	return reused_frame_count

/datum/asset/spritesheet/custom_marking_designer/proc/has_released_construction_state()
	return construction_state_released

/datum/asset/spritesheet/custom_marking_designer/proc/get_manifest()
	return is_ready() && islist(finalized_manifest) ? finalized_manifest : null

/datum/asset/spritesheet/custom_marking_designer/proc/get_manifest_asset_name()
	return is_ready() && istext(finalized_manifest_asset_name) ? finalized_manifest_asset_name : null

/datum/asset/spritesheet/custom_marking_designer/proc/get_manifest_revision()
	return is_ready() ? CUSTOM_MARKING_ATLAS_MANIFEST_REVISION : null

/datum/asset/spritesheet/custom_marking_designer/proc/set_prosthetic_catalog(list/catalog)
	if(!islist(catalog))
		return FALSE
	if(persistent_cache_validation_pending)
		var/list/cached_catalog = finalized_manifest?["prosthetics"]
		if(!islist(cached_catalog) || json_encode(cached_catalog) != json_encode(catalog))
			return set_persistent_cache_failure("the live prosthetic catalog changed", TRUE)
		return TRUE
	if(!can_accept_assets())
		return FALSE
	prosthetic_catalog = catalog
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/get_prosthetic_catalog()
	if(finalized)
		return finalized_manifest?["prosthetics"]
	return prosthetic_catalog

/datum/asset/spritesheet/custom_marking_designer/proc/get_icon_asset(canonical_key)
	if(!istext(canonical_key) || !length(canonical_key))
		return null
	var/list/payload = payloads_by_canonical_key?[canonical_key]
	if(persistent_cache_validation_pending && islist(payload))
		if(!islist(persistent_cache_used_keys))
			persistent_cache_used_keys = list()
		persistent_cache_used_keys[canonical_key] = TRUE
	return payload

/datum/asset/spritesheet/custom_marking_designer/proc/is_known_transparent_icon(canonical_key)
	if(!istext(canonical_key) || !length(canonical_key))
		return FALSE
	if(transparent_icon_keys[canonical_key])
		return TRUE
	if(persistent_cache_validation_pending && persistent_cache_transparent_keys?[canonical_key])
		transparent_icon_keys[canonical_key] = TRUE
		return TRUE
	return FALSE

/datum/asset/spritesheet/custom_marking_designer/proc/note_transparent_icon(canonical_key)
	if(!can_accept_assets() && !persistent_cache_validation_pending)
		return FALSE
	if(!istext(canonical_key) || !length(canonical_key))
		return FALSE
	transparent_icon_keys[canonical_key] = TRUE
	if(persistent_cache_validation_pending && !persistent_cache_transparent_keys?[canonical_key])
		persistent_cache_transparency_dirty = TRUE
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/load_transparent_icon_cache(list/cache_data)
	transparent_icon_keys = list()
	persistent_cache_transparent_keys = null
	persistent_cache_transparency_dirty = TRUE
	if(!islist(cache_data) || cache_data["revision"] != CUSTOM_MARKING_ATLAS_TRANSPARENCY_REVISION)
		return FALSE
	var/list/keys = cache_data["keys"]
	if(!islist(keys) || cache_data["checksum"] != md5(json_encode(keys)))
		return FALSE
	var/list/validated_keys = list()
	for(var/key in keys)
		if(!istext(key) || findtext(key, "source-v3|") != 1 || !findtext(key, "|content:") || validated_keys[key])
			return FALSE
		if(islist(payloads_by_canonical_key?["[key]|shift:0,0"]))
			return FALSE
		validated_keys[key] = TRUE
	persistent_cache_transparent_keys = validated_keys
	persistent_cache_transparency_dirty = FALSE
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/build_transparent_icon_cache()
	var/list/keys = list()
	for(var/key in transparent_icon_keys)
		keys += key
	return list("revision" = CUSTOM_MARKING_ATLAS_TRANSPARENCY_REVISION, "keys" = keys, "checksum" = md5(json_encode(keys)))

/datum/asset/spritesheet/custom_marking_designer/proc/needs_persistent_cache_write()
	return persistent_cache_enabled && (!persistent_cache_loaded || persistent_cache_transparency_dirty)

/datum/asset/spritesheet/custom_marking_designer/proc/is_valid_family(family)
	var/static/list/allowed_families = list("anatomy", "markings", "hair", "accessories", "species-gallery", "gear")
	return istext(family) && (family in allowed_families)

/datum/asset/spritesheet/custom_marking_designer/proc/get_or_create_family_statistics(family)
	if(!is_valid_family(family))
		return null
	var/list/statistics = family_statistics[family]
	if(!islist(statistics))
		statistics = list(
			"requested" = 0,
			"reused" = 0,
			"frames" = 0,
			"sheets" = list()
		)
		family_statistics[family] = statistics
	return statistics

/datum/asset/spritesheet/custom_marking_designer/proc/note_icon_asset_request(canonical_key, family = null)
	if(!is_valid_family(family))
		stack_trace("Custom Marking Designer canonical asset request rejected invalid family '[family]'.")
		return null
	var/list/payload = get_icon_asset(canonical_key)
	if(!islist(payload))
		return null
	if(persistent_cache_validation_pending)
		return payload
	requested_frame_count++
	reused_frame_count++
	var/list/statistics = get_or_create_family_statistics(family)
	if(!islist(statistics))
		return null
	statistics["requested"] = (statistics["requested"] || 0) + 1
	statistics["reused"] = (statistics["reused"] || 0) + 1
	return payload

/datum/asset/spritesheet/custom_marking_designer/proc/insert_family_frame(sprite_name, icon/source, family)
	if(!can_accept_assets())
		return FALSE
	if(!istext(sprite_name) || !length(sprite_name) || !isicon(source))
		return FALSE
	if(!is_valid_family(family))
		stack_trace("Custom Marking Designer canonical frame insertion rejected invalid family '[family]'.")
		return FALSE
	var/icon/frame_icon = icon(source)
	if(!isicon(frame_icon) || !length(icon_states(frame_icon)))
		return FALSE
	var/frame_width = max(1, frame_icon.Width())
	var/frame_height = max(1, frame_icon.Height())
	if(frame_width > CUSTOM_MARKING_ATLAS_MAX_DIMENSION || frame_height > CUSTOM_MARKING_ATLAS_MAX_DIMENSION)
		return FALSE
	var/max_columns = max(1, round(CUSTOM_MARKING_ATLAS_MAX_DIMENSION / frame_width))
	var/max_rows = max(1, round(CUSTOM_MARKING_ATLAS_MAX_DIMENSION / frame_height))
	var/shard_capacity = max(1, max_columns * max_rows)
	var/bucket_id = "[family]|[frame_width]x[frame_height]"
	var/shard_index = shard_index_by_bucket[bucket_id] || 1
	var/size_id = "[family]_[shard_index]_[frame_width]x[frame_height]"
	var/list/size = sizes[size_id]
	if(islist(size) && (size[CUSTOM_MARKING_ATLAS_SIZE_COUNT] || 0) >= shard_capacity)
		shard_index++
		shard_index_by_bucket[bucket_id] = shard_index
		size_id = "[family]_[shard_index]_[frame_width]x[frame_height]"
		size = sizes[size_id]
	if(islist(size))
		var/position = size[CUSTOM_MARKING_ATLAS_SIZE_COUNT]
		var/icon/sheet = size[CUSTOM_MARKING_ATLAS_SIZE_ICON]
		try
			if(!insert_sheet_frame(sheet, frame_icon, sprite_name))
				return fail_construction("could not insert frame '[sprite_name]' into sheet '[size_id]' at [position]")
		catch(var/exception/e)
			return fail_construction("could not insert frame '[sprite_name]' into sheet '[size_id]' at [position]: [e]")
		size[CUSTOM_MARKING_ATLAS_SIZE_COUNT] = position + 1
		size[CUSTOM_MARKING_ATLAS_SIZE_STRIPPED] = null
		sprites[sprite_name] = list(size_id, position)
	else
		shard_index_by_bucket[bucket_id] = shard_index
		sizes[size_id] = list(1, frame_icon, null)
		sprites[sprite_name] = list(size_id, 0)
		family_by_size_id[size_id] = family
	return islist(sprites[sprite_name])

/datum/asset/spritesheet/custom_marking_designer/proc/insert_sheet_frame(icon/sheet, icon/frame_icon, sprite_name)
	sheet.Insert(frame_icon, icon_state = sprite_name)
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/fail_construction(reason)
	if(!construction_failure_reason)
		construction_failure_reason = reason
	accepting_assets = FALSE
	return fail_finalization(construction_failure_reason)

/datum/asset/spritesheet/custom_marking_designer/proc/get_sheet_diagnostic_summary()
	if(!islist(finalized_sheet_diagnostics) || !finalized_sheet_diagnostics.len)
		return "none"
	var/list/summary = list()
	for(var/asset_name in finalized_sheet_diagnostics)
		var/list/diagnostic = finalized_sheet_diagnostics[asset_name]
		if(!islist(diagnostic))
			continue
		var/frame_count = diagnostic["frames"] || 0
		var/width = diagnostic["width"] || 0
		var/height = diagnostic["height"] || 0
		var/family = diagnostic["family"]
		summary += "[asset_name] ([family]): [frame_count] frames, [width]x[height]"
	return summary.len ? summary.Join("; ") : "none"

/datum/asset/spritesheet/custom_marking_designer/proc/registered_assets_available()
	if(!SSassets || !islist(SSassets.cache))
		return FALSE
	if(!islist(finalized_asset_names) || finalized_asset_names.len != finalized_sheet_count + 2)
		return FALSE
	for(var/asset_name in finalized_asset_names)
		var/datum/asset_cache_item/cached_asset = SSassets.cache[asset_name]
		if(!istype(cached_asset) || !cached_asset.resource)
			return FALSE
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/set_persistent_cache_failure(reason, validation_failure = FALSE)
	persistent_cache_failure_reason = istext(reason) && length(reason) ? reason : "unspecified persistent cache failure"
	if(validation_failure || persistent_cache_validation_pending)
		persistent_cache_validation_failed = TRUE
	return FALSE

/datum/asset/spritesheet/custom_marking_designer/proc/get_persistent_cache_path()
	if(istext(persistent_cache_path_override) && length(persistent_cache_path_override))
		return persistent_cache_path_override
	return "data/spritesheets/[name]_persistent_cache_v[CUSTOM_MARKING_ATLAS_PERSISTENT_CACHE_REVISION].json"

/datum/asset/spritesheet/custom_marking_designer/proc/get_persistent_cache_failure_reason()
	return persistent_cache_failure_reason

/datum/asset/spritesheet/custom_marking_designer/proc/is_persistent_cache_validation_pending()
	return persistent_cache_validation_pending

/datum/asset/spritesheet/custom_marking_designer/proc/was_loaded_from_persistent_cache()
	return persistent_cache_loaded

/datum/asset/spritesheet/custom_marking_designer/proc/was_persistent_cache_written()
	return persistent_cache_write_succeeded

/datum/asset/spritesheet/custom_marking_designer/proc/get_persistent_cache_artifact_paths()
	var/list/paths = list(get_persistent_cache_path())
	if(islist(persistent_cache_file_records))
		for(var/asset_name in persistent_cache_file_records)
			var/list/file_record = persistent_cache_file_records[asset_name]
			var/cache_path = file_record?["path"]
			if(istext(cache_path) && length(cache_path) && !(cache_path in paths))
				paths += cache_path
	return paths

/datum/asset/spritesheet/custom_marking_designer/proc/load_persistent_cache_for_validation()
	persistent_cache_failure_reason = null
	persistent_cache_validation_failed = FALSE
	persistent_cache_loaded = FALSE
	if(!persistent_cache_enabled)
		return set_persistent_cache_failure("persistent caching is disabled")
	if(finalized || has_assets())
		return set_persistent_cache_failure("the atlas already contains construction state")
	var/cache_metadata_path = get_persistent_cache_path()
	if(!fexists(cache_metadata_path))
		return set_persistent_cache_failure("no persisted cache exists")
	var/cache_text
	var/list/cache_data
	try
		cache_text = file2text(cache_metadata_path)
		cache_data = json_decode(cache_text)
	catch(var/exception/e)
		return set_persistent_cache_failure("cache metadata could not be decoded: [e]")
	if(!islist(cache_data))
		return set_persistent_cache_failure("cache metadata was not a JSON object")
	if(cache_data["cache_revision"] != CUSTOM_MARKING_ATLAS_PERSISTENT_CACHE_REVISION)
		return set_persistent_cache_failure("cache schema revision changed")
	if(cache_data["manifest_revision"] != CUSTOM_MARKING_ATLAS_MANIFEST_REVISION)
		return set_persistent_cache_failure("client manifest revision changed")
	var/cache_atlas_name = cache_data["atlas_name"]
	if(cache_atlas_name != name)
		return set_persistent_cache_failure("cache belongs to atlas '[cache_atlas_name]' instead of '[name]'")
	var/cache_byond_version = cache_data["byond_version"]
	var/cache_byond_build = cache_data["byond_build"]
	if(cache_byond_version != world.byond_version || cache_byond_build != world.byond_build)
		return set_persistent_cache_failure("BYOND changed from [cache_byond_version].[cache_byond_build] to [world.byond_version].[world.byond_build]")
	var/cache_frame_count = cache_data["frame_count"]
	var/cache_sheet_count = cache_data["sheet_count"]
	var/list/cache_asset_names = cache_data["asset_names"]
	var/list/cache_file_records = cache_data["files"]
	var/list/cache_manifest = cache_data["manifest"]
	var/cache_manifest_asset_name = cache_data["manifest_asset_name"]
	var/list/cache_canonical_asset_ids = cache_data["canonical_asset_ids"]
	var/list/cache_manifest_assets = cache_manifest?["assets"]
	if(!isnum(cache_frame_count) || cache_frame_count <= 0 || !isnum(cache_sheet_count) || cache_sheet_count <= 0)
		return set_persistent_cache_failure("cache recorded invalid frame or sheet counts")
	if(!islist(cache_asset_names) || cache_asset_names.len != cache_sheet_count + 2)
		return set_persistent_cache_failure("cache asset-name count did not match its sheet count")
	if(!islist(cache_file_records) || cache_file_records.len != cache_asset_names.len)
		return set_persistent_cache_failure("cache file records were incomplete")
	if(!islist(cache_manifest) || cache_manifest["revision"] != CUSTOM_MARKING_ATLAS_MANIFEST_REVISION || !islist(cache_manifest_assets) || !islist(cache_manifest["prosthetics"]))
		return set_persistent_cache_failure("cache client manifest was invalid")
	if(!istext(cache_manifest_asset_name) || !(cache_manifest_asset_name in cache_asset_names))
		return set_persistent_cache_failure("cache manifest resource was absent from the asset list")
	if(!islist(cache_canonical_asset_ids) || cache_canonical_asset_ids.len != cache_frame_count || cache_manifest_assets.len != cache_frame_count)
		return set_persistent_cache_failure("cache canonical registry did not match its frame count")
	for(var/asset_name in cache_asset_names)
		var/list/file_record = cache_file_records[asset_name]
		var/cache_path = file_record?["path"]
		var/cache_md5 = file_record?["md5"]
		if(!istext(cache_path) || !length(cache_path) || !istext(cache_md5) || length(cache_md5) != 32)
			return set_persistent_cache_failure("cache file record for '[asset_name]' was invalid")
		if(!fexists(cache_path))
			return set_persistent_cache_failure("cache resource '[asset_name]' was missing")
		var/current_md5 = rustg_hash_file(RUSTG_HASH_MD5, cache_path)
		if(lowertext(current_md5) != lowertext(cache_md5))
			return set_persistent_cache_failure("cache resource '[asset_name]' failed its checksum")
	var/list/cache_payloads_by_key = list()
	for(var/canonical_key in cache_canonical_asset_ids)
		var/asset_id = cache_canonical_asset_ids[canonical_key]
		var/list/payload = cache_manifest_assets[asset_id]
		if(!istext(asset_id) || !length(asset_id) || !islist(payload) || payload["token"] != asset_id)
			return set_persistent_cache_failure("cache canonical registry contained a missing asset")
		var/atlas_asset_name = payload["atlas"]
		if(!istext(atlas_asset_name) || !(atlas_asset_name in cache_asset_names))
			return set_persistent_cache_failure("cache canonical asset '[asset_id]' referenced a missing sheet")
		cache_payloads_by_key[canonical_key] = payload
	accepting_assets = FALSE
	finalized = TRUE
	assets_registered = FALSE
	construction_state_released = TRUE
	finalized_frame_count = cache_frame_count
	finalized_sheet_count = cache_sheet_count
	finalized_asset_names = cache_asset_names
	finalized_sheet_diagnostics = cache_data["sheet_diagnostics"]
	finalized_manifest = cache_manifest
	finalized_manifest_asset_name = cache_manifest_asset_name
	requested_frame_count = cache_data["requested_frame_count"] || cache_frame_count
	reused_frame_count = cache_data["reused_frame_count"] || 0
	payloads_by_canonical_key = cache_payloads_by_key
	payloads_by_sprite = null
	payloads_by_asset_id = null
	canonical_keys_by_asset_id = null
	var/list/cache_families = cache_manifest["families"]
	family_statistics = islist(cache_families) ? cache_families : list()
	family_by_size_id = null
	shard_index_by_bucket = null
	sprites = null
	sizes = null
	persistent_cache_file_records = cache_file_records
	persistent_cache_used_keys = list()
	persistent_cache_validation_pending = TRUE
	load_transparent_icon_cache(cache_data["transparent_icons"])
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/complete_persistent_cache_validation()
	if(!persistent_cache_validation_pending)
		return FALSE
	if(!custom_marking_static_source_digest_complete)
		return set_persistent_cache_failure("one or more static source resources could not be hashed", TRUE)
	if(persistent_cache_validation_failed)
		return FALSE
	if(!islist(persistent_cache_used_keys) || !islist(payloads_by_canonical_key) || persistent_cache_used_keys.len != payloads_by_canonical_key.len)
		return set_persistent_cache_failure("the live canonical key set changed", TRUE)
	for(var/canonical_key in payloads_by_canonical_key)
		if(!persistent_cache_used_keys[canonical_key])
			return set_persistent_cache_failure("the live catalog no longer requested cached asset [md5(canonical_key)]", TRUE)
	if(!SSassets || !islist(SSassets.cache) || !islist(persistent_cache_file_records))
		return set_persistent_cache_failure("the asset subsystem was unavailable", TRUE)
	for(var/asset_name in finalized_asset_names)
		var/list/file_record = persistent_cache_file_records[asset_name]
		var/cache_path = file_record?["path"]
		var/cache_md5 = file_record?["md5"]
		var/datum/asset_cache_item/existing_asset = SSassets.cache[asset_name]
		if(istype(existing_asset))
			if(lowertext(existing_asset.md5) != lowertext(cache_md5))
				return set_persistent_cache_failure("asset cache already contained different bytes for '[asset_name]'", TRUE)
			continue
		var/cache_resource = file(cache_path)
		var/datum/asset_cache_item/registered_asset = register_asset(asset_name, cache_resource)
		if(!istype(registered_asset) || !registered_asset.resource || lowertext(registered_asset.md5) != lowertext(cache_md5))
			return set_persistent_cache_failure("cache resource '[asset_name]' could not be registered", TRUE)
	assets_registered = TRUE
	persistent_cache_validation_pending = FALSE
	persistent_cache_loaded = registered_assets_available()
	if(!persistent_cache_loaded || !is_ready())
		return set_persistent_cache_failure("registered cache did not become client-ready", TRUE)
	if(transparent_icon_keys.len != LAZYLEN(persistent_cache_transparent_keys))
		persistent_cache_transparency_dirty = TRUE
	persistent_cache_transparent_keys = null
	persistent_cache_used_keys = null
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/reset_after_persistent_cache_miss()
	accepting_assets = TRUE
	finalized = FALSE
	assets_registered = FALSE
	finalization_failure_reason = null
	construction_failure_reason = null
	sheet_asset_names_by_size_id = list()
	sheet_dimensions_by_size_id = list()
	construction_state_released = FALSE
	finalized_frame_count = 0
	finalized_sheet_count = 0
	finalized_asset_names = null
	finalized_sheet_diagnostics = null
	finalized_manifest = null
	finalized_manifest_asset_name = null
	next_sprite_id = 0
	requested_frame_count = 0
	reused_frame_count = 0
	payloads_by_sprite = list()
	payloads_by_canonical_key = list()
	payloads_by_asset_id = list()
	canonical_keys_by_asset_id = list()
	family_statistics = list()
	family_by_size_id = list()
	shard_index_by_bucket = list()
	prosthetic_catalog = list()
	sprites = list()
	sizes = list()
	persistent_cache_validation_pending = FALSE
	persistent_cache_validation_failed = FALSE
	persistent_cache_loaded = FALSE
	persistent_cache_write_succeeded = FALSE
	persistent_cache_file_records = null
	persistent_cache_used_keys = null
	transparent_icon_keys = list()
	persistent_cache_transparent_keys = null
	persistent_cache_transparency_dirty = FALSE
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/persist_finalized_cache()
	persistent_cache_write_succeeded = FALSE
	if(!needs_persistent_cache_write())
		return FALSE
	if(!is_ready() || !registered_assets_available())
		return set_persistent_cache_failure("only a client-ready atlas can be persisted")
	if(!custom_marking_static_source_digest_complete)
		return set_persistent_cache_failure("static source hashing was incomplete")
	var/list/canonical_asset_ids = list()
	for(var/canonical_key in payloads_by_canonical_key)
		var/list/payload = payloads_by_canonical_key[canonical_key]
		var/asset_id = payload?["token"]
		if(!istext(asset_id) || !length(asset_id))
			return set_persistent_cache_failure("canonical asset [md5(canonical_key)] had no stable id")
		canonical_asset_ids[canonical_key] = asset_id
	if(canonical_asset_ids.len != finalized_frame_count)
		return set_persistent_cache_failure("canonical registry did not match the finalized frame count")
	var/list/file_records = list()
	for(var/asset_name in finalized_asset_names)
		var/datum/asset_cache_item/cached_asset = SSassets.cache[asset_name]
		if(!istype(cached_asset) || !cached_asset.resource || !istext(cached_asset.md5) || length(cached_asset.md5) != 32)
			return set_persistent_cache_failure("registered resource '[asset_name]' was unavailable for persistence")
		var/extension = copytext(asset_name, findlasttext(asset_name, "."))
		var/cache_path = "data/spritesheets/[name]_persistent_v[CUSTOM_MARKING_ATLAS_PERSISTENT_CACHE_REVISION]_[cached_asset.md5][extension]"
		var/cache_is_current = fexists(cache_path) && lowertext(rustg_hash_file(RUSTG_HASH_MD5, cache_path)) == lowertext(cached_asset.md5)
		if(!cache_is_current)
			if(fexists(cache_path))
				fdel(cache_path)
			if(!fcopy(cached_asset.resource, cache_path))
				return set_persistent_cache_failure("registered resource '[asset_name]' could not be copied to disk")
			if(lowertext(rustg_hash_file(RUSTG_HASH_MD5, cache_path)) != lowertext(cached_asset.md5))
				return set_persistent_cache_failure("persisted resource '[asset_name]' failed its checksum")
		file_records[asset_name] = list(
			"path" = cache_path,
			"md5" = cached_asset.md5
		)
	var/list/cache_data = list(
		"cache_revision" = CUSTOM_MARKING_ATLAS_PERSISTENT_CACHE_REVISION,
		"manifest_revision" = CUSTOM_MARKING_ATLAS_MANIFEST_REVISION,
		"atlas_name" = name,
		"byond_version" = world.byond_version,
		"byond_build" = world.byond_build,
		"frame_count" = finalized_frame_count,
		"sheet_count" = finalized_sheet_count,
		"requested_frame_count" = requested_frame_count,
		"reused_frame_count" = reused_frame_count,
		"asset_names" = finalized_asset_names,
		"sheet_diagnostics" = finalized_sheet_diagnostics,
		"manifest" = finalized_manifest,
		"manifest_asset_name" = finalized_manifest_asset_name,
		"canonical_asset_ids" = canonical_asset_ids,
		"transparent_icons" = build_transparent_icon_cache(),
		"files" = file_records
	)
	var/cache_json
	try
		cache_json = json_encode(cache_data)
	catch(var/exception/e)
		return set_persistent_cache_failure("cache metadata could not be encoded: [e]")
	if(!istext(cache_json) || !length(cache_json))
		return set_persistent_cache_failure("cache metadata encoded to an empty value")
	var/cache_metadata_path = get_persistent_cache_path()
	var/cache_metadata_temp_path = "[cache_metadata_path].[world.realtime].[rand(1000, 9999)].tmp"
	if(fexists(cache_metadata_temp_path))
		fdel(cache_metadata_temp_path)
	rustg_file_write(cache_json, cache_metadata_temp_path)
	if(!fexists(cache_metadata_temp_path))
		return set_persistent_cache_failure("temporary cache metadata could not be written")
	if(fexists(cache_metadata_path))
		fdel(cache_metadata_path)
	if(!fcopy(cache_metadata_temp_path, cache_metadata_path))
		fdel(cache_metadata_temp_path)
		return set_persistent_cache_failure("cache metadata could not be committed")
	fdel(cache_metadata_temp_path)
	if(!fexists(cache_metadata_path))
		return set_persistent_cache_failure("committed cache metadata was missing")
	persistent_cache_file_records = file_records
	persistent_cache_failure_reason = null
	persistent_cache_write_succeeded = TRUE
	persistent_cache_transparency_dirty = FALSE
	return TRUE

/datum/asset/spritesheet/custom_marking_designer/proc/add_icon_asset(icon/source, token, shift_x = 0, shift_y = 0, canonical_key = null, family = null)
	if(!isicon(source))
		return null
	if(!is_valid_family(family))
		stack_trace("Custom Marking Designer canonical asset insertion rejected invalid family '[family]'.")
		return null
	if(persistent_cache_validation_pending)
		var/list/cached_payload = note_icon_asset_request(canonical_key, family)
		if(islist(cached_payload))
			if(cached_payload["width"] != source.Width() || cached_payload["height"] != source.Height() || cached_payload["shift_x"] != shift_x || cached_payload["shift_y"] != shift_y)
				set_persistent_cache_failure("canonical asset [md5(canonical_key)] changed dimensions or shifts", TRUE)
				return null
			return cached_payload
		set_persistent_cache_failure("the live catalog requested uncached asset [md5(canonical_key)]", TRUE)
		return null
	if(!can_accept_assets())
		return null
	if(!istext(canonical_key) || !length(canonical_key))
		canonical_key = "occurrence-v1|[name]|[next_sprite_id + 1]|[token]"
	var/list/existing_payload = get_icon_asset(canonical_key)
	if(islist(existing_payload))
		if(existing_payload["width"] != source.Width() || existing_payload["height"] != source.Height() || existing_payload["shift_x"] != shift_x || existing_payload["shift_y"] != shift_y)
			stack_trace("Custom Marking Designer canonical key [canonical_key] was reused with incompatible dimensions or shifts.")
			return null
		return note_icon_asset_request(canonical_key, family)
	var/canonical_digest = md5(canonical_key)
	var/asset_id = "cmd-v[CUSTOM_MARKING_ATLAS_MANIFEST_REVISION]-[canonical_digest]"
	var/existing_key = canonical_keys_by_asset_id[asset_id]
	if(istext(existing_key) && existing_key != canonical_key)
		stack_trace("Custom Marking Designer canonical asset id collision between [existing_key] and [canonical_key].")
		return null
	next_sprite_id++
	requested_frame_count++
	var/list/request_statistics = get_or_create_family_statistics(family)
	if(!islist(request_statistics))
		return null
	request_statistics["requested"] = (request_statistics["requested"] || 0) + 1
	var/sprite_name = canonical_digest
	if(!insert_family_frame(sprite_name, source, family))
		fail_construction(construction_failure_reason || "could not construct canonical frame '[sprite_name]' in family '[family]'")
		if(GLOB.custom_marking_static_atlas_building)
			throw EXCEPTION(construction_failure_reason)
		return null
	var/list/payload = list(
		"token" = asset_id,
		"width" = source.Width(),
		"height" = source.Height(),
		"shift_x" = shift_x,
		"shift_y" = shift_y,
		"canonical" = TRUE,
		"family" = family
	)
	payloads_by_sprite[sprite_name] = payload
	payloads_by_canonical_key[canonical_key] = payload
	payloads_by_asset_id[asset_id] = payload
	canonical_keys_by_asset_id[asset_id] = canonical_key
	request_statistics["frames"] = (request_statistics["frames"] || 0) + 1
	return payload

/datum/asset/spritesheet/custom_marking_designer/proc/build_finalized_manifest()
	var/list/assets = list()
	for(var/asset_id in payloads_by_asset_id)
		var/list/payload = payloads_by_asset_id[asset_id]
		if(islist(payload))
			assets[asset_id] = payload
	var/list/families = list()
	for(var/family in family_statistics)
		if(!is_valid_family(family))
			stack_trace("Custom Marking Designer canonical manifest rejected invalid family '[family]'.")
			return null
		var/list/statistics = family_statistics[family]
		if(islist(statistics))
			families[family] = statistics.Copy()
	return list(
		"revision" = CUSTOM_MARKING_ATLAS_MANIFEST_REVISION,
		"assets" = assets,
		"families" = families,
		"prosthetics" = islist(prosthetic_catalog) ? prosthetic_catalog : list()
	)

/datum/asset/spritesheet/custom_marking_designer/proc/register_finalized_manifest_asset()
	if(!islist(finalized_manifest))
		return null
	var/manifest_json = json_encode(finalized_manifest)
	if(!istext(manifest_json) || !length(manifest_json))
		return null
	var/manifest_digest = md5(manifest_json)
	if(!istext(manifest_digest) || !length(manifest_digest))
		return null
	var/asset_name = "[name]_manifest_v[CUSTOM_MARKING_ATLAS_MANIFEST_REVISION]_[manifest_digest].json"
	var/manifest_path = get_construction_path(asset_name)
	fdel(manifest_path)
	if(!text2file(manifest_json, manifest_path))
		return null
	var/manifest_resource = fcopy_rsc(manifest_path)
	fdel(manifest_path)
	if(!isfile(manifest_resource))
		return null
	if(!register_atlas_resource(asset_name, manifest_resource))
		return null
	finalized_manifest_asset_name = asset_name
	return asset_name

/datum/asset/spritesheet/custom_marking_designer/proc/finalize()
	if(is_ready())
		return TRUE
	if(construction_failure_reason)
		return fail_finalization(construction_failure_reason)
	if(persistent_cache_validation_pending || construction_state_released)
		return FALSE
	finalization_failure_reason = null
	assets_registered = FALSE
	accepting_assets = FALSE
	if(!has_assets())
		return FALSE
	finalized_frame_count = sprites.len
	finalized_sheet_count = sizes.len
	finalized = TRUE
	if(!register())
		return FALSE
	var/list/pending_asset_names = list("spritesheet_[name].css")
	var/list/pending_sheet_diagnostics = list()
	var/diagnostic_frame_total = 0
	for(var/size_id in sizes)
		var/list/size = sizes[size_id]
		var/list/dimensions = sheet_dimensions_by_size_id[size_id]
		if(!islist(size) || !isfile(size[CUSTOM_MARKING_ATLAS_SIZE_STRIPPED]) || !islist(dimensions))
			stack_trace("Custom Marking Designer atlas could not retain diagnostics for sheet [size_id].")
			return FALSE
		var/asset_name = sheet_asset_names_by_size_id[size_id]
		var/sheet_frames = size[CUSTOM_MARKING_ATLAS_SIZE_COUNT] || 0
		var/family = family_by_size_id[size_id]
		if(!is_valid_family(family))
			stack_trace("Custom Marking Designer atlas sheet [size_id] has invalid family '[family]'.")
			return FALSE
		diagnostic_frame_total += sheet_frames
		pending_asset_names += asset_name
		pending_sheet_diagnostics[asset_name] = list(
			"frames" = sheet_frames,
			"width" = dimensions["width"],
			"height" = dimensions["height"],
			"family" = family
		)
		var/list/statistics = get_or_create_family_statistics(family)
		if(!islist(statistics))
			return FALSE
		var/list/family_sheets = statistics["sheets"]
		if(!islist(family_sheets))
			family_sheets = list()
			statistics["sheets"] = family_sheets
		family_sheets |= asset_name
	if(pending_sheet_diagnostics.len != finalized_sheet_count || diagnostic_frame_total != finalized_frame_count)
		stack_trace("Custom Marking Designer atlas diagnostics do not match finalized construction state ([diagnostic_frame_total]/[finalized_frame_count] frames, [pending_sheet_diagnostics.len]/[finalized_sheet_count] sheets).")
		return FALSE
	var/coordinates_assigned = 0
	for(var/sprite_name in payloads_by_sprite)
		var/list/payload = payloads_by_sprite[sprite_name]
		var/list/sprite = sprites?[sprite_name]
		if(!islist(payload) || !islist(sprite))
			stack_trace("Custom Marking Designer atlas could not assign coordinates for [sprite_name].")
			return FALSE
		var/size_id = sprite[CUSTOM_MARKING_ATLAS_SPRITE_SIZE]
		var/index = sprite[CUSTOM_MARKING_ATLAS_SPRITE_INDEX]
		var/list/size = sizes?[size_id]
		var/icon/cell_icon = size?[CUSTOM_MARKING_ATLAS_SIZE_ICON]
		var/list/dimensions = sheet_dimensions_by_size_id[size_id]
		if(!isicon(cell_icon) || !islist(dimensions))
			stack_trace("Custom Marking Designer atlas could not resolve sheet [size_id] for [sprite_name].")
			return FALSE
		var/per_line = max(1, round(dimensions["width"] / cell_icon.Width()))
		payload["atlas"] = sheet_asset_names_by_size_id[size_id]
		payload["atlas_x"] = (index % per_line) * cell_icon.Width()
		payload["atlas_y"] = round(index / per_line) * cell_icon.Height()
		coordinates_assigned++
	if(coordinates_assigned != finalized_frame_count)
		stack_trace("Custom Marking Designer atlas assigned [coordinates_assigned] coordinates for [finalized_frame_count] frames.")
		return FALSE
	finalized_sheet_diagnostics = pending_sheet_diagnostics
	finalized_manifest = build_finalized_manifest()
	var/manifest_asset_name = register_finalized_manifest_asset()
	if(!istext(manifest_asset_name) || !length(manifest_asset_name))
		stack_trace("Custom Marking Designer atlas could not register its finalized manifest asset.")
		return FALSE
	finalized_asset_names = list(manifest_asset_name)
	finalized_asset_names += pending_asset_names
	if(!registered_assets_available())
		stack_trace("Custom Marking Designer atlas cannot release construction state because one or more registered resources are unavailable.")
		return FALSE
	payloads_by_sprite = null
	sprites = null
	sizes = null
	sheet_dimensions_by_size_id = null
	sheet_asset_names_by_size_id = null
	payloads_by_asset_id = null
	canonical_keys_by_asset_id = null
	family_by_size_id = null
	shard_index_by_bucket = null
	prosthetic_catalog = null
	next_sprite_id = 0
	construction_state_released = TRUE
	return TRUE

#undef CUSTOM_MARKING_ATLAS_SPRITE_SIZE
#undef CUSTOM_MARKING_ATLAS_SPRITE_INDEX
#undef CUSTOM_MARKING_ATLAS_SIZE_COUNT
#undef CUSTOM_MARKING_ATLAS_SIZE_ICON
#undef CUSTOM_MARKING_ATLAS_SIZE_STRIPPED
#undef CUSTOM_MARKING_ATLAS_MANIFEST_REVISION
#undef CUSTOM_MARKING_ATLAS_MAX_DIMENSION
#undef CUSTOM_MARKING_ATLAS_PERSISTENT_CACHE_REVISION
#undef CUSTOM_MARKING_ATLAS_TRANSPARENCY_REVISION

// RS Add End

// // Representative icons for each research design
// /datum/asset/spritesheet/research_designs
// 	name = "design"

// /datum/asset/spritesheet/research_designs/register()
// 	for (var/path in subtypesof(/datum/design))
// 		var/datum/design/D = path

// 		var/icon_file
// 		var/icon_state
// 		var/icon/I

// 		if(initial(D.research_icon) && initial(D.research_icon_state)) //If the design has an icon replacement skip the rest
// 			icon_file = initial(D.research_icon)
// 			icon_state = initial(D.research_icon_state)
// 			if(!(icon_state in icon_states(icon_file)))
// 				warning("design [D] with icon '[icon_file]' missing state '[icon_state]'")
// 				continue
// 			I = icon(icon_file, icon_state, SOUTH)

// 		else
// 			// construct the icon and slap it into the resource cache
// 			var/atom/item = initial(D.build_path)
// 			if (!ispath(item, /atom))
// 				// biogenerator outputs to beakers by default
// 				if (initial(D.build_type) & BIOGENERATOR)
// 					item = /obj/item/reagent_containers/glass/beaker/large
// 				else
// 					continue  // shouldn't happen, but just in case

// 			// circuit boards become their resulting machines or computers
// 			if (ispath(item, /obj/item/circuitboard))
// 				var/obj/item/circuitboard/C = item
// 				var/machine = initial(C.build_path)
// 				if (machine)
// 					item = machine

// 			icon_file = initial(item.icon)
// 			icon_state = initial(item.icon_state)

// 			if(!(icon_state in icon_states(icon_file)))
// 				warning("design [D] with icon '[icon_file]' missing state '[icon_state]'")
// 				continue
// 			I = icon(icon_file, icon_state, SOUTH)

// 			// computers (and snowflakes) get their screen and keyboard sprites
// 			if (ispath(item, /obj/machinery/computer) || ispath(item, /obj/machinery/power/solar_control))
// 				var/obj/machinery/computer/C = item
// 				var/screen = initial(C.icon_screen)
// 				var/keyboard = initial(C.icon_keyboard)
// 				var/all_states = icon_states(icon_file)
// 				if (screen && (screen in all_states))
// 					I.Blend(icon(icon_file, screen, SOUTH), ICON_OVERLAY)
// 				if (keyboard && (keyboard in all_states))
// 					I.Blend(icon(icon_file, keyboard, SOUTH), ICON_OVERLAY)

// 		Insert(initial(D.id), I)
// 	return ..()

/datum/asset/spritesheet/vending
	name = "vending"

/datum/asset/spritesheet/vending/register()
	populate_vending_products()
	for(var/atom/item as anything in GLOB.vending_products)
		if(!ispath(item, /atom))
			continue

		var/icon_file = initial(item.icon)
		var/icon_state = initial(item.icon_state)

		// I really don't like the fact that I have to do this, but what the hell else *can* I do to make all of these
		// random special items work?
		if(ispath(item, /obj/item/weapon/reagent_containers/food/drinks/glass2) && !ispath(item, /obj/item/weapon/reagent_containers/food/drinks/glass2/fitnessflask))
			var/obj/item/weapon/reagent_containers/food/drinks/glass2/G = item
			icon_state = initial(G.base_icon)
		if(ispath(item, /obj/item/weapon/reagent_containers/hypospray/autoinjector))
			icon_state += "0"

		var/icon/I

		var/icon_states_list = icon_states(icon_file)
		if(icon_state in icon_states_list)
			I = icon(icon_file, icon_state, SOUTH)
			var/c = initial(item.color)
			if(!isnull(c) && c != "#FFFFFF")
				I.Blend(c, ICON_MULTIPLY)
		else
			var/icon_states_string
			for(var/an_icon_state in icon_states_list)
				if(!icon_states_string)
					icon_states_string = "[json_encode(an_icon_state)](\ref[an_icon_state])"
				else
					icon_states_string += ", [json_encode(an_icon_state)](\ref[an_icon_state])"
			stack_trace("[item] does not have a valid icon state, icon=[icon_file], icon_state=[json_encode(icon_state)](\ref[icon_state]), icon_states=[icon_states_string]")
			I = icon('icons/turf/floors.dmi', "", SOUTH)

		var/imgid = replacetext(replacetext("[item]", "/obj/item/", ""), "/", "-")

		Insert(imgid, I)
	return ..()

// this is cursed but necessary or else vending product icons can be missing
// basically, if there's any vending machines that aren't already mapped in, our register() will not know
// that they exist, and therefore can't generate the entries in the spritesheet for them
// and since assets are unique and can't be reloaded later, we have to make sure that GLOB.vending_products
// is populated with every single type of vending machine
// As this is only done at runtime, we have to create all the vending machines in existence and force them
// to register their products when this asset initializes.
/datum/asset/spritesheet/vending/proc/populate_vending_products()
	SSatoms.map_loader_begin()
	for(var/path in subtypesof(/obj/machinery/vending))
		var/obj/machinery/vending/x = new path(null)
		// force an inventory build; with map_loader_begin active, init isn't called
		x.build_inventory()
		qdel(x)
	SSatoms.map_loader_stop()

// /datum/asset/simple/genetics
// 	assets = list(
// 		"dna_discovered.gif"	= 'html/dna_discovered.gif',
// 		"dna_undiscovered.gif"	= 'html/dna_undiscovered.gif',
// 		"dna_extra.gif" 		= 'html/dna_extra.gif'
// 	)

// /datum/asset/simple/orbit
// 	assets = list(
// 		"ghost.png"	= 'html/ghost.png'
// 	)

// /datum/asset/simple/vv
// 	assets = list(
// 		"view_variables.css" = 'html/admin/view_variables.css'
// 	)

// /datum/asset/spritesheet/sheetmaterials
// 	name = "sheetmaterials"

// /datum/asset/spritesheet/sheetmaterials/register()
// 	InsertAll("", 'icons/obj/stack_objects.dmi')

// 	// Special case to handle Bluespace Crystals
// 	Insert("polycrystal", 'icons/obj/telescience.dmi', "polycrystal")
// 	..()

//Pill sprites for UIs
/datum/asset/chem_master
	var/assets = list()

/datum/asset/chem_master/register()
	for(var/i = 1 to 24)
		assets["pill[i].png"] = icon('icons/obj/chemical.dmi', "pill[i]")

	for(var/i = 1 to 4)
		assets["bottle-[i].png"] = icon('icons/obj/chemical.dmi', "bottle-[i]")

	for(var/asset_name in assets)
		register_asset(asset_name, assets[asset_name])

/datum/asset/chem_master/send(client)
	send_asset_list(client, assets) // RS Edit: Asset Preload Logging (Lira, December 2026)

//Cloning pod sprites for UIs
/datum/asset/cloning
	var/assets = list()

/datum/asset/cloning/register()
	assets["pod_idle.gif"] = icon('icons/obj/cloning.dmi', "pod_idle")
	assets["pod_cloning.gif"] = icon('icons/obj/cloning.dmi', "pod_cloning")
	assets["pod_mess.gif"] = icon('icons/obj/cloning.dmi', "pod_mess")
	for(var/asset_name in assets)
		register_asset(asset_name, assets[asset_name])

/datum/asset/cloning/send(client)
	send_asset_list(client, assets) // RS Edit: Asset Preload Logging (Lira, December 2026)

// VOREStation Add
/datum/asset/cloning/resleeving
/datum/asset/cloning/resleeving/register()
	// This intentionally does not call the parent. Duplicate assets are not allowed.
	assets["sleeve_empty.gif"] = icon('icons/obj/machines/implantchair.dmi', "implantchair")
	assets["sleeve_occupied.gif"] = icon('icons/obj/machines/implantchair.dmi', "implantchair_on")
	assets["synthprinter.gif"] = icon('icons/obj/machines/synthpod.dmi', "pod_0")
	assets["synthprinter_working.gif"] = icon('icons/obj/machines/synthpod.dmi', "pod_1")
	for(var/asset_name in assets)
		register_asset(asset_name, assets[asset_name])
// VOREStation Add End

/datum/asset/spritesheet/sheetmaterials
	name = "sheetmaterials"

/datum/asset/spritesheet/sheetmaterials/register()
	InsertAll("", 'icons/obj/stacks.dmi')
	..()

// Nanomaps
/datum/asset/simple/nanomaps
	// It REALLY doesnt matter too much if these arent up to date
	// They are relatively big
	assets = list(
		// VOREStation Edit: We don't need Southern Cross
		// "southern_cross_nanomap_z1.png"		= 'icons/_nanomaps/southern_cross_nanomap_z1.png',
		// "southern_cross_nanomap_z10.png"	= 'icons/_nanomaps/southern_cross_nanomap_z10.png',
		// "southern_cross_nanomap_z2.png"		= 'icons/_nanomaps/southern_cross_nanomap_z2.png',
		// "southern_cross_nanomap_z3.png"		= 'icons/_nanomaps/southern_cross_nanomap_z3.png',
		// "southern_cross_nanomap_z5.png"		= 'icons/_nanomaps/southern_cross_nanomap_z5.png',
		// "southern_cross_nanomap_z6.png"		= 'icons/_nanomaps/southern_cross_nanomap_z6.png',
		"tether_nanomap_z1.png"				= 'icons/_nanomaps/tether_nanomap_z1.png',
		"tether_nanomap_z2.png"				= 'icons/_nanomaps/tether_nanomap_z2.png',
		"tether_nanomap_z3.png"				= 'icons/_nanomaps/tether_nanomap_z3.png',
		"tether_nanomap_z4.png"				= 'icons/_nanomaps/tether_nanomap_z4.png',
		"tether_nanomap_z5.png"				= 'icons/_nanomaps/tether_nanomap_z5.png',
		"tether_nanomap_z6.png"				= 'icons/_nanomaps/tether_nanomap_z6.png',
		"tether_nanomap_z7.png"				= 'icons/_nanomaps/tether_nanomap_z7.png',
		"tether_nanomap_z8.png"				= 'icons/_nanomaps/tether_nanomap_z8.png',
		"tether_nanomap_z9.png"				= 'icons/_nanomaps/tether_nanomap_z9.png',
		"tether_nanomap_z10.png"			= 'icons/_nanomaps/tether_nanomap_z10.png',
		"tether_nanomap_z13.png"			= 'icons/_nanomaps/tether_nanomap_z13.png',
		"tether_nanomap_z14.png"			= 'icons/_nanomaps/tether_nanomap_z14.png',
		"stellardelight_nanomap_z1.png"		= 'icons/_nanomaps/sd_deck1.png',
		"stellardelight_nanomap_z2.png"		= 'icons/_nanomaps/sd_deck2.png',
		"stellardelight_nanomap_z3.png"		= 'icons/_nanomaps/sd_deck3.png',
		"groundbase_nanomap_z1.png"			= 'icons/_nanomaps/gb1.png',
		"groundbase_nanomap_z2.png"			= 'icons/_nanomaps/gb2.png',
		"groundbase_nanomap_z3.png"			= 'icons/_nanomaps/gb3.png',
		"groundbase_nanomap_z4.png"			= 'icons/_nanomaps/gbnorth.png',
		"groundbase_nanomap_z5.png"			= 'icons/_nanomaps/gbsouth.png',
		"groundbase_nanomap_z6.png"			= 'icons/_nanomaps/gbeast.png',
		"groundbase_nanomap_z7.png"			= 'icons/_nanomaps/gbwest.png',
		"groundbase_nanomap_z10.png"		= 'icons/_nanomaps/gbmining.png',


		// VOREStation Edit End
	)
