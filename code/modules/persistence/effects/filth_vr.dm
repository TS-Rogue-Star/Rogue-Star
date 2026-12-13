//////////////////////////////////////////////////////////////////////////////
// Updated by Lira for Rogue Star December 2026: Crayon Drawing Persistence //
//////////////////////////////////////////////////////////////////////////////

// RS Edit: Crayon Drawing Persistence (Lira, December 2026)
/datum/persistent/filth/CheckTokenSanity(var/list/token)
	if(!..() || (saves_dirt && !isnum(token["dirt"])))
		return FALSE
	if(!ispath(token["path"], /obj/effect/decal/cleanable/crayon))
		return TRUE
	var/static/list/crayon_states = icon_states('icons/effects/crayondecal.dmi')
	var/state = token["drawing_state"]
	return (state in crayon_states) && ("[state]s" in crayon_states) \
		&& istext(token["main_color"]) && length(token["main_color"]) \
		&& istext(token["shade_color"]) && length(token["shade_color"])

// RS Add: Crayon Drawing Persistence (Lira, December 2026)
/datum/persistent/filth/CheckTurfContents(turf/T, list/token)
	return ispath(token["path"], /obj/effect/decal/cleanable/crayon) || ..()

/datum/persistent/filth/CreateEntryInstance(var/turf/creating, var/list/token)
	var/_path = token["path"]
	if (isspace(creating) || iswall(creating) ||isopenspace(creating))
		return
	// RS Add Start: Crayon Drawing Persistence (Lira, December 2026)
	if(ispath(_path, /obj/effect/decal/cleanable/crayon))
		return restoreCrayon(creating, token)
	// RS Add End
	if (saves_dirt)
		new _path(creating, token["age"]+1, token["dirt"])
	else
		new _path(creating, token["age"]+1)

// RS Add: Crayon Drawing Persistence (Lira, December 2026)
/datum/persistent/filth/proc/restoreCrayon(turf/creating, list/token)
	var/restored_age = token["age"] + 1
	var/obj/effect/decal/cleanable/crayon/drawing
	if(token["map_drawing"])
		for(var/obj/effect/decal/cleanable/crayon/mapped in creating)
			if(mapped.map_drawing && mapped.age == 0 && mapped.name == token["name"])
				drawing = mapped
				break
	if(drawing)
		drawing.age = restored_age
		drawing.setDrawing(token["drawing_state"], token["main_color"], token["shade_color"])
	else
		var/drawing_path = token["path"]
		drawing = new drawing_path(creating, token["main_color"], token["shade_color"], token["drawing_state"], restored_age)
	drawing.map_drawing = !!token["map_drawing"]
	if(istext(token["name"]))
		drawing.name = token["name"]
	if(istext(token["desc"]))
		drawing.desc = token["desc"]

/datum/persistent/filth/proc/GetEntryDirt(var/atom/entry)
	var/turf/simulated/T = get_turf(entry)
	if (istype(T))
		return T.dirt
	return 0

/datum/persistent/filth/CompileEntry(var/atom/entry)
	. = ..()
	if (saves_dirt)
		LAZYADDASSOC(., "dirt", GetEntryDirt(entry))
	// RS Add Start: Crayon Drawing Persistence (Lira, December 2026)
	var/obj/effect/decal/cleanable/crayon/drawing = entry
	if(istype(drawing))
		.["drawing_state"] = drawing.drawing_state
		.["main_color"] = drawing.main_color
		.["shade_color"] = drawing.shade_color
		.["map_drawing"] = drawing.map_drawing
		.["name"] = drawing.name
		.["desc"] = drawing.desc
	// RS Add End
