//////////////////////////////////////////////////////
////////////////////SUBTLE COMMAND////////////////////
//////////////////////////////////////////////////////

//RS Add: TGUI emote interface (Lira, February 2026)
/proc/get_subtle_mode_options(var/include_psay = FALSE)
	var/static/list/subtle_mode_options = list(
		"Adjacent Turfs (Default)",
		"My Turf",
		"My Table",
		"Current Belly (Prey)",
		"Specific Belly (Pred)",
		"Specific Person"
	)
	var/static/list/subtle_mode_options_psay = list(
		"Adjacent Turfs (Default)",
		"My Turf",
		"My Table",
		"Current Belly (Prey)",
		"Specific Belly (Pred)",
		"Specific Person",
		"Psay/Pme"
	)
	return include_psay ? subtle_mode_options_psay.Copy() : subtle_mode_options.Copy()

//RS Add: TGUI emote interface (Lira, February 2026)
/proc/sanitize_subtle_mode_choice(var/choice, var/include_psay = FALSE)
	var/list/options = get_subtle_mode_options(include_psay)
	if(choice in options)
		return choice
	return options[1]

// RS Edit: emote interface tweaks (Lira, February 2026)
/mob/verb/me_verb_subtle(message as message) //This would normally go in say.dm
	set name = "Subtle"
	set category = "IC"
	set desc = "Emote to nearby people (and your pred/prey)"
	set hidden = 1

	if(say_disabled)	//This is here to try to identify lag problems
		to_chat(usr, "Speech is currently admin-disabled.")
		return FALSE
	if(forced_psay)
		pme(message)
		return FALSE

	message = sanitize_or_reflect(message,src) // Reflect too-long messages (within reason)
	if(!message)
		return FALSE

	set_typing_indicator(FALSE)
	if(use_me)
		return usr.emote_vr("me",4,message) ? TRUE : FALSE
	else
		return usr.emote_vr(message) ? TRUE : FALSE

// RS Edit: emote interface tweaks (Lira, February 2026)
/mob/proc/me_verb_subtle_with_mode(message as message, subtle_mode)
	if(say_disabled)	//This is here to try to identify lag problems
		to_chat(usr, "Speech is currently admin-disabled.")
		return FALSE
	if(forced_psay)
		pme(message)
		return FALSE

	message = sanitize_or_reflect(message,src) // Reflect too-long messages (within reason)
	if(!message)
		return FALSE

	subtle_mode = sanitize_subtle_mode_choice(subtle_mode)
	set_typing_indicator(FALSE)
	if(use_me)
		return usr.emote_vr("me",4,message,FALSE,subtle_mode) ? TRUE : FALSE
	else
		return usr.emote_vr(message, null, null, FALSE, subtle_mode) ? TRUE : FALSE

/mob/verb/me_verb_subtle_custom(message as message) // Literally same as above but with mode_selection set to true
	set name = "Subtle (Custom)"
	set category = "IC"
	set desc = "Emote to nearby people, with ability to choose which specific portion of people you wish to target."
	set hidden = 1 // RS Add: Hidden and replaced with client verb (Lira, February 2026)

	if(say_disabled)	//This is here to try to identify lag problems
		to_chat(usr, "Speech is currently admin-disabled.")
		return
	if(forced_psay)
		pme(message)
		return

	message = sanitize_or_reflect(message,src) // Reflect too-long messages (within reason)
	if(!message)
		return

	set_typing_indicator(FALSE)
	if(use_me)
		usr.emote_vr("me",4,message,TRUE)
	else
		usr.emote_vr(message)

// RS Edit: emote interface tweaks (Lira, February 2026)
/mob/proc/custom_emote_vr(var/m_type=1,var/message = null,var/mode_selection = FALSE,var/subtle_mode_override = null) //This would normally go in emote.dm
	if(stat)
		// RS Add Start: Echo message when unconscious (Lira, January 2026)
		if(stat == UNCONSCIOUS && message)
			var/safe_message = sanitize(message, max_length = MAX_MESSAGE_LEN)
			to_chat(src, safe_message)
			to_chat(src, "<span class='warning'>^ You are unconscious and cannot emote; your message was not sent. ^</span>")
		else
			to_chat(src, "You are unable to emote.")
		return FALSE
		// RS Add End

	if(!use_me && usr == src)
		to_chat(src, "You are unable to emote.")
		return FALSE

	//VOREStation Addition Start
	if(forced_psay)
		pme(message)
		return FALSE
	//VOREStation Addition End

	var/muzzled = is_muzzled()
	if(m_type == 2 && muzzled)
		return FALSE

	var/subtle_mode
	if(!isnull(subtle_mode_override))
		subtle_mode = sanitize_subtle_mode_choice(subtle_mode_override)
	if(isnull(subtle_mode_override) && autowhisper && autowhisper_mode && !mode_selection)
		if(autowhisper_mode != "Psay/Pme")	//This isn't actually a custom subtle mode, so we shouldn't use it!
			subtle_mode = autowhisper_mode
	if(mode_selection && !subtle_mode)
		subtle_mode = tgui_input_list(src, "Select Custom Subtle Mode", "Custom Subtle Mode", get_subtle_mode_options())
	if(!subtle_mode)
		if(mode_selection)
			if(message)
				to_chat(src, "<span class='warning'>Subtle mode not selected. Your input has not been sent, but preserved:</span> [message]")
			return FALSE
		else
			subtle_mode = "Adjacent Turfs (Default)"

	var/input
	// RS Add Start: Name colors (Lira, February 2026)
	var/subtle_display_name = "[src]"
	var/mob/subtle_name_color_source = get_true_identity_name_color_source(src, subtle_display_name)
	// RS Add End
	if(!message)
		input = sanitize_or_reflect(tgui_input_text(src,"Choose an emote to display."), src)
	else
		input = message

	if(input)
		log_subtle(message,src)
		message = "<span class='emote_subtle'>[format_chat_name(subtle_name_color_source, subtle_display_name, TRUE)] <I>[input]</I></span>" // RS Edit: Name colors (Lira, February 2026)
		if(!(subtle_mode == "Adjacent Turfs (Default)"))
			message = "<B>(T) </B>" + message
	else
		return FALSE

	if (message)
		var/undisplayed_message = "<span class='emote'>[format_chat_name(subtle_name_color_source, subtle_display_name, TRUE)] <I>does something too subtle for you to see.</I></span>" // RS Edit: Name colors (Lira, February 2026)
		message = encode_html_emphasis(message)

		var/list/vis
		var/list/vis_mobs
		var/list/vis_objs

		switch(subtle_mode)
			if("Adjacent Turfs (Default)")
				vis = get_mobs_and_objs_in_view_fast(get_turf(src),1,2, include_speech_only_listeners = FALSE)
				vis_mobs = vis["mobs"]
				vis_objs = vis["objs"]
			if("My Turf")
				vis = get_mobs_and_objs_in_view_fast(get_turf(src),0,2, include_speech_only_listeners = FALSE)
				vis_mobs = vis["mobs"]
				vis_objs = vis["objs"]
			if("My Table")
				vis = get_mobs_and_objs_in_view_fast(get_turf(src),7,2, include_speech_only_listeners = FALSE)
				vis_mobs = vis["mobs"]
				vis_objs = vis["objs"]
				var/list/tablelist = list()
				var/list/newmoblist = list()
				var/list/newobjlist = list()
				for(var/obj/structure/table/T in range(src, 1))
					if(istype(T) && !(T in tablelist) && !istype(T, /obj/structure/table/rack) && !istype(T, /obj/structure/table/bench))
						tablelist |= T.get_all_connected_tables()
				if(!(tablelist.len))
					to_chat(src, "<span class='warning'>No nearby tables detected. Your input has not been sent, but preserved:</span> [input]")
					return FALSE
				for(var/obj/structure/table/T in tablelist)
					for(var/mob/M in vis_mobs)
						var/dist = get_dist(T, M)
						if(dist >= 0 && dist <= 1)
							newmoblist |= M
					for(var/obj/O in vis_objs)
						var/dist = get_dist(T, O)
						if(dist >= 0 && dist <= 1)
							newobjlist |= O
				vis_mobs = newmoblist
				vis_objs = newobjlist
			if("Current Belly (Prey)")
				var/obj/belly/B = get_belly(src)
				if(!istype(B))
					to_chat(src, "<span class='warning'>You are currently not in the belly. Your input has not been sent, but preserved:</span> [input]")
					return FALSE
				vis = get_mobs_and_objs_in_view_fast(get_turf(src),0,2, include_speech_only_listeners = FALSE)
				vis_mobs = vis["mobs"]
				vis_objs = vis["objs"]
				for(var/mob/M in vis_mobs)			// Clean out everyone NOT in our specific belly
					if(M == B.owner)
						continue
					var/obj/belly/BB = get_belly(M)
					if(!(istype(BB)) || !(BB == B))
						vis_mobs -= M
				for(var/mob/M in vis_mobs)			// Re-add anything in bellies of people in our belly
					if(M == B.owner)
						continue
					vis_mobs |= get_all_prey_recursive(M, TRUE)
				for(var/obj/O in vis_objs)			// Clean out everyone NOT in our specific belly but for objs. No re-adding will happen there. Just don't be that deep and youre an obj anyway.
					var/obj/belly/BB = get_belly(O)
					if(!(istype(BB)) || !(BB == B))
						vis_objs -= O
			if("Specific Belly (Pred)")
				if(!isliving(src))
					to_chat(src, "<span class='warning'>You do not appear to be a living mob capable of having bellies. Your input has not been sent, but preserved:</span> [input]")
					return FALSE
				var/mob/living/L = src
				if(!(L.vore_organs) || !(L.vore_organs.len))
					to_chat(src, "<span class='warning'>You do not have any bellies. Your input has not been sent, but preserved:</span> [input]")
					return FALSE
				var/obj/belly/B = tgui_input_list(src, "Which belly do you want to sent the subtle to?","Select Belly", L.vore_organs)
				if(!B || !istype(B))
					to_chat(src, "<span class='warning'>You have not selected a valid belly. Your input has not been sent, but preserved:</span> [input]")
					return FALSE
				vis = get_mobs_and_objs_in_view_fast(get_turf(src),0,2, include_speech_only_listeners = FALSE)
				vis_mobs = vis["mobs"]
				vis_objs = vis["objs"]
				for(var/mob/M in vis_mobs)			// Clean out everyone NOT in our specific belly
					if(M == B.owner)
						continue
					var/obj/belly/BB = get_belly(M)
					if(!(istype(BB)) || !(BB == B))
						vis_mobs -= M
				for(var/mob/M in vis_mobs)			// Re-add anything in bellies of people in our belly
					if(M == B.owner)
						continue
					vis_mobs |= get_all_prey_recursive(M, TRUE)
				for(var/obj/O in vis_objs)			// Clean out everyone NOT in our specific belly but for objs. No re-adding will happen there. Just don't be that deep and youre an obj anyway.
					var/obj/belly/BB = get_belly(O)
					if(!(istype(BB)) || !(BB == B))
						vis_objs -= O
			if("Specific Person")
				vis = get_mobs_and_objs_in_view_fast(get_turf(src),1,2, include_speech_only_listeners = FALSE)
				vis_mobs = vis["mobs"]
				vis_objs = vis["objs"]
				vis_mobs -= src
				for(var/mob/M in vis_mobs)			// ghosts get ye gone
					if(isobserver(M) || (M.stat == DEAD))
						vis_mobs -= M
				if(isliving(src))
					var/mob/living/itsme = src
					if(itsme.vore_organs.len)
						for(var/obj/belly/ourbelly in itsme.vore_organs)
							for(var/obj/O in ourbelly.contents)
								vis_objs |= O

				for(var/obj/O in vis_objs)	//Let's see if there is anything that might have mobs in it around!
					if(istype(O,/obj/effect/overmap/visitable/ship))	//Let's look for ships!
						var/obj/effect/overmap/visitable/ship/ourship = O
						for(var/mob/living/ourmob in ourship.get_people_in_ship())
							if(ourmob == src)
								continue
							if(!isliving(ourmob))
								continue
							if(!ourmob.client)
								continue
							var/area/ourarea = get_area(ourmob)
							if(!ourarea.emotes_from_beyond)
								continue
							if(!ourmob.client.is_preference_enabled(/datum/client_preference/emotes_from_beyond))
								continue
							vis_mobs |= ourmob

				if(!(vis_mobs.len))
					to_chat(src, "<span class='warning'>No valid targets found. Your input has not been sent, but preserved:</span> [input]")
					return FALSE
				var/target = tgui_input_list(src, "Who do we send our message to?","Select Target", vis_mobs)
				if(!(target))
					to_chat(src, "<span class='warning'>No target selected. Your input has not been sent, but preserved:</span> [input]")
					return FALSE
				vis_mobs = list(target, src)

		// RS Add: Persistent memory system (lira, May 2026)
		if(isliving(src))
			var/mob/living/emoter = src
			record_character_memory_recipients(emoter, vis_mobs, "subtle", -1, FALSE, AUDIBLE_MESSAGE, FALSE, FALSE, character_memory_source_known_contained_recipients(emoter))

		for(var/mob/M as anything in vis_mobs)
			if(isnewplayer(M))
				continue
			if(isobserver(M) && !(is_preference_enabled(/datum/client_preference/whisubtle_vis) || (isbelly(M.loc) && src == M.loc:owner)) && !M.client?.holder) //RS edit: Ports CHOMPStation PR4296 || Ghosts in vorebellies can see messages even if the pred has ghost privacy on
				spawn(0)
					M.show_message(undisplayed_message, 2)
			else
				spawn(0)
					M.show_message(message, 2)
					if(M.is_preference_enabled(/datum/client_preference/subtle_sounds))
						M << sound('sound/talksounds/subtle_sound.ogg', volume = 50)

		for(var/obj/O as anything in vis_objs)
			spawn(0)
				O.see_emote(src, message, 2)
		return TRUE

	return FALSE

/mob/proc/emote_vr(var/act, var/type, var/message, var/mode_selection, var/subtle_mode_override) //This would normally go in say.dm || RS Edit: TGUI emote interface (Lira, February 2026)
	if(act == "me")
		return custom_emote_vr(type, message, mode_selection, subtle_mode_override) // RS Edit: TGUI emote interface (Lira, February 2026)

#define MAX_HUGE_MESSAGE_LEN 8192
#define POST_DELIMITER_STR "\<\>"
/proc/sanitize_or_reflect(message,user)
	//Way too long to send
	if(length(message) > MAX_HUGE_MESSAGE_LEN)
		fail_to_chat(user)
		return

	message = sanitize(message, max_length = MAX_HUGE_MESSAGE_LEN)

	//Came back still too long to send
	if(length(message) > MAX_MESSAGE_LEN)
		fail_to_chat(user,message)
		return null
	else
		return message

// returns true if it failed
/proc/reflect_if_needed(message, user)
	if(length(message) > MAX_HUGE_MESSAGE_LEN)
		fail_to_chat(user)
		return TRUE
	return FALSE

/proc/fail_to_chat(user,message)
	if(!message)
		to_chat(user, "<span class='danger'>Your message was NOT SENT, either because it was FAR too long, or sanitized to nothing at all.</span>")
		return

	var/length = length(message)
	var/posts = CEILING((length/MAX_MESSAGE_LEN), 1)
	to_chat(user,message)
	to_chat(user, "<span class='danger'>^ This message was NOT SENT ^ -- It was [length] characters, and the limit is [MAX_MESSAGE_LEN]. It would fit in [posts] separate messages.</span>")
#undef MAX_HUGE_MESSAGE_LEN

///// PSAY /////

// RS Edit: Persistent memory system (lira, May 2026)
/mob/verb/psay(message as text)
	set category = "IC"
	set name = "Psay"
	set desc = "Talk to people affected by complete absorbed or dominate predator/prey."
	set hidden = 1 // RS Add: Hidden and replaced with client verb (Lira, February 2026)

	if (src.client)
		if(client.prefs.muted & MUTE_IC)
			to_chat(src, "<span class='warning'>You cannot speak in IC (muted).</span>")
			return
	if (!message)
		// RS Add Start: TGUI emote interface (Lira, February 2026)
		if(client?.prefs?.tgui_input_mode)
			var/list/input_payload = tgui_input_say_emote(usr, "Psay", "say", TRUE, "Type your message:", "psay")
			if(!islist(input_payload))
				return
			dispatch_unified_say_emote_input(input_payload)
			return
		// RS Add End
		message = tgui_input_text(usr, "Type a message to say.","Psay")
	message = sanitize_or_reflect(message,src)
	if (!message)
		return
	message = capitalize(message)
	var/formatted_message = encode_html_emphasis(message) // RS Add: PSay/PMe formatting (Lira, February 2026)
	if (stat == DEAD)
		return say_dead(message)
	if(!isliving(src))
		forced_psay = FALSE
		say(message)
	var/f = FALSE		//did we find someone to send the message to other than ourself?
	var/mob/living/pb	//predator body
	var/mob/living/M = src
	var/mob/living/character_memory_source = M
	var/list/character_memory_recipients = list()
	var/list/character_memory_source_recipients = list()
	if(istype(M, /mob/living/dominated_brain))
		var/mob/living/dominated_brain/db = M
		if(isliving(db.prey_body))
			character_memory_source = db.prey_body
		if(db.loc != db.pred_body)
			to_chat(db, "<span class='danger'>You aren't inside of a brain anymore!!!</span>")
			qdel(db)	//Oh no, dominated brains shouldn't exist outside of the body, so if we got here something went very wrong.
			return
		else
			pb = db.pred_body
			to_chat(pb, "<span class='changeling'>The captive mind of \the [M] thinks, \"[formatted_message]\"</span>")	//To our pred if dominated brain || RS Edit: PSay/PMe formatting (Lira, February 2026)
			character_memory_recipients |= pb
			character_memory_source_recipients |= pb
			if(pb.is_preference_enabled(/datum/client_preference/subtle_sounds))
				pb << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
			f = TRUE
	else if(M.absorbed && isbelly(M.loc))
		pb = M.loc.loc
		to_chat(pb, "<span class='changeling'>\The [M] thinks, \"[formatted_message]\"</span>")	//To our pred if absorbed || RS Edit: PSay/PMe formatting (Lira, February 2026)
		character_memory_recipients |= pb
		character_memory_source_recipients |= pb
		if(pb.is_preference_enabled(/datum/client_preference/subtle_sounds))
			pb << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
		f = TRUE

	if(pb)	//We are prey, let's do the prey thing.

		for(var/I in pb.contents)
			if(istype(I, /mob/living/dominated_brain) && I != M)
				var/mob/living/dominated_brain/db = I
				to_chat(db, "<span class='changeling'>The captive mind of \the [M] thinks, \"[formatted_message]\"</span>")	//To any dominated brains in the pred || RS Edit: PSay/PMe formatting (Lira, February 2026)
				character_memory_recipients |= db
				if(db.is_preference_enabled(/datum/client_preference/subtle_sounds))
					db << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
				f = TRUE
		for(var/B in pb.vore_organs)
			for(var/mob/living/L in B)
				if(L.absorbed && L != M && L.ckey)
					to_chat(L, "<span class='changeling'>\The [M] thinks, \"[formatted_message]\"</span>")	//To any absorbed people in the pred || RS Edit: PSay/PMe formatting (Lira, February 2026)
					character_memory_recipients |= L
					if(L.is_preference_enabled(/datum/client_preference/subtle_sounds))
						L << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
					f = TRUE

	//Let's also check and see if there's anyone inside of us to send the message to.
	for(var/I in M.contents)
		if(istype(I, /mob/living/dominated_brain))
			var/mob/living/dominated_brain/db = I
			to_chat(db, "<span class='changeling'><b>\The [M] thinks, \"[formatted_message]\"</b></span>")	//To any dominated brains inside us || RS Edit: PSay/PMe formatting (Lira, February 2026)
			character_memory_recipients |= db
			character_memory_source_recipients |= db
			if(db.is_preference_enabled(/datum/client_preference/subtle_sounds))
				db << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
			f = TRUE
	for(var/B in M.vore_organs)
		for(var/mob/living/L in B)
			if(L.absorbed)
				to_chat(L, "<span class='changeling'><b>\The [M] thinks, \"[formatted_message]\"</b></span>")	//To any absorbed people inside us || RS Edit: PSay/PMe formatting (Lira, February 2026)
				character_memory_recipients |= L
				character_memory_source_recipients |= L
				if(L.is_preference_enabled(/datum/client_preference/subtle_sounds))
					L << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
				f = TRUE

	if(f)	//We found someone to send the message to
		record_character_memory_recipients(character_memory_source, character_memory_recipients, "absorbed_say", -1, FALSE, 0, FALSE, FALSE, character_memory_source_recipients)
		if(pb)
			to_chat(M, "<span class='changeling'>You think \"[formatted_message]\"</span>")	//To us if we are the prey || RS Edit: PSay/PMe formatting (Lira, February 2026)
			if(M.is_preference_enabled(/datum/client_preference/subtle_sounds))
				M << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
		else
			to_chat(M, "<span class='changeling'><b>You think \"[formatted_message]\"</b></span>")	//To us if we are the pred || RS Edit: PSay/PMe formatting (Lira, February 2026)
			if(M.is_preference_enabled(/datum/client_preference/subtle_sounds))
				M << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
		for (var/mob/G in player_list)
			if (istype(G, /mob/new_player))
				continue
			else if(isobserver(G) && G.is_preference_enabled(/datum/client_preference/ghost_ears))
				if(is_preference_enabled(/datum/client_preference/whisubtle_vis) || G.client.holder)
					to_chat(G, "<span class='changeling'>\The [M] thinks, \"[formatted_message]\"</span>") // RS Edit: PSay/PMe formatting (Lira, February 2026)
		log_say(message,M)
	else		//There wasn't anyone to send the message to, pred or prey, so let's just say it instead and correct our psay just in case.
		M.forced_psay = FALSE
		M.say(message)

///// PME /////

// RS Edit: Persistent memory system (lira, May 2026)
/mob/verb/pme(message as message)
	set category = "IC"
	set name = "Pme"
	set desc = "Emote to people affected by complete absorbed or dominate predator/prey."
	set hidden = 1 // RS Add: Hidden and replaced with client verb (Lira, February 2026)

	if (src.client)
		if(client.prefs.muted & MUTE_IC)
			to_chat(src, "<span class='warning'>You cannot speak in IC (muted).</span>")
			return
	if (!message)
		// RS Add: TGUI emote interface (Lira, February 2026)
		if(client?.prefs?.tgui_input_mode)
			var/list/input_payload = tgui_input_say_emote(usr, "Pme", "emote", TRUE, "Type your message:", "pme")
			if(!islist(input_payload))
				return
			dispatch_unified_say_emote_input(input_payload)
			return
		// RS Add End
		message = tgui_input_text(usr, "Type a message to emote.","Pme")
	message = sanitize_or_reflect(message,src)
	if (!message)
		return
	var/formatted_message = encode_html_emphasis(message) // RS Add: PSay/PMe formatting (Lira, February 2026)
	if (stat == DEAD)
		return say_dead(message)
	if(!isliving(src))
		forced_psay = FALSE
		me_verb(message)
	var/f = FALSE		//did we find someone to send the message to other than ourself?
	var/mob/living/pb	//predator body
	var/mob/living/M = src
	var/mob/living/character_memory_source = M
	var/list/character_memory_recipients = list()
	var/list/character_memory_source_recipients = list()
	if(istype(M, /mob/living/dominated_brain))
		var/mob/living/dominated_brain/db = M
		if(isliving(db.prey_body))
			character_memory_source = db.prey_body
		if(db.loc != db.pred_body)
			to_chat(db, "<span class='danger'>You aren't inside of a brain anymore!!!</span>")
			qdel(db)	//Oh no, dominated brains shouldn't exist outside of the body, so if we got here something went very wrong.
			return
		else
			pb = db.pred_body
			to_chat(pb, "<span class='changeling'>\The [M] [formatted_message]</span>")	//To our pred if dominated brain || RS Edit: PSay/PMe formatting (Lira, February 2026)
			character_memory_recipients |= pb
			character_memory_source_recipients |= pb
			if(pb.is_preference_enabled(/datum/client_preference/subtle_sounds))
				pb << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
			f = TRUE

	else if(M.absorbed && isbelly(M.loc))
		pb = M.loc.loc
		to_chat(pb, "<span class='changeling'>\The [M] [formatted_message]</span>")	//To our pred if absorbed || RS Edit: PSay/PMe formatting (Lira, February 2026)
		character_memory_recipients |= pb
		character_memory_source_recipients |= pb
		if(pb.is_preference_enabled(/datum/client_preference/subtle_sounds))
			pb << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
		f = TRUE

	if(pb)	//We are prey, let's do the prey thing.

		for(var/I in pb.contents)
			if(istype(I, /mob/living/dominated_brain) && I != M)
				var/mob/living/dominated_brain/db = I
				to_chat(db, "<span class='changeling'>\The [M] [formatted_message]</span>")	//To any dominated brains in the pred || RS Edit: PSay/PMe formatting (Lira, February 2026)
				character_memory_recipients |= db
				if(db.is_preference_enabled(/datum/client_preference/subtle_sounds))
					db << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
				f = TRUE
		for(var/B in pb.vore_organs)
			for(var/mob/living/L in B)
				if(L.absorbed && L != M && L.ckey)
					to_chat(L, "<span class='changeling'>\The [M] [formatted_message]</span>")	//To any absorbed people in the pred || RS Edit: PSay/PMe formatting (Lira, February 2026)
					character_memory_recipients |= L
					if(L.is_preference_enabled(/datum/client_preference/subtle_sounds))
						L << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
					f = TRUE

	//Let's also check and see if there's anyone inside of us to send the message to.
	for(var/I in M.contents)
		if(istype(I, /mob/living/dominated_brain))
			var/mob/living/dominated_brain/db = I
			to_chat(db, "<span class='changeling'><b>\The [M] [formatted_message]</b></span>")	//To any dominated brains inside us || RS Edit: PSay/PMe formatting (Lira, February 2026)
			character_memory_recipients |= db
			character_memory_source_recipients |= db
			if(db.is_preference_enabled(/datum/client_preference/subtle_sounds))
				db << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
			f = TRUE
	for(var/B in M.vore_organs)
		for(var/mob/living/L in B)
			if(L.absorbed)
				to_chat(L, "<span class='changeling'><b>\The [M] [formatted_message]</b></span>")	//To any absorbed people inside us || RS Edit: PSay/PMe formatting (Lira, February 2026)
				character_memory_recipients |= L
				character_memory_source_recipients |= L
				if(L.is_preference_enabled(/datum/client_preference/subtle_sounds))
					L << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
				f = TRUE

	if(f)	//We found someone to send the message to
		record_character_memory_recipients(character_memory_source, character_memory_recipients, "absorbed_me", -1, FALSE, 0, FALSE, FALSE, character_memory_source_recipients)
		if(pb)
			to_chat(M, "<span class='changeling'>\The [M] [formatted_message]</span>")	//To us if we are the prey || RS Edit: PSay/PMe formatting (Lira, February 2026)
			if(M.is_preference_enabled(/datum/client_preference/subtle_sounds))
				M << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
		else
			to_chat(M, "<span class='changeling'><b>\The [M] [formatted_message]</b></span>")	//To us if we are the pred || RS Edit: PSay/PMe formatting (Lira, February 2026)
			if(M.is_preference_enabled(/datum/client_preference/subtle_sounds))
				M << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
		for (var/mob/G in player_list)
			if (istype(G, /mob/new_player))
				continue
			else if(isobserver(G) && G.is_preference_enabled(/datum/client_preference/ghost_ears))
				if(is_preference_enabled(/datum/client_preference/whisubtle_vis) || G.client.holder)
					to_chat(G, "<span class='changeling'>\The [M] [formatted_message]</span>") // RS Edit: PSay/PMe formatting (Lira, February 2026)
		log_say(message,M)
	else	//There wasn't anyone to send the message to, pred or prey, so let's just emote it instead and correct our psay just in case.
		M.forced_psay = FALSE
		M.me_verb(message)

/mob/living/verb/player_narrate(message as message)
	set category = "IC"
	set name = "Narrate (Player)"
	set desc = "Narrate an action or event! An alternative to emoting, for when your emote shouldn't start with your name!"

	if(src.client)
		if(client.prefs.muted & MUTE_IC)
			to_chat(src, "<span class='warning'>You cannot speak in IC (muted).</span>")
			return
	if(!message)
		message = tgui_input_text(usr, "Type a message to narrate.","Narrate")
	message = sanitize_or_reflect(message,src)
	if(!message)
		return
	if(stat == DEAD)
		return say_dead(message)
	if(stat)
		to_chat(src, "<span class= 'warning'>You need to be concious to narrate: [message]</span>")
		return
	// RS Add Start: Name colors (Lira, February 2026)
	var/narrator_name = format_chat_name(get_true_identity_name_color_source(src, "[name]"), "([name])")
	message = "[narrator_name] <span class='pnarrate'>[message]</span>"
	// RS Add End

	//Below here stolen from emotes
	var/turf/T = get_turf(src)

	if(!T) return

	var/ourfreq = null
	if(voice_freq > 0 )
		ourfreq = voice_freq

	if(client)
		playsound(T, pick(emote_sound), 25, TRUE, falloff = 1 , is_global = TRUE, frequency = ourfreq, ignore_walls = FALSE, preference = /datum/client_preference/emote_sounds)

	var/list/in_range = get_mobs_and_objs_in_view_fast(T,world.view,2,remote_ghosts = client ? TRUE : FALSE)
	var/list/m_viewers = in_range["mobs"]

	for(var/mob/M as anything in m_viewers)
		if(M)
			if(isnewplayer(M))
				continue
			if(M.stat == UNCONSCIOUS || M.sleeping > 0)
				continue
			to_chat(M, "<span class='filter_say'>[isobserver(M) ? "[message] ([ghost_follow_link(src, M)])" : message]</span>")
	log_emote(message, src)

/mob/verb/select_speech_bubble()
	set name = "Select Speech Bubble"
	set category = "OOC"

	var/new_speech_bubble = tgui_input_list(src, "Pick new voice (default for automatic selection)", "Character Preference", selectable_speech_bubbles)
	if(new_speech_bubble)
		custom_speech_bubble = new_speech_bubble
