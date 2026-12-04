/**
 * Stuff having to do with inter-round persistence.
 */

// Minds represent IC characters.
// Therefore it is the MIND we actually want to track here to find out
// what "character" a mob is.
// However right now minds don't keep track of what save file & slot they came from.
// So that is what we need to add!  Whenever a mind is initialized from a save file slot,
// we record that so we can save it back when persisting!

///////////////////////////////////////////////////////////////////////////
// Updated by Lira for Rogue Star December 2026: Departures Optimization //
///////////////////////////////////////////////////////////////////////////

/datum/mind
	var/loaded_from_ckey = null
	var/loaded_from_slot = null

// Handle people leaving due to round ending.
/hook/roundend/proc/persist_locations()
	for(var/mob/Player in human_mob_list)
		if(!Player.mind || isnewplayer(Player) || Player.cryo_despawning) // RS Edit: Departures Optimization (Lira, December 2026)
			continue // No mind we can do nothing, new players we care not for
		else if(Player.stat == DEAD)
			if(istype(Player,/mob/observer/dead))
				var/mob/observer/dead/O = Player
				if(O.started_as_observer)
					continue // They are just a pure observer, ignore
			// Died and were not cloned - Respawn at centcomm
			persist_interround_data(Player, using_map.spawnpoint_died)
		else
			var/turf/playerTurf = get_turf(Player)
			if(isAdminLevel(playerTurf.z))
				// Evac'd - Next round they arrive on the shuttle.
				persist_interround_data(Player, using_map.spawnpoint_left)
			else
				// Stayed on station, go to dorms
				persist_interround_data(Player, using_map.spawnpoint_stayed)
	return 1

/**
 * Prep for save: returns a preferences object if we're ready and allowed to save this mob.
 */
// RS Edit: Departures Optimization (Lira, December 2026)
/proc/prep_for_persist(var/mob/persister)
	if(!istype(persister))
		stack_trace("Persist (P4P): Given non-mob [persister].")
		return

	// Find out of this mob is a proper mob!
	if (persister.mind && persister.mind.loaded_from_ckey)
		// Okay this mob has a real loaded-from-savefile mind in it!
		var/datum/preferences/prefs = preferences_datums[persister.mind.loaded_from_ckey]
		if(!prefs)
			warning("Persist (P4P): [persister.mind] was loaded from ckey [persister.mind.loaded_from_ckey] but no prefs datum found.")
			return

		// Okay, lets do a few checks to see if we should really save tho!
		var/slot = persister.mind.loaded_from_slot
		if(!prefs.path || !fexists(prefs.path) || !isnum(slot) || slot != round(slot) || slot < 1 || slot > config.character_slots)
			warning("Persist (P4P): [persister.mind] was loaded from slot [persister.mind.loaded_from_slot] but loading prefs failed.")
			return // Failed to load character

		return prefs

/**
 * Called when mob despawns early (via cryopod)!
 */
/hook/despawn/proc/persist_despawned_mob(var/mob/occupant, var/obj/machinery/cryopod/pod)
	ASSERT(istype(pod))
	ASSERT(ispath(pod.spawnpoint_type, /datum/spawnpoint))
	persist_interround_data(occupant, pod.spawnpoint_type)
	return 1

// RS Edit: Departures Optimization (Lira, December 2026)
/proc/persist_interround_data(var/mob/occupant, var/datum/spawnpoint/new_spawn_point_type)
	if(!istype(occupant))
		stack_trace("Persist (PID): Given non-mob [occupant].")
		return

	var/datum/preferences/prefs = prep_for_persist(occupant)
	if(!prefs)
		return

	var/slot = occupant.mind.loaded_from_slot
	var/slot_dir = "character[slot]"
	var/savefile/S = new(prefs.path)
	S.cd = "/"
	var/list/entries = S.dir.Copy()
	if(!(slot_dir in entries))
		return
	var/saved_name
	S["/[slot_dir]/real_name"] >> saved_name
	// For now as a safety measure we will only save if the name matches.
	if(!saved_name || saved_name != occupant.real_name)
		log_debug("Persist (P4P): Skipping [occupant] because ORIG:[occupant.real_name] != CURR:[saved_name].")
		return

	//This one doesn't rely on persistence prefs
	if(ishuman(occupant) && occupant.stat != DEAD)
		persist_nif_data(occupant)	//RS ADD

	var/settings
	S["/[slot_dir]/persistence_settings"] >> settings
	settings = prefs.sanitize_persistence_settings(settings)
	if(!settings)
		return // Persistence disabled by preference settings

	// Okay we can start saving the data
	var/datum/preferences/active_prefs
	if(prefs.default_slot == slot && prefs.real_name == saved_name)
		active_prefs = prefs
	if(new_spawn_point_type && (settings & PERSIST_SPAWN))
		var/spawnpoint = initial(new_spawn_point_type.display_name)
		S["/[slot_dir]/spawnpoint"] << spawnpoint
		if(active_prefs)
			active_prefs.spawnpoint = spawnpoint
	if(!ishuman(occupant) || occupant.stat == DEAD)
		return
	var/mob/living/carbon/human/H = occupant
	if(settings & PERSIST_ORGANS)
		var/list/organs
		var/list/models
		S["/[slot_dir]/organ_data"] >> organs
		S["/[slot_dir]/rlimb_data"] >> models
		if(!islist(organs))
			organs = list()
		if(!islist(models))
			models = list()
		update_persistent_organs(H, organs, models)
		S["/[slot_dir]/organ_data"] << organs
		S["/[slot_dir]/rlimb_data"] << models
		if(active_prefs)
			LAZYINITLIST(active_prefs.organ_data)
			LAZYINITLIST(active_prefs.rlimb_data)
			apply_organs_to_prefs(H, active_prefs)
	if(settings & PERSIST_MARKINGS)
		var/list/saved_markings
		S["/[slot_dir]/body_markings"] >> saved_markings
		var/list/custom_style_origins = list()
		var/list/worn = H.get_prioritised_markings(custom_style_origins)
		S["/[slot_dir]/body_markings"] << merge_persistent_markings(body_markings_for_save(saved_markings), worn, custom_style_origins)
		if(active_prefs)
			var/datum/custom_marking/mark = active_prefs.get_primary_custom_marking()
			var/datum/sprite_accessory/marking/custom/style = mark ? GLOB.custom_marking_styles[mark.id] : null
			active_prefs.body_markings = merge_persistent_markings(active_prefs.body_markings, worn, custom_style_origins, style?.saved_style_names)
	if(settings & PERSIST_WEIGHT)
		resolve_excess_nutrition(H)
		S["/[slot_dir]/weight_vr"] << H.weight
		if(active_prefs)
			active_prefs.weight_vr = H.weight
	if(settings & PERSIST_SIZE)
		S["/[slot_dir]/size_multiplier"] << H.size_multiplier
		if(active_prefs)
			active_prefs.size_multiplier = H.size_multiplier

// RS Add: Departures Optimization (Lira, December 2026)
/proc/merge_persistent_markings(list/saved, list/worn, list/custom_style_origins, list/active_style_origins)
	var/list/matched = list()
	var/list/unmatched = list()
	for(var/saved_key in saved)
		if(!istext(saved_key) || !findtext(saved_key, " (Custom "))
			continue
		var/worn_key = find_worn_custom_marking(saved_key, active_style_origins?[saved_key], worn, custom_style_origins)
		if(worn_key && !(worn_key in matched))
			matched[worn_key] = saved_key
		else
			unmatched += saved_key

	var/list/result = list()
	for(var/key in worn)
		var/saved_key = matched[key]
		if(saved_key)
			result[saved_key] = merge_custom_marking_limbs(saved[saved_key], worn[key])
		else if(!(key in custom_style_origins) && !findtext(key, " (Custom "))
			result[key] = worn[key]

	for(var/key in unmatched)
		var/saved_index = saved.Find(key)
		var/insert_at = 0
		for(var/i in 1 to saved.len)
			var/neighbor = result.Find(saved[i])
			if(!neighbor)
				continue
			if(i > saved_index)
				insert_at = insert_at || neighbor
				break
			insert_at = neighbor + 1
		result.Insert(insert_at || min(saved_index, result.len + 1), key)
		result[key] = saved[key]
	return result

// RS Add: Departures Optimization (Lira, December 2026)
/proc/find_worn_custom_marking(saved_key, active_origin, list/worn, list/custom_style_origins)
	if(saved_key in worn)
		return saved_key
	if(active_origin && (active_origin in worn))
		return active_origin
	var/match
	for(var/key in custom_style_origins)
		var/origin = custom_style_origins[key]
		if(origin != saved_key && origin != active_origin)
			continue
		if(match)
			return null
		match = key
	return match

// RS Add: Departures Optimization (Lira, December 2026)
/proc/merge_custom_marking_limbs(list/saved, list/worn)
	var/list/result = islist(saved) ? saved.Copy() : list()
	for(var/part in worn)
		var/list/observed = worn[part]
		if(!islist(observed))
			continue
		var/list/details = result[part]
		details = islist(details) ? details.Copy() : list()
		if(!isnull(observed["on"]))
			details["on"] = observed["on"]
		if(istext(observed["color"]))
			details["color"] = observed["color"]
		result[part] = details
	return result

// Saves mob's current coloration state to prefs
// This basically needs to be the reverse of /datum/category_item/player_setup_item/general/body/copy_to_mob() ~Leshana
/proc/apply_coloration_to_prefs(var/mob/living/carbon/human/character, var/datum/preferences/prefs)
	if(!istype(character)) return
	prefs.r_eyes	= character.r_eyes
	prefs.g_eyes	= character.g_eyes
	prefs.b_eyes	= character.b_eyes
	prefs.h_style	= character.h_style
	prefs.r_hair	= character.r_hair
	prefs.g_hair	= character.g_hair
	prefs.b_hair	= character.b_hair
	prefs.f_style	= character.f_style
	prefs.r_facial	= character.r_facial
	prefs.g_facial	= character.g_facial
	prefs.b_facial	= character.b_facial
	prefs.r_skin	= character.r_skin
	prefs.g_skin	= character.g_skin
	prefs.b_skin	= character.b_skin
	prefs.s_tone	= character.s_tone
	prefs.h_style	= character.h_style
	prefs.f_style	= character.f_style
	prefs.b_type	= character.b_type

// Saves mob's current custom species, ears, tail, wings and digitigrade legs state to prefs //RS EDIT
// This basically needs to be the reverse of /datum/category_item/player_setup_item/vore/ears/copy_to_mob() ~Leshana
/proc/apply_ears_to_prefs(var/mob/living/carbon/human/character, var/datum/preferences/prefs) // RS EDIT START (Two ports: Part of VS PR #16109 '(fix: BodyDesigner ears, tail and wings option)' & (Port of VS PR#16513 'Adds a second ear slot.'))
	if(character.ear_style) prefs.ear_style = character.ear_style.name
	if(character.tail_style) prefs.tail_style = character.tail_style.name
	if(character.wing_style) prefs.wing_style = character.wing_style.name
	prefs.r_ears			= character.r_ears
	prefs.g_ears			= character.g_ears
	prefs.b_ears			= character.b_ears
	prefs.r_ears2			= character.r_ears2
	prefs.g_ears2			= character.g_ears2
	prefs.b_ears2			= character.b_ears2
	prefs.r_ears3			= character.r_ears3
	prefs.g_ears3			= character.g_ears3
	prefs.b_ears3			= character.b_ears3

	// secondary ears // RS EDIT START (Port of VS PR#16513 'Adds a second ear slot.')
	prefs.ear_secondary_style = character.ear_secondary_style?.name
	prefs.ear_secondary_colors = character.ear_secondary_colors // RS EDIT END (Port of VS PR#16513 'Adds a second ear slot.')

	prefs.r_tail			= character.r_tail
	prefs.b_tail			= character.b_tail
	prefs.g_tail			= character.g_tail
	prefs.r_tail2			= character.r_tail2
	prefs.b_tail2			= character.b_tail2
	prefs.g_tail2			= character.g_tail2
	prefs.r_tail3			= character.r_tail3
	prefs.b_tail3			= character.b_tail3
	prefs.g_tail3			= character.g_tail3
	prefs.r_wing			= character.r_wing
	prefs.b_wing			= character.b_wing
	prefs.g_wing			= character.g_wing
	prefs.r_wing2			= character.r_wing2
	prefs.b_wing2			= character.b_wing2
	prefs.g_wing2			= character.g_wing2
	prefs.r_wing3			= character.r_wing3
	prefs.b_wing3			= character.b_wing3
	prefs.g_wing3			= character.g_wing3
	prefs.custom_species	= character.custom_species
	prefs.digitigrade		= character.digitigrade

// Saves mob's current organ state to prefs.
// This basically needs to be the reverse of /datum/category_item/player_setup_item/general/body/copy_to_mob() ~Leshana
// RS Edit: Departures Optimization (Lira, December 2026)
/proc/apply_organs_to_prefs(var/mob/living/carbon/human/character, var/datum/preferences/prefs)
	update_persistent_organs(character, prefs.organ_data, prefs.rlimb_data)

// RS Edit: Departures Optimization (Lira, December 2026)
/proc/update_persistent_organs(mob/living/carbon/human/character, list/organ_data, list/rlimb_data)
	if(!istype(character) || !character.species) return
	// Checkify the limbs!
	for(var/name in character.species.has_limbs)
		var/obj/item/organ/external/O = character.organs_by_name[name]
		if(!O)
			organ_data[name] = "amputated"
		else if(O.robotic >= ORGAN_ROBOT)
			organ_data[name] = "cyborg"
			if(O.model)
				rlimb_data[name] = O.model
			else
				rlimb_data.Remove(name) // Missing rlimb_data entry means default model
		else
			organ_data.Remove(name) // Misisng organ_data entry means normal

	// Internal organs also
	for(var/name in character.species.has_organ)
		var/obj/item/organ/I = character.internal_organs_by_name[name]
		if(I)
			if(istype(I, /obj/item/organ/internal/mmi_holder/robot))
				organ_data[name] = "digital" // Need a better way to detect this special type
			else if(I.robotic == ORGAN_ASSISTED)
				organ_data[name] = "assisted"
			else if(I.robotic >= ORGAN_ROBOT)
				organ_data[name] = "mechanical"
			else
				organ_data.Remove(name) // Missing organ_data entry means normal

// Saves mob's current body markings state to prefs.
// This basically needs to be the reverse of /datum/category_item/player_setup_item/general/body/copy_to_mob() ~Leshana
/proc/apply_markings_to_prefs(var/mob/living/carbon/human/character, var/datum/preferences/prefs)
	if(!istype(character)) return
	prefs.body_markings = character.get_prioritised_markings() // Overwrite with new list!

/**
* Resolve any surplus/deficit in nutrition's effet on weight all at once.
* Normally this would slowly apply during the round; once we get to the end
* we need to apply it all at once.
*/
/proc/resolve_excess_nutrition(var/mob/living/carbon/C)
	if(C.stat == DEAD)
		return // You don't metabolize if dead
	if(!C.metabolism || !C.species || !C.species.hunger_factor)
		return // You don't metabolize if you have no metabolism or your species doesn't eat!
	// Each Life() tick, you gain/lose weight proportional to your metabolism, and lose species.hunger_factor nutrition
	var/weight_per_nutrition = C.metabolism / C.species.hunger_factor

	if(C.nutrition > MIN_NUTRITION_TO_GAIN && C.weight < MAX_MOB_WEIGHT && C.weight_gain)
		// Weight Gain!
		var/gain = (C.nutrition - MIN_NUTRITION_TO_GAIN) * weight_per_nutrition * C.weight_gain/100
		C.weight = min(MAX_MOB_WEIGHT, C.weight + gain)
	else if(C.nutrition <= MAX_NUTRITION_TO_LOSE && C.weight > MIN_MOB_WEIGHT && C.weight_loss)
		// Weight Loss!
		var/loss = (MAX_NUTRITION_TO_LOSE - C.nutrition) * weight_per_nutrition * C.weight_loss/100
		C.weight = max(MIN_MOB_WEIGHT, C.weight - loss)

/**
* Persist any NIF data that needs to be persisted. It's stored in a list to make it more malleable
* towards future shenanigans such as upgradable NIFs or different types or things of that nature,
* without invoking the need for a bunch of different save file variables.
*/
/*	//RS EDIT - Rewritten and added to item_storage.dm
/proc/persist_nif_data(var/mob/living/carbon/human/H,var/datum/preferences/prefs)
	if(!istype(H))
		stack_trace("Persist (NIF): Given a nonhuman: [H]")
		return

	if(!prefs)
		prefs = prep_for_persist(H)

	if(!prefs)
		warning("Persist (NIF): [H] has no prefs datum, skipping")
		return

	var/obj/item/device/nif/nif = H.nif

	//If they have one, and if it's not installing without an owner, because
	//Someone who joins and immediately leaves again (wrong job choice, maybe)
	//should keep it even though it was probably doing the quick-calibrate, and their
	//owner will have been pre-set during the constructor.
	if(nif && !(nif.stat == NIF_INSTALLING && !nif.owner))
		prefs.nif_path = nif.type
		prefs.nif_durability = nif.durability
		prefs.nif_savedata = nif.save_data.Copy()
	else
		prefs.nif_path = null
		prefs.nif_durability = null
		prefs.nif_savedata = null

	var/datum/category_group/player_setup_category/vore_cat = prefs.player_setup.categories_by_name["VORE"]
	var/datum/category_item/player_setup_item/vore/nif/nif_prefs = vore_cat.items_by_name["NIF Data"]

	var/savefile/S = new /savefile(prefs.path)
	if(!S) warning("Persist (NIF): Couldn't load NIF save savefile? [prefs.real_name]")
	S.cd = "/character[prefs.default_slot]"
	nif_prefs.save_character(S)
*/
