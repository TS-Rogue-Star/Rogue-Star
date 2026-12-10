//////////////////////////////////////////////////////////////////////////////
// Updated by Lira for Rogue Star December 2026: Crayon Drawing Persistence //
//////////////////////////////////////////////////////////////////////////////

/obj/effect/decal/cleanable/crayon
	name = "rune"
	desc = "A rune drawn in crayon."
	icon = 'icons/obj/rune.dmi'
	plane = DIRTY_PLANE
	layer = DIRTY_LAYER
	anchored = TRUE
	// RS Add Start: Crayon Drawing Persistence (Lira, December 2026)
	var/drawing_state
	var/main_color
	var/shade_color
	var/map_drawing = FALSE
	// RS Add End

// RS Edit: Crayon Drawing Persistence (Lira, December 2026)
/obj/effect/decal/cleanable/crayon/New(location, main = "#FFFFFF", shade = "#000000", drawtype = "rune", _age = 0)
	..(location, _age)
	loc = location

	name = drawtype
	desc = "A [drawtype] drawn in crayon."

	switch(drawtype)
		if("rune")
			drawtype = "rune[rand(1,6)]"
		if("graffiti")
			drawtype = pick("amyjon","face","matt","revolution","engie","guy","end","dwarf","uboa")

	setDrawing(drawtype, main, shade)
	add_hiddenprint(usr)

// RS Add: Crayon Drawing Persistence (Lira, December 2026)
/obj/effect/decal/cleanable/crayon/Initialize(mapload, _age)
	map_drawing = mapload
	return ..()

// RS Edit: Crayon Drawing Persistence (Lira, December 2026)
/obj/effect/decal/cleanable/crayon/proc/setDrawing(state, main, shade)
	drawing_state = state
	main_color = main
	shade_color = shade

	var/icon/mainOverlay = new/icon('icons/effects/crayondecal.dmi', drawing_state, 2.1)
	var/icon/shadeOverlay = new/icon('icons/effects/crayondecal.dmi', "[drawing_state]s", 2.1)
	mainOverlay.Blend(main_color, ICON_ADD)
	shadeOverlay.Blend(shade_color, ICON_ADD)

	cut_overlays()
	add_overlay(mainOverlay)
	add_overlay(shadeOverlay)
