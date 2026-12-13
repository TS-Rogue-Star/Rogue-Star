/////////////////////////////////////////////////////////////////////////////
// Updated by Lira for Rogue Star October 2026: PvE Targeting Optimization //
/////////////////////////////////////////////////////////////////////////////

// Used for assigning a target for attacking.

/datum/ai_holder
	var/hostile = FALSE						// Do we try to hurt others?
	var/retaliate = FALSE					// Attacks whatever struck it first. Mobs will still attack back if this is false but hostile is true.
	var/mauling = FALSE						// Attacks unconscious mobs
	var/unconscious_vore = FALSE			//VOREStation Add - allows a mob to go for unconcious targets IF their vore prefs align
	var/handle_corpse = FALSE				// Allows AI to acknowledge corpses (e.g. nurse spiders)
	var/vore_hostile = FALSE				// The same as hostile, but with vore pref checks
	var/micro_hunt = FALSE					// Will target mobs at or under the micro_hunt_size size, requires vore_hostile to be true
	var/micro_hunt_size = 0.25
	var/belly_attack = TRUE					//Mobs attack if they are in a belly!
	var/incorporeal_attack = FALSE			//RS ADD - if false, the mob will not attempt to target mobs while it is incorporeal

	var/atom/movable/target = null			// The thing (mob or object) we're trying to kill.
	var/atom/movable/preferred_target = null// If set, and if given the chance, we will always prefer to target this over other options.
	var/turf/target_last_seen_turf = null 	// Where the mob last observed the target being, used if the target disappears but the mob wants to keep fighting.

	// RS Add Start: PvE Targeting Optimization (Lira, October 2026)
	var/tmp/datum/ai_target_view/target_view
	var/tmp/active_target_searches = 0
	// RS Add End

	var/vision_range = 7					// How far the targeting system will look for things to kill. Note that values higher than 7 are 'offscreen' and might be unsporting.
	var/respect_alpha = TRUE				// If true, mobs with a sufficently low alpha will be treated as invisible.
	var/alpha_vision_threshold = FAKE_INVIS_ALPHA_THRESHOLD	// Targets with an alpha less or equal to this will be considered invisible. Requires above var to be true.

	var/lose_target_time = 0				// world.time when a target was lost.
	var/lose_target_timeout = 5 SECONDS		// How long until a mob 'times out' and stops trying to find the mob that disappeared.

	var/list/attackers = list()				// List of strings of names of people who attacked us before in our life.
											// This uses strings and not refs to allow for disguises, and to avoid needing to use weakrefs.
	var/destructive = FALSE					// Will target 'neutral' structures/objects and not just 'hostile' ones.

	var/forgive_resting = TRUE				//VOREStation add - If TRUE on a RETALIATE mob, then mob will drop target if it becomes hostile to you but hasn't taken damage
	var/grab_hostile = TRUE
	var/blood_time = 0						//RS ADD - hunting mobs will only care about blood that is newer than this.
	var/last_target_sighting = 0			//RS ADD - The last time a mob saw its target
	var/last_attacked_time = 0				//RS ADD - The last time a mob was attacked
	var/OWV_hostile = TRUE					//RS ADD - If the AI will target OWV

// A lot of this is based off of /TG/'s AI code.

// Step 1, find out what we can see.
/datum/ai_holder/proc/list_targets()
	. = ohearers(vision_range, holder)
	. -= dview_mob // Not the dview mob!

	var/static/hostile_machines = typecacheof(list(/obj/machinery/porta_turret, /obj/mecha, /obj/structure/blob, /obj/overworld_vehicle))	//RS ADD

	for(var/HM in typecache_filter_list(range(vision_range, holder), hostile_machines))
		if(can_see(holder, HM, vision_range))
			if(istype(HM, /obj/overworld_vehicle))	//RS ADD START
				if(!OWV_hostile)
					continue	//RS ADD END
			. += HM
	if(holder.hunter)	//RS ADD START
		if(holder.nutrition < 1500)
			switch(holder.food_pref)
				if(OMNIVORE,CARNIVORE,HERBIVORE)
					for(var/obj/item/weapon/reagent_containers/food/snacks/S in view(world.view,get_turf(holder)))
						switch(holder.food_pref)
							if(OMNIVORE)
								if(istype(S,/obj/item/weapon/reagent_containers/food/snacks))
									. += S
							if(CARNIVORE)
								if(istype(S,/obj/item/weapon/reagent_containers/food/snacks/meat))
									. += S
							if(HERBIVORE)
								if(istype(S,/obj/item/weapon/reagent_containers/food/snacks/grown))
									. += S
				if(ROBOVORE)
					for(var/obj/item/weapon/ore/O in view(world.view,get_turf(holder)))
						. += O
	//RS ADD END

// RS Edit: PvE Targeting Optimization (Lira, October 2026)
/datum/ai_holder/proc/find_target(var/list/possible_targets, var/has_targets_list = FALSE)
	active_target_searches++
	target_view = null
	try
		. = find_target_internal(possible_targets, has_targets_list)
	catch(var/exception/error)
		finish_target_search()
		throw error
	finish_target_search()

// Step 2, filter down possible targets to things we actually care about.
// RS Edit: PvE Targeting Optimization (Lira, October 2026)
/datum/ai_holder/proc/find_target_internal(var/list/possible_targets, var/has_targets_list = FALSE)
	ai_log("find_target() : Entered.", AI_LOG_TRACE)
	if(!hostile && !holder.hunter) // So retaliating mobs only attack the thing that hit it. //RS EDIT
		return null
	if(!incorporeal_attack && holder.is_incorporeal())	//RS ADD - don't attack stuff while you shouldn't be able to be attacked unless we meant to
		return null									//RS ADD
	. = list()
	if(!has_targets_list)
		possible_targets = list_targets()
	for(var/possible_target in possible_targets)
		if(can_attack(possible_target)) // Can we attack it?
			. += possible_target

	var/new_target = pick_target(.)
	if(stance == STANCE_IDLE)				//RS ADD START
		if(holder.hunter && !new_target)
			if(holder.food_pref == CARNIVORE || holder.food_pref == OMNIVORE)
				blood_hunt()
				return null						//RS ADD END
	give_target(new_target)
	return new_target

// RS Add: PvE Targeting Optimization (Lira, October 2026)
/datum/ai_holder/proc/finish_target_search()
	target_view = null
	active_target_searches--

// RS Add: PvE Targeting Optimization (Lira, October 2026)
/datum/ai_holder/proc/can_reuse_target_view()
	return isturf(holder.loc) && !holder.resting && !path_display && !last_turf_display && !stance_coloring

// RS Add: PvE Targeting Optimization (Lira, October 2026)
/datum/ai_holder/proc/get_target_view(view_range)
	if(active_target_searches != 1)
		return view(view_range, holder)
	if(!target_view)
		target_view = new(holder)
	if(!can_reuse_target_view())
		target_view.reusable = FALSE
	return target_view.get_view(holder, view_range)

// Step 3, pick among the possible, attackable targets.
/datum/ai_holder/proc/pick_target(list/targets)
	if(holder.hunter)	//RS EDIT
		targets = ai_hunt(targets)	//RS EDIT
	if(target) // If we already have a target, but are told to pick again, calculate the lowest distance between all possible, and pick from the lowest distance targets.
		targets = target_filter_distance(targets)
	else
		targets = target_filter_closest(targets)
	if(!targets.len) // We found nothing.
		return

	var/chosen_target
	if(preferred_target && (preferred_target in targets))
		chosen_target = preferred_target
	else
		chosen_target = pick(targets)
	return chosen_target

// Step 4, give us our selected target.
/datum/ai_holder/proc/give_target(new_target, urgent = FALSE)
	ai_log("give_target() : Given '[new_target]', urgent=[urgent].", AI_LOG_TRACE)

	if(target)
		remove_target()

	target = new_target

	if(target != null)
		lose_target_time = 0
		track_target_position()
		if(should_threaten() && !urgent)
			set_stance(STANCE_ALERT)
		else
			set_stance(STANCE_FIGHT)
		last_target_time = world.time
		if(holder.resting)		//RS ADD
			holder.lay_down()	//RS ADD
		return TRUE

// Filters return one or more 'preferred' targets.

// This one is for targets closer than our current one.
/datum/ai_holder/proc/target_filter_distance(list/targets)
	var/target_dist = get_dist(holder, target)
	var/list/better_targets = list()
	for(var/possible_target in targets)
		var/atom/A = possible_target
		var/possible_target_distance = get_dist(holder, A)
		if(possible_target_distance < target_dist)
			better_targets += A
	return better_targets

// Returns the closest target and anything tied with it for distance
/datum/ai_holder/proc/target_filter_closest(list/targets)
	var/lowest_distance = 1e6 //fakely far
	var/list/closest_targets = list()
	for(var/possible_target in targets)
		var/atom/A = possible_target
		var/current_distance = get_dist(holder, A)
		if(current_distance < lowest_distance)
			closest_targets.Cut()
			lowest_distance = current_distance
			closest_targets += A
		else if(current_distance == lowest_distance)
			closest_targets += A
	return closest_targets

/mob/var/mob/living/ai_ignores = FALSE	//RS ADD

/datum/ai_holder/proc/can_attack(atom/movable/the_target, var/vision_required = TRUE)
	ai_log("can_attack() : Entering.", AI_LOG_TRACE)
	if(!can_see_target(the_target) && vision_required)
		return FALSE
	if(!belly_attack)
		if(isbelly(holder.loc))
			return FALSE
	if(isliving(the_target))
		var/mob/living/L = the_target
		if(ishuman(L) || issilicon(L))
			if(L.key && !L.client)	// SSD players get a pass
				return FALSE
		if(L.ai_ignores)	//RS ADD
			return FALSE	//RS ADD
		if(holder.IIsAlly(L))	//RS EDIT
			return FALSE	//RS EDIT
		if(L.stat)
			if(L.stat == DEAD) // Leave dead things alone	//RS EDIT
				if(handle_corpse || hunter_check(L))	//RS EDIT
					return TRUE
			if(L.stat == UNCONSCIOUS)	// Do we have mauling? Yes? Then maul people who are sleeping but not SSD
				if(mauling || hunter_check(L))	//RS EDIT
					return TRUE
				//VOREStation Add Start
				else if(unconscious_vore && L.allowmobvore)
					var/mob/living/simple_mob/vore/eater = holder
					if(eater.will_eat(L))
						return TRUE
				//VOREStation Add End
			return FALSE	//RS EDIT - Unlike below, here if we don't return appropriate conditions, then we shouldn't attack
		//VOREStation add start
		else if(forgive_resting && !isbelly(holder.loc))	//Doing it this way so we only think about the other conditions if the var is actually set
			if((holder.health == holder.maxHealth) && !hostile && (L.resting || L.weakened || L.stunned))	//If our health is full, no one is fighting us, we can forgive
				if(holder.hunter)	//RS EDIT START
					if(holder.food_pref_obligate)
						if(!food_class_check(L))
							return FALSE
				else
					var/mob/living/simple_mob/vore/eater = holder
					if(!eater.will_eat(L))		//We forgive people we can eat by eating them
						set_stance(STANCE_IDLE)
						return FALSE	//Forgiven
		//VOREStation add end	//RS EDIT END
		return TRUE

	if(isobj(the_target))	//RS ADD START
		if(holder.can_eat(the_target))
			return TRUE		//RS ADD END

	if(istype(the_target, /obj/mecha))
		var/obj/mecha/M = the_target
		if(M.occupant)
			return can_attack(M.occupant)
		return destructive // Empty mechs are 'neutral'.

	if(istype(the_target, /obj/machinery/porta_turret))
		var/obj/machinery/porta_turret/P = the_target
		if(P.stat & BROKEN)
			return FALSE // Already dead.
		if(P.faction == holder.faction)
			return FALSE // Don't shoot allied turrets.
		if(!P.raised && !P.raising)
			return FALSE // Turrets won't get hurt if they're still in their cover.
		return TRUE

	if(istype(the_target, /obj/structure/blob)) // Blob mobs are always blob faction, but the blob can anger other things.
		var/obj/structure/blob/Blob = the_target
		if(holder.faction == Blob.faction)
			return FALSE

	return TRUE
//	return FALSE

// 'Soft' loss of target. They may still exist, we still have some info about them maybe.
/datum/ai_holder/proc/lose_target()
	ai_log("lose_target() : Entering.", AI_LOG_TRACE)
	if(target)
		ai_log("lose_target() : Had a target, setting to null and LTT.", AI_LOG_DEBUG)
		target = null
		lose_target_time = world.time

	if(target_last_seen_turf && intelligence_level >= AI_NORMAL)
		ai_log("lose_target() : Going into 'engage unseen enemy' mode.", AI_LOG_INFO)
		return engage_unseen_enemy() //We're still working on it
	else
		ai_log("lose_target() : Can't chase target, so giving up.", AI_LOG_INFO)
		remove_target()
		return find_target() //Returns if we found anything else to do

// 'Hard' loss of target. Clean things up and return to idle.
/datum/ai_holder/proc/remove_target()
	ai_log("remove_target() : Entering.", AI_LOG_TRACE)
	if(target)
		target = null

	lose_target_time = 0
	give_up_movement()
	lose_target_position()
	set_stance(STANCE_IDLE)
	return TRUE

// Check if target is visible to us.
/datum/ai_holder/proc/can_see_target(atom/movable/the_target, view_range = vision_range)
	ai_log("can_see_target() : Entering.", AI_LOG_TRACE)

	if(!the_target) // Nothing to target.
		ai_log("can_see_target() : There is no target. Exiting.", AI_LOG_WARNING)
		return FALSE

	if(holder.see_invisible < the_target.invisibility) // Real invis.
		ai_log("can_see_target() : Target ([the_target]) was invisible to holder. Exiting.", AI_LOG_TRACE)
		return FALSE

	if(respect_alpha && the_target.alpha <= alpha_vision_threshold) // Fake invis.
		var/hidden = TRUE	//RS ADD START - Sneaky, but not that sneaky. >:O
		if(isliving(the_target))
			var/mob/living/L = the_target
			for(var/datum/modifier/M in L.modifiers)
				if(M.type == /datum/modifier/blend_in)
					var/datum/modifier/blend_in/B = M
					if(B.chargup < 4)
						hidden = FALSE
		if(hidden)	//RS ADD END
			ai_log("can_see_target() : Target ([the_target]) was sufficently transparent to holder and is hidden. Exiting.", AI_LOG_TRACE)
			return FALSE

	/*	//RS REMOVE START
	if(get_dist(holder, the_target) > view_range) // Too far away.
		ai_log("can_see_target() : Target ([the_target]) was too far from holder. Exiting.", AI_LOG_TRACE)
		return FALSE

	if(!can_see(holder, the_target, view_range))
		ai_log("can_see_target() : Target ([the_target]) failed can_see(). Exiting.", AI_LOG_TRACE)
		return FALSE
	*/	//RS REMOVE END
	if(the_target in get_target_view(view_range))	//RS EDIT START - Check to see if we can  literally see them
		last_target_sighting = world.time
		if(stance == STANCE_IDLE)
			give_target(target)
	else if(world.time >= last_target_sighting + 2 SECONDS)	//We can't, if it's been too long, let's just give up
		ai_log("can_see_target() : Timed out. Exiting.", AI_LOG_TRACE)
		remove_target()
		return FALSE
	if(!hostile && !vore_hostile && !holder.hunter) // RS Edit: Vore hostile fix (Lira, May 2026)
		if(holder.health > (holder.maxHealth * 0.75))
			if(last_attacked_time + 5 SECONDS <= world.time)
				remove_target()
				return FALSE	//RS EDIT END
	ai_log("can_see_target() : Target ([the_target]) can be seen. Exiting.", AI_LOG_TRACE)
	return TRUE

// Updates the last known position of the target.
/datum/ai_holder/proc/track_target_position()
	ai_log("track_target_position() : Entering.", AI_LOG_TRACE)
	if(!target)
		lose_target_position()

	if(last_turf_display && target_last_seen_turf)
		target_last_seen_turf.cut_overlay(last_turf_overlay)

	target_last_seen_turf = get_turf(target)

	if(last_turf_display)
		target_last_seen_turf.add_overlay(last_turf_overlay)

// Resets the last known position to null.
/datum/ai_holder/proc/lose_target_position()
	ai_log("lose_target_position() : Entering.", AI_LOG_TRACE)
	if(last_turf_display && target_last_seen_turf)
		target_last_seen_turf.cut_overlay(last_turf_overlay)
	ai_log("lose_target_position() : Last position is being reset.", AI_LOG_INFO)
	target_last_seen_turf = null

// Responds to a hostile action against its mob.
/datum/ai_holder/proc/react_to_attack(atom/movable/attacker, ignore_timers = FALSE)
	if(holder.stat) // We're dead.
		ai_log("react_to_attack() : Was attacked by [attacker], but we are dead/unconscious.", AI_LOG_TRACE)
		return FALSE
	if(!hostile && !retaliate && !holder.hunter) // Not allowed to defend ourselves.	//RS EDIT
		ai_log("react_to_attack() : Was attacked by [attacker], but we are not allowed to attack back.", AI_LOG_TRACE)
		return FALSE
	if(!belly_attack)
		if(isbelly(holder.loc))
			return FALSE
	if((!grab_hostile && holder.health == holder.maxHealth) && !check_attacker(attacker))	//RS EDIT - Less forgiveness for people who attacked us.
		ai_log("react_to_attack() : Was attacked by [attacker], but they did no damage and the AI has grab_hostile set to false.", AI_LOG_TRACE)
		return FALSE
	if(holder.IIsAlly(attacker)) // I'll overlook it THIS time...
		ai_log("react_to_attack() : Was attacked by [attacker], but they were an ally.", AI_LOG_TRACE)
		return FALSE
	if(target && !ignore_timers && (world.time < last_target_time + 8 SECONDS)) // Already fighting someone. Switching every time we get hit would impact our combat performance.
		ai_log("react_to_attack() : Was attacked by [attacker], but we switched targets too recently to change.", AI_LOG_TRACE)
		on_attacked(attacker)
		return FALSE

	if(holder.resting)	// I can't kill someone while I'm laying down!
		ai_log("react_to_attack() : AI is resting. Getting up.", AI_LOG_TRACE)
		holder.lay_down()

	if(stance == STANCE_SLEEP) // If we're asleep, try waking up if someone's wailing on us.
		ai_log("react_to_attack() : AI is asleep. Waking up.", AI_LOG_TRACE)
		go_wake()

	ai_log("react_to_attack() : Was attacked by [attacker].", AI_LOG_INFO)
	on_attacked(attacker) // So we attack immediately and not threaten.
	last_attacked_time = world.time	//RS ADD
	return give_target(attacker, urgent = TRUE) // Also handles setting the appropiate stance.

// Sets a few vars so mobs that threaten will react faster to an attacker or someone who attacked them before.
/datum/ai_holder/proc/on_attacked(atom/movable/AM)
	last_conflict_time = world.time
	add_attacker(AM)

// Checks to see if an atom attacked us lately
/datum/ai_holder/proc/check_attacker(var/atom/movable/A)
	return (A.name in attackers)

// We were attacked by this thing recently
/datum/ai_holder/proc/add_attacker(var/atom/movable/A)
	attackers |= A.name

// Forgive this attacker
/datum/ai_holder/proc/remove_attacker(var/atom/movable/A)
	attackers -= A.name

// Causes targeting to prefer targeting the taunter if possible.
// This generally occurs if more than one option is within striking distance, including the taunter.
// Otherwise the default filter will prefer the closest target.
/datum/ai_holder/proc/receive_taunt(atom/movable/taunter, force_target_switch = FALSE)
	ai_log("receive_taunt() : Was taunted by [taunter].", AI_LOG_INFO)
	preferred_target = taunter
	if(force_target_switch)
		give_target(taunter)

/datum/ai_holder/proc/lose_taunt()
	ai_log("lose_taunt() : Resetting preferred_target.", AI_LOG_INFO)
	preferred_target = null

/datum/ai_holder/proc/vore_check(mob/living/L)
	if(!holder.vore_selected)	//We probably don't have a belly so don't even try
		return FALSE
	if(!isliving(L))	//We only want mob/living
		return FALSE
	if(!L.devourable || !L.allowmobvore)	//Check their prefs
		return FALSE
	if(micro_hunt && !(L.get_effective_size(TRUE) <= micro_hunt_size))	//Are they small enough to get?
		return FALSE
	return TRUE // Let's go!

/datum/ai_holder/proc/ai_hunt(var/list/target_list)	//RS ADD START
	if(!holder.hunter)
		return FALSE
	var/list/obj_list = list()
	var/list/final_list = list()
	var/max_huntability = 0

	for(var/thing in target_list)
		if(isobj(thing))
			var/obj/O = thing
			switch(holder.food_pref)
				if(OMNIVORE)
					if(istype(O,/obj/item/weapon/reagent_containers/food/snacks))
						obj_list += O
				if(CARNIVORE)
					if(istype(O,/obj/item/weapon/reagent_containers/food/snacks/meat))
						obj_list += O
				if(HERBIVORE)
					if(istype(O,/obj/item/weapon/reagent_containers/food/snacks/grown))
						obj_list += O
		if(obj_list.len)
			continue
		if(!isliving(thing))
			continue
		var/mob/living/L = thing

		var/wrong_food = FALSE
		var/huntability = 0

		if(!food_class_check(L))
			wrong_food = TRUE

		if(wrong_food && holder.food_pref_obligate)
			target_list.Remove(L)
			continue

		if(L.food_class == FP_FOOD)
			huntability ++
		if(holder.mob_size > L.mob_size)	//It's safer to hunt things smaller than me
			huntability ++
		if(holder.size_multiplier > L.size_multiplier)	//It's safer to hunt smaller things
			huntability ++
		if(holder.health > L.health)	//It's safer to hunt weaker things
			huntability ++
		if(L.weakened || L.stunned || L.sleeping || L.resting)	//It's safer to hunt vulnerable things
			huntability ++
		if(isanimal(L) && isanimal(holder))
			var/mob/living/simple_mob/S = L
			var/mob/living/simple_mob/Sh = holder
			if(Sh.melee_damage_upper > S.melee_damage_upper)	//It's safer to hunt weaker things
				huntability ++
		huntability *= 500

		if(wrong_food)
			huntability *= 0.5	//This is the wrong food, or another hunter, so it's less appealing!
		else if(L.food_pref == holder.food_pref)
			if(L.food_pref != OMNIVORE)
				huntability *= 0.5
		else
			huntability += 100	//It's not the wrong food type so it's gotta be preferable to anything else you got going

//		to_world("[holder] considering [L]: N - [holder.nutrition]/[huntability] - H")
		if(holder.nutrition <= huntability)	//Is its huntability score higher than our nutrition?
			if(huntability > max_huntability)	//It is! But is it the most huntable thing we have seen?
				max_huntability = huntability	//Nice, let's update the number
				final_list = list()				//We'll make a new list too, so we only have the most huntable things!!!
				final_list |= L					//Add it to the list!
			else if(huntability == max_huntability)	//Is it at least as huntable as what we are already thinking about?
				final_list |= L	//Then add it to the list!

	if(obj_list.len)
		return obj_list

	return final_list	//RS ADD END

/datum/ai_holder/proc/hunter_check(atom/movable/ourtarget)	//RS ADD START
	if(!holder.hunter)
		return FALSE
	if(isliving(ourtarget))
		var/mob/living/L = ourtarget
		if(L.player_login_key_log)	//Don't eat things that have ever been players
			if(!isanimal(holder)) return FALSE
			var/mob/living/simple_mob/S = holder
			if(!S.will_eat(L))
				return FALSE
		if(holder.food_pref_obligate)
			if(!food_class_check(L))
				return FALSE
	return TRUE	//RS ADD END

/datum/ai_holder/proc/food_class_check(var/thing)

	if(isliving(thing))
		var/mob/living/L = thing
		if(L.food_class == FP_FOOD)
			return TRUE
		if(holder.food_pref == ROBOVORE)
			if(!L.isSynthetic())
				return FALSE
		switch(holder.food_pref)
			if(CARNIVORE)
				if(L.food_class != FP_MEAT)
					return FALSE
			if(HERBIVORE)
				if(L.food_class != FP_PLANT)
					return FALSE
	if(isobj(thing))
		if(!holder.can_eat(thing))
			return FALSE
	return TRUE

/datum/ai_holder/proc/blood_hunt()
	var/obj/effect/decal/cleanable/blood/ourblood
	for(var/obj/effect/decal/cleanable/blood/B in view(world.view,holder))
		if(!istype(B,/obj/effect/decal/cleanable/blood))
			continue
		if(B.blood_time <= blood_time)
			continue
		if(B.blood_source == holder.type)
			continue
		if(!ourblood)
			ourblood = B
		if(B.blood_time > ourblood.blood_time)
			ourblood = B
	if(ourblood)
		blood_time = ourblood.blood_time
		give_destination(ourblood,1)
		return

// RS Add: PvE Targeting Optimization (Lira, October 2026)
/datum/ai_target_view
	var/mob/living/viewer
	var/atom/origin
	var/created_at
	var/sight
	var/see_invisible
	var/see_in_dark
	var/view_range
	var/list/visible_atoms
	var/reusable = TRUE

// RS Add: PvE Targeting Optimization (Lira, October 2026)
/datum/ai_target_view/New(mob/living/holder)
	viewer = holder
	origin = holder.loc
	created_at = world.time
	sight = holder.sight
	see_invisible = holder.see_invisible
	see_in_dark = holder.see_in_dark

// RS Add: PvE Targeting Optimization (Lira, October 2026)
/datum/ai_target_view/proc/get_view(mob/living/holder, requested_range)
	if(holder != viewer || holder.loc != origin || world.time != created_at || holder.sight != sight || holder.see_invisible != see_invisible || holder.see_in_dark != see_in_dark)
		reusable = FALSE
	if(!reusable)
		return view(requested_range, holder)
	if(isnull(visible_atoms) || view_range != requested_range)
		view_range = requested_range
		visible_atoms = view(requested_range, holder)
	return visible_atoms
