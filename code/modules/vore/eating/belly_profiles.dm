// RS FILE
// Bellies can be stored as named profile files
// Characters without a mapping keep using their legacy character file
#define PROFILE_MENU_MAP		"Map a profile to this character"
#define PROFILE_MENU_SAVEAS	    "Save current bellies as a new profile"
#define PROFILE_MENU_MIGRATE	"Migrate this character's vore file to a profile"
#define PROFILE_MENU_UNMAP	    "Stop using a profile"
#define PROFILE_MENU_DELETE	    "Delete a profile"
#define VORE_PROFILE_NAME_MAX	32

/datum/vore_look/proc/manage_belly_profiles(mob/user)
	if(!host?.client?.prefs_vr)
		return FALSE
	var/datum/vore_preferences/P = host.client.prefs_vr
	var/current = sanitize_vore_profile_name(host.client.prefs.get_vore_profile())
	var/choice = tgui_input_list(user, "Mapped profile: [current ? "[current]" : "none"].", "Belly Profiles", list(PROFILE_MENU_MAP, PROFILE_MENU_SAVEAS, PROFILE_MENU_MIGRATE, PROFILE_MENU_UNMAP, PROFILE_MENU_DELETE))
	if(!choice)
		return FALSE
	switch(choice)
		if(PROFILE_MENU_MAP)
			return map_belly_profile(user, P)
		if(PROFILE_MENU_SAVEAS)
			return write_belly_profile(user, P, capture_current = TRUE)
		if(PROFILE_MENU_MIGRATE)
			return migrate_belly_profile(user, P)
		if(PROFILE_MENU_UNMAP)
			return unmap_belly_profile(user, P)
		if(PROFILE_MENU_DELETE)
			return delete_belly_profile(user, P)
	return FALSE

/datum/vore_look/proc/reload_belly_prefs_after_profile_change(mob/user, datum/vore_preferences/P)
	if(!P.load_vore())
		tgui_alert_async(user, "ERROR: Couldn't load bellies after changing profiles!", "Error")
		return FALSE
	if(!host.copy_from_prefs_vr())
		tgui_alert_async(user, "ERROR: Couldn't apply bellies after changing profiles!", "Error")
		return FALSE
	unsaved_changes = FALSE
	SStgui.update_uis(src)
	return TRUE

/datum/vore_look/proc/confirm_profile_discard(mob/user)
	if(!unsaved_changes)
		return TRUE
	return tgui_alert(user, "You have unsaved belly changes. Changing profiles will reload your bellies and discard them. Continue?", "Unsaved changes", list("Continue", "Cancel")) == "Continue"

/datum/vore_look/proc/map_belly_profile(mob/user, datum/vore_preferences/P)
	var/list/profiles = P.list_vore_profiles()
	if(!profiles.len)
		tgui_alert_async(user, "You don't have any belly profiles yet. Create one with '[PROFILE_MENU_SAVEAS]' first.", "Belly Profiles")
		return FALSE
	var/pick = tgui_input_list(user, "Which profile should [host.client.prefs.real_name] (slot [host.client.prefs.default_slot]) use?", "Belly Profiles", profiles)
	if(!pick)
		return FALSE
	if(!confirm_profile_discard(user))
		return FALSE
	if(!P.set_vore_profile(pick))
		return FALSE
	if(!reload_belly_prefs_after_profile_change(user, P))
		return FALSE
	to_chat(user, "<span class='notice'>This character now uses the belly profile '[pick]'.</span>")
	return TRUE

/datum/vore_look/proc/unmap_belly_profile(mob/user, datum/vore_preferences/P)
	var/current = sanitize_vore_profile_name(host.client.prefs.get_vore_profile())
	if(!current)
		to_chat(user, "<span class='notice'>This character isn't mapped to any belly profile.</span>")
		return FALSE
	if(!confirm_profile_discard(user))
		return FALSE
	if(!P.set_vore_profile(""))
		return FALSE
	if(!reload_belly_prefs_after_profile_change(user, P))
		return FALSE
	to_chat(user, "<span class='notice'>This character will use its own vore file again. The profile '[current]' still exists if you want to use it later.</span>")
	return TRUE

// Save bellies into a named profile. If capture_current is TRUE, the current bellies are read first
/datum/vore_look/proc/write_belly_profile(mob/user, datum/vore_preferences/P, capture_current = FALSE)
	var/profile_name = P.prompt_vore_profile_name()
	if(!profile_name)
		return FALSE
	if(capture_current && !host.copy_to_prefs_vr())
		tgui_alert_async(user, "ERROR: Couldn't read your current vore settings!", "Error")
		return FALSE
	if(!P.save_vore_profile(profile_name))
		tgui_alert_async(user, "ERROR: Profile '[profile_name]' failed to save!", "Error")
		return FALSE
	var/map = tgui_alert(user, "Profile '[profile_name]' saved. Map this character to it now?", "Map profile?", list("Yes", "No"))
	if(map == "Yes")
		if(!P.set_vore_profile(profile_name))
			return FALSE
		if(!reload_belly_prefs_after_profile_change(user, P))
			return FALSE
	to_chat(user, "<span class='notice'>Belly profile '[profile_name]' saved.</span>")
	SStgui.update_uis(src)
	return TRUE

/datum/vore_look/proc/migrate_belly_profile(mob/user, datum/vore_preferences/P)
	var/current = sanitize_vore_profile_name(host.client.prefs.get_vore_profile())
	if(current)
		to_chat(user, "<span class='notice'>This character is already mapped to the profile '[current]'. Use '[PROFILE_MENU_SAVEAS]' to make more profiles from it.</span>")
		return FALSE
	if(!P.load_vore())
		tgui_alert_async(user, "ERROR: Couldn't load this character's vore file to migrate it!", "Error")
		return FALSE
	return write_belly_profile(user, P, capture_current = FALSE)

/datum/vore_look/proc/delete_belly_profile(mob/user, datum/vore_preferences/P)
	var/list/profiles = P.list_vore_profiles()
	if(!profiles.len)
		tgui_alert_async(user, "You don't have any belly profiles yet.", "Belly Profiles")
		return FALSE
	var/pick = tgui_input_list(user, "Which profile do you want to delete?", "Belly Profiles", profiles)
	if(!pick)
		return FALSE
	var/profile_file = P.profile_file_path(pick)
	if(!profile_file || !fexists(profile_file))
		tgui_alert_async(user, "The profile '[pick]' could not be found!", "Error!")
		return FALSE
	if(tgui_alert(user, "Delete the profile '[pick]'? This cannot be undone.", "Delete profile?", list("Delete", "Cancel")) != "Delete")
		return FALSE
	var/confirm = tgui_input_text(user, "Type the profile's name to confirm deletion:", "Delete Belly Profile", max_length = VORE_PROFILE_NAME_MAX)
	if(lowertext(sanitize_vore_profile_name(confirm)) != lowertext(pick))
		to_chat(user, "<span class='warning'>That didn't match the profile's name. Deletion cancelled.</span>")
		return FALSE
	var/was_current = sanitize_vore_profile_name(host.client.prefs.get_vore_profile()) == pick
	if(was_current && !confirm_profile_discard(user))
		return FALSE
	if(!fdel(profile_file))
		tgui_alert_async(user, "ERROR: The profile '[pick]' could not be deleted!", "Error")
		return FALSE
	// Clear any slot mappings pointing at the deleted profile so they don't dangle
	var/cleared = host.client.prefs.clear_vore_profile_mapping(pick)
	if(cleared)
		if(P.vore_profile == pick)
			P.vore_profile = null
		to_chat(user, "<span class='notice'>[cleared] character slot[cleared == 1 ? "" : "s"] no longer use[cleared == 1 ? "s" : ""] the deleted profile and will fall back to their own vore files.</span>")
		// If the current slot was one of them, reload its bellies from its own file
		if(was_current && !reload_belly_prefs_after_profile_change(user, P))
			return FALSE
	to_chat(user, "<span class='notice'>Belly profile '[pick]' deleted.</span>")
	SStgui.update_uis(src)
	return TRUE
