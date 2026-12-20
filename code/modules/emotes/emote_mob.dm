/mob
	var/next_emote
	var/next_emote_refresh
	var/last_emote_summary

/mob/proc/get_available_emotes()
	return global._default_mob_emotes.Copy()

/mob/proc/can_emote(var/emote_type)
	return (stat == CONSCIOUS)

#define EMOTE_REFRESH_SPAM_COOLDOWN (5 SECONDS)
/mob/living/can_emote(var/emote_type)
	return (..() && !(silent && emote_type == AUDIBLE_MESSAGE))

/mob/proc/emote(var/act, var/m_type, var/message)
	set waitfor = FALSE
	// s-s-snowflake
	if(src.stat == DEAD && act != "deathgasp")
		return

	if(usr == src) //client-called emote
		if (client && (client.prefs.muted & MUTE_IC))
			to_chat(src, "<span class='warning'>You cannot send IC messages (muted).</span>")
			return

		if(world.time < next_emote)
			to_chat(src, SPAN_WARNING("You cannot use another emote yet."))
			return
		//VOREStation Addition Start
		if(forced_psay)
			pme(message)
			return
		if(autowhisper)
			return me_verb_subtle(message)

		//VOREStation Addition End

		if(act == "help")
			if(world.time >= next_emote_refresh)
				var/list/usable_emotes = list()
				next_emote_refresh = world.time + EMOTE_REFRESH_SPAM_COOLDOWN
				for(var/emote in get_available_emotes())
					var/decl/emote/emote_datum = decls_repository.get_decl(emote)
					if(emote_datum.mob_can_use(src))
						usable_emotes[emote_datum.key] = emote_datum
				last_emote_summary = english_list(sortAssoc(usable_emotes))
			to_chat(src,"<b>Usable emotes:</b> [last_emote_summary].")
			return

		if(!can_emote(m_type))
			to_chat(src, SPAN_WARNING("You cannot currently [m_type == AUDIBLE_MESSAGE ? "audibly" : "visually"] emote!"))
			return

		if(act == "me")
			return custom_emote(m_type, message)

		if(act == "custom")
			if(!message)
				message = sanitize_or_reflect(tgui_input_text(src,"Choose an emote to display."), src) //VOREStation Edit - Reflect too long messages, within reason
			if(!message)
				return
			if (!m_type)
				if(tgui_alert(src, "Is this an audible emote?", "Emote", list("Yes", "No")) == "No")
					m_type = VISIBLE_MESSAGE
				else
					m_type = AUDIBLE_MESSAGE
			return custom_emote(m_type, message)

	var/splitpoint = findtext(act, " ")
	if(splitpoint > 0)
		var/tempstr = act
		act = copytext(tempstr,1,splitpoint)
		message = copytext(tempstr,splitpoint+1,0)

	//VOREStation Add - NIF soulcatcher shortcuts
	if(act == "nsay")
		return nsay(message)

	if(act == "nme")
		return nme(message)
	//VOREStation Add End

	var/decl/emote/use_emote = get_emote_by_key(act)
	if(!istype(use_emote))
		to_chat(src, SPAN_WARNING("Unknown emote '[act]'. Type <b>say *help</b> for a list of usable emotes."))
		return

	if(!use_emote.mob_can_use(src))
		to_chat(src, SPAN_WARNING("You cannot use the emote '[act]'. Type <b>say *help</b> for a list of usable emotes."))
		return

	if(m_type != use_emote.message_type && use_emote.conscious && stat != CONSCIOUS)
		return

	if(use_emote.message_type == AUDIBLE_MESSAGE && is_muzzled())
		var/muffle_message = use_emote.emote_message_muffled || "makes a muffled sound."
		// RS Edit Start: Name colors (Lira, February 2026)
		var/muffled_name_display = "\The [src]"
		var/mob/muffled_name_color_source = get_true_identity_name_color_source(src, "[src]")
		var/muffled_name = format_chat_name(muffled_name_color_source, muffled_name_display, TRUE)
		audible_message("[muffled_name] [muffle_message]", runemessage = "[muffle_message]")
		// RS Edit End
		return

	next_emote = world.time + use_emote.emote_delay
	use_emote.do_emote(src, message)
	for (var/obj/item/weapon/implant/I in src)
		if (I.implanted)
			I.trigger(act, src)

#undef EMOTE_REFRESH_SPAM_COOLDOWN

/mob/proc/format_emote(var/emoter = null, var/message = null)
	var/pretext
	var/subtext
	var/nametext
	var/end_char
	var/start_char
	var/name_anchor

	if(!message || !emoter)
		return

	message = html_decode(message)

	name_anchor = findtext(message, "*")
	if(name_anchor > 0) // User supplied emote with visible_emote token (default ^)
		pretext = copytext(message, 1, name_anchor)
		subtext = copytext(message, name_anchor + 1, length(message) + 1)
	else
		// No token. Just the emote as usual.
		subtext = message

	// Oh shit, we got this far! Let's see... did the user attempt to use more than one token?
	if(findtext(subtext, "*"))
		// abort abort!
		to_chat(emoter, SPAN_WARNING("You may use only one \"["*"]\" symbol in your emote."))
		to_chat(emoter, SPAN_WARNING(message))
		return

	if(pretext)
		// Add a space at the end if we didn't already supply one.
		end_char = copytext(pretext, length(pretext), length(pretext) + 1)
		if(end_char != " ")
			pretext += " "

	// Grab the last character of the emote message.
	end_char = copytext(subtext, length(subtext), length(subtext) + 1)
	if(!(end_char in list(".", "?", "!", "\"", "-", "~"))) // gotta include ~ for all you fucking weebs
		// No punctuation supplied. Tack a period on the end.
		subtext += "."

	// Add a space to the subtext, unless it begins with an apostrophe or comma.
	if(subtext != ".")
		// First, let's get rid of any existing space, to account for sloppy emoters ("X, ^ , Y")
		subtext = trim_left(subtext)
		start_char = copytext(subtext, 1, 2)
		if(start_char != "," && start_char != "'")
			subtext = " " + subtext

	pretext = capitalize(html_encode(pretext))
	nametext = html_encode(nametext)
	subtext = html_encode(subtext)
	// RS Edit Start: Name colors (Lira, February 2026)
	var/emoter_display_name = "[emoter]"
	var/atom/emoter_name_color_source = emoter
	if(ismob(emoter))
		var/mob/M = emoter
		emoter_name_color_source = get_true_identity_name_color_source(M, emoter_display_name)
	nametext = format_chat_name(emoter_name_color_source, emoter_display_name, TRUE)
	// RS Edit End
	return list("pretext" = pretext, "nametext" = nametext, "subtext" = subtext)

/mob/proc/custom_emote(var/m_type = VISIBLE_MESSAGE, var/message, var/range = world.view)

	if(usr && stat)
		// RS Add Start: Echo message when unconscious (Lira, January 2026)
		if(stat == UNCONSCIOUS && message)
			var/safe_message = sanitize(message, max_length = MAX_MESSAGE_LEN)
			to_chat(src, safe_message)
			to_chat(src, "<span class='warning'>^ You are unconscious and cannot emote; your message was not sent. ^</span>")
		else
			to_chat(src, "You are unable to emote.")
		return
		// RS Add End

	if(!use_me && usr == src)
		to_chat(src, "You are unable to emote.")
		return

	var/input
	if(!message)
		input = sanitize(tgui_input_text(src,"Choose an emote to display."))
	else
		input = message

	var/list/formatted
	var/runemessage
	// RS Add Start: Name colors (Lira, February 2026)
	var/emote_display_name = "[src]"
	var/mob/emote_name_color_source = get_true_identity_name_color_source(src, emote_display_name)
	// RS Add End
	if(input)
		formatted = format_emote(src, message)
		if(!islist(formatted))
			return
		message = formatted["pretext"] + formatted["nametext"] + formatted["subtext"]
		runemessage = formatted["subtext"]
		// This is just personal preference (but I'm objectively right) that custom emotes shouldn't have periods at the end in runechat
		runemessage = replacetext(runemessage,".","",length(runemessage),length(runemessage)+1)
	else
		return

	if(input)
		log_emote(message,src) //Log before we add junk
		message = "<span class='emote'>[format_chat_name(emote_name_color_source, emote_display_name, TRUE)] [input]</span>" // RS Edit: Name colors (Lira, February 2026)
	else
		return

	if(message)
		message = encode_html_emphasis(message)

		var/ourfreq = null
		if(isliving(src))
			var/mob/living/L = src
			if(L.voice_freq > 0 )
				ourfreq = L.voice_freq


		// Hearing gasp and such every five seconds is not good emotes were not global for a reason.
		// Maybe some people are okay with that.
		var/turf/T = get_turf(src)

		if(!T) return
		if(client)
			playsound(T, pick(emote_sound), 25, TRUE, falloff = 1 , is_global = TRUE, frequency = ourfreq, ignore_walls = FALSE, preference = /datum/client_preference/emote_sounds)

		var/list/in_range = get_mobs_and_objs_in_view_fast(T,range,2,remote_ghosts = client ? TRUE : FALSE, include_speech_only_listeners = FALSE) // RS Edit: Listening Object Registry (Lira, December 2026)
		var/list/m_viewers = in_range["mobs"]
		var/list/o_viewers = in_range["objs"]
		// RS Add: Persistent memory system (Lira, May 2026)
		if(isliving(src))
			var/mob/living/emoter = src
			record_character_memory_recipients(emoter, m_viewers, "me", -1, FALSE, m_type, TRUE, FALSE, character_memory_source_known_contained_recipients(emoter))

		for(var/mob/M as anything in m_viewers)
			spawn(0) // It's possible that it could be deleted in the meantime, or that it runtimes.
				if(M)
					if(isobserver(M))
						message = "<span class='emote'>[format_chat_name(emote_name_color_source, emote_display_name, TRUE)] ([ghost_follow_link(src, M)]) [input]</span>" // RS Edit: Name colors (Lira, February 2026)
					//RSEdit start: Ports CHOMPStation PR4296 || If you are in the same tile, right next to, or being held by a person doing an emote, you should be able to see it while blind
					if(m_type != AUDIBLE_MESSAGE && (src.Adjacent(M) || (istype(src.loc, /obj/item/weapon/holder) && src.loc.loc == M)))
						M.show_message(message)
					else
						M.show_message(message, m_type)
					//RSEdit end
					M.create_chat_message(src, "[runemessage]", FALSE, list("emote"), (m_type == AUDIBLE_MESSAGE))
					if(isliving(M))
						var/mob/living/L = M
						if(L.ai_holder)
							var/datum/ai_holder/AI = L.ai_holder
							AI.on_hear_emote(src, message)

		for(var/obj/O as anything in o_viewers)
			spawn(0)
				if(O)
					O.see_emote(src, message, m_type)



// Specific mob type exceptions below.
/mob/living/silicon/ai/emote(var/act, var/type, var/message)
	var/obj/machinery/hologram/holopad/T = src.holo
	if(T && T.masters[src]) //Is the AI using a holopad?
		src.holopad_emote(message)
	else //Emote normally, then.
		..()

/mob/living/verb/emote_beyond(message as message)	//I could have put this into any other file but right here will do, now even the stars will know your sin
	set name = "Emote Beyond"
	set desc = "Emote to those beyond the ship!"
	set category = "IC"

	if(client.prefs.muted & MUTE_IC)
		to_chat(src, "<span class='warning'>You cannot speak in IC (muted).</span>")
		return
	if (!message)
		message = tgui_input_text(src, "Type a message to emote.","Emote Beyond")
	message = sanitize_or_reflect(message,src)
	if (!message)
		return
	if (stat == DEAD)
		return say_dead(message)
	var/obj/effect/overmap/visitable/ship/s = get_overmap_sector(z)
	if(!s || !istype(s, /obj/effect/overmap/visitable/ship))
		to_chat(src, "<span class='warning'>You can't do that here.</span>")
		return

	log_subtle(message,src)
	// RS Edit Start: Name colors (Lira, February 2026)
	var/subtle_display_name = "[src]"
	var/mob/subtle_name_color_source = get_true_identity_name_color_source(src, subtle_display_name)
	message = "<span class='emote_subtle'>[format_chat_name(subtle_name_color_source, subtle_display_name, TRUE)] <I>[message]</I></span>"
	// RS Edit End
	message = "<B>(From within \the [s]) </B>" + message
	message = encode_html_emphasis(message)

	var/undisplayed_message = "<span class='emote'>[format_chat_name(subtle_name_color_source, subtle_display_name, TRUE)] <I>does something too subtle for you to see.</I></span>" // RS Edit: Name colors (Lira, February 2026)
	var/list/vis = get_mobs_and_objs_in_view_fast(get_turf(s),1,2)
	var/list/vis_mobs = vis["mobs"]
	vis_mobs |= src
	for(var/mob/M as anything in vis_mobs)
		if(isnewplayer(M))
			continue
		if(isobserver(M) && !is_preference_enabled(/datum/client_preference/whisubtle_vis) && !M.client?.holder)
			spawn(0)
				M.show_message(undisplayed_message, 2)
		else
			spawn(0)
				M.show_message(message, 2)
				if(M.is_preference_enabled(/datum/client_preference/subtle_sounds))
					M << sound('sound/talksounds/subtle_sound.ogg', volume = 50)
