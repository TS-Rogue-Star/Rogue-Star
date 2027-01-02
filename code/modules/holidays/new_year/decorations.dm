#define FLICKER_CD_MAX 5
#define FLICKER_CD_MIN 4

/obj/item/decoration/new_year
	desc = "Winter is coming!"
	icon = 'icons/holidays/new_year/decorations.dmi'
	icon_state = "santa"
	layer = 4.1

/obj/item/decoration/new_year/attack_hand(mob/user)
	var/choice = alert(user, "Do you want to take \the [src]?", "Take decoration", "Yes", "Cancel")
	if(choice == "Yes" && get_dist(src, user) <= 1)
		..()

/obj/item/decoration/new_year/afterattack(atom/target, mob/user, proximity, params)
	if(!proximity)
		return
	if(istype(target, /turf/simulated/wall))
		user.drop_from_inventory(src, target)

// Garland
/obj/item/decoration/garland/new_year
	desc = "Beautiful lights! Shinee!"
	icon = 'icons/holidays/new_year/decorations.dmi'
	icon_state = "garland_1"
	light_colors = list("#ff0000", "#6111ff", "#ffa500", "#44faff")
	random = TRUE
	variations = 3
	var/on = TRUE
	var/brightness = 4

/obj/item/decoration/garland/new_year/Initialize(mapload)
	. = ..()
	update_garland()

/obj/item/decoration/garland/new_year/proc/update_garland()
	if(on)
		icon_state = "[icon_state_off]_on"
		set_light(brightness, 1, current_color)
	else
		icon_state = icon_state_off
		set_light(0)
	update_icon()

/obj/item/decoration/garland/new_year/update_icon()
	cut_overlays()
	if(on)
		icon_state = "[icon_state_off]_on"
		if(glow_icon_state)
			var/mutable_appearance/glow = mutable_appearance(icon, glow_icon_state)
			glow.plane = PLANE_LIGHTING_ABOVE
			if(current_color)
				glow.color = current_color
			add_overlay(glow)
	else
		icon_state = icon_state_off

/obj/item/decoration/garland/new_year/attack_self(mob/user)
	. = ..()
	if(do_after(user, 5, target = src))
		toggle(user)

/obj/item/decoration/garland/new_year/verb/toggle_verb()
	set name = "Toggle garland"
	set category = "Object"
	set src in view(1)
	toggle(usr)

/obj/item/decoration/garland/new_year/proc/toggle(mob/user)
	if(!isliving(user))
		return
	on = !on
	user.visible_message(
		"<span class='notice'>[user] turns \the [src] [on ? "on" : "off"].</span>",
		"<span class='notice'>You turn \the [src] [on ? "on" : "off"].</span>"
	)
	update_garland()

/obj/item/decoration/garland/new_year/long
	icon_state = "garland_1"
	icon_state_off = "garland_1"
	glow_icon_state = "garland_1_lights"
	random = FALSE

/obj/item/decoration/garland/new_year/medium
	icon_state = "garland_2"
	icon_state_off = "garland_2"
	glow_icon_state = "garland_2_lights"
	random = FALSE

/obj/item/decoration/garland/new_year/short
	icon_state = "garland_3"
	icon_state_off = "garland_3"
	glow_icon_state = "garland_3_lights"
	random = FALSE

// Tinsels
/obj/item/decoration/tinsel/new_year
	desc = "What's this? What's this? There's color everywhere!"
	icon = 'icons/holidays/new_year/tinsel.dmi'
	icon_state = "1"
	layer = 4.1
	variations = 20
	random = TRUE

/obj/item/decoration/tinsel/new_year/attack_self(mob/user)
	. = ..()
	set_dir(turn(dir, -90))

/obj/item/decoration/tinsel/new_year/socks
	icon_state = "1"
	random = FALSE

/obj/item/decoration/tinsel/new_year/snowmen
	icon_state = "2"
	random = FALSE

/obj/item/decoration/tinsel/new_year/pines
	icon_state = "3"
	random = FALSE

/obj/item/decoration/tinsel/new_year/stars
	icon_state = "4"
	random = FALSE

/obj/item/decoration/tinsel/new_year/balls
	icon_state = "5"
	random = FALSE

// Snowflakes
/obj/item/decoration/new_year/snowflake
	name = "snowflake"
	desc = "Snowflakes from very soft and pleasant to touch material."
	icon_state = "snowflakes_1"

/obj/item/decoration/new_year/snowflake/Initialize(mapload)
	. = ..()
	icon_state = "snowflakes_[rand(1, 4)]"

// Snowman head
/obj/item/decoration/new_year/snowman
	name = "snowman head"
	desc = "Snowman head, which looks right into your soul."
	icon_state = "snowman"

/particles/confetti
	width = 256
	height = 256
	count = 60
	spawning = 60
	lifespan = 22
	fade = 8
	friction = 0.14
	gravity = list(0, -0.6, 0)
	scale = generator("vector", list(2, 1), list(4, 3), UNIFORM_RAND)
	rotation = generator("num", 0, 360)
	spin = generator("num", -18, 18)
	color = generator("num", 0, 1)
	gradient = list(0, "#ff2a2a", 0.2, "#ffd92a", 0.4, "#2aff4b", 0.6, "#2ac8ff", 0.8, "#d92aff", 1, "#ff2a8a")

// Временный эффект-держатель для частиц
/obj/effect/confetti_burst
	name = "confetti"
	mouse_opacity = 0
	anchored = TRUE
	layer = 4

/obj/effect/confetti_burst/Initialize(mapload, vx = 0, vy = 10)
	. = ..()
	var/particles/confetti/P = new()
	P.velocity = generator("vector", list(vx - 5, vy - 5), list(vx + 5, vy + 5), UNIFORM_RAND)
	particles = P
	addtimer(CALLBACK(src, PROC_REF(stop_spawning)), 0.2 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(cleanup)), 3 SECONDS)

/obj/effect/confetti_burst/proc/stop_spawning()
	if(particles)
		particles.spawning = 0

/obj/effect/confetti_burst/proc/cleanup()
	qdel(src)

// Cracker
/obj/item/weapon/cracker
	name = "cracker"
	desc = "A tube with a spring at the bottom, filled with confetti."
	icon = 'icons/holidays/new_year/decorations.dmi'
	icon_state = "cracker_0"
	w_class = ITEMSIZE_TINY
	var/used = FALSE

/obj/item/weapon/cracker/afterattack(atom/target, mob/user, proximity, params)
	if(used)
		return

	var/turf/L = get_turf(src)
	var/turf/T = get_turf(target)

	var/dx = T ? (T.x - L.x) : 0
	var/dy = T ? (T.y - L.y) : 1
	var/dist = sqrt(dx * dx + dy * dy)
	var/vx = 0
	var/vy = 10
	if(dist > 0)
		vx = (dx / dist) * 12
		vy = (dy / dist) * 12

	new /obj/effect/confetti_burst(L, vx, vy)

	playsound(src, 'sound/effects/snap.ogg', 50, 1)
	user.visible_message(
		"<span class='notice'>[user] pops \the [src], showering the area with confetti!</span>",
		"<span class='notice'>You pop \the [src]!</span>"
	)

	used = TRUE
	update_icon()

/obj/item/weapon/cracker/update_icon()
	icon_state = "cracker_[used]"

// Wreath
/obj/item/decoration/new_year/wreath
	name = "christmas wreath"
	desc = "Merry Christmas!"
	icon_state = "wreath"

// Xmas tree
/obj/item/device/flashlight/lamp/fir/special
	name = "present xmas tree"
	desc = "Hello, happy holidays, we have got presents..."
	density = TRUE
	plane = MOB_PLANE
	layer = ABOVE_MOB_LAYER
	var/gifts_dealt = 0
	var/flicker_raising = FALSE
	var/light_flicker = 5
	var/list/gift_recipients = list()

/obj/item/device/flashlight/lamp/fir/special/Initialize(mapload)
	. = ..()
	var/matrix/M = matrix()
	M.Scale(1.8, 1.6) // (ширина, высота) — чем больше числа, тем выше ёлка
	transform = M
	START_PROCESSING(SSobj, src)

/obj/item/device/flashlight/lamp/fir/special/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/device/flashlight/lamp/fir/special/process()
	if(!on)
		STOP_PROCESSING(SSobj, src)
		return

	if(light_flicker >= FLICKER_CD_MAX)
		flicker_raising = FALSE
	else if(light_flicker <= FLICKER_CD_MIN)
		flicker_raising = TRUE

	var/new_color = pick("#39ff49", "#ff2f2f", "#248aff", "#fffa18")
	light_flicker += flicker_raising ? 1 : -1
	set_light(light_flicker, 1, new_color)

/obj/item/device/flashlight/lamp/fir/special/attack_self(mob/user)
	. = ..()
	if(on)
		START_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSobj, src)

/obj/item/device/flashlight/lamp/fir/special/examine(mob/user)
	. = ..()
	if(!gifts_dealt || ((world.time - gifts_dealt) > 5000))
		. += "<span class='notice'>Looks like there is something stuck between the branches... Have you been a good boy this year?</span>"
	. += "<span class='notice'>You can place a wrapped item here as a gift to someone special.</span>"

/obj/item/device/flashlight/lamp/fir/special/attackby(obj/item/I, mob/user, params)
	if(I.is_wrench())
		return ..()
	if(istype(I, /obj/item/weapon/gift))
		var/obj/item/weapon/gift/present = I
		var/recipient = sanitize(input(user, "Who is that present for? Write a name (Do it right):", "Gift") as text|null)
		var/sender = sanitize(input(user, "Enter your name:", "Gift") as text|null)
		if(src && recipient && sender && present && get_dist(src, user) <= 1)
			gift_recipients[present] = html_decode(recipient)
			present.desc += " There is a tag on it: 'For [recipient], from [sender]'."
			user.drop_from_inventory(present, src)
			user.visible_message(
				"[user] gently puts a gift under \the [src].",
				"<span class='notice'>You gently put a gift under \the [src].</span>"
			)
		return
	return ..()

/obj/item/device/flashlight/lamp/fir/special/attack_hand(mob/user)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	var/how_many_gifts = 0
	var/obj/item/weapon/gift/choosen_gift
	for(var/obj/item/weapon/gift/present in contents)
		if(H.real_name && gift_recipients[present] == H.real_name)
			how_many_gifts++
			choosen_gift = present
	if(how_many_gifts && choosen_gift)
		gift_recipients -= choosen_gift
		to_chat(user, "<span class='notice'>Looks like there is [how_many_gifts] gifts for you under the tree!</span>")
		visible_message(
			"<span class='notice'>[H] takes a gift from \the [src].</span>",
			"<span class='notice'>You take a gift from \the [src].</span>"
		)
		choosen_gift.forceMove(H.loc)
		user.put_in_hands(choosen_gift)
	else
		shake()

/obj/item/device/flashlight/lamp/fir/special/verb/shake()
	set name = "Shake tree"
	set category = "Object"
	set src in view(1)

	var/mob/living/carbon/C = usr
	if(!iscarbon(C))
		return

	if(!gifts_dealt || ((world.time - gifts_dealt) > 5000))
		C.visible_message(
			"<span class='notice'>[C] shakes [src].</span>",
			"<span class='notice'>You shake [src].</span>"
		)

		var/bad_boy = 0
		if(job_master)
			for(var/datum/job/job in job_master.occupations)
				if(jobban_isbanned(C, job.title))
					bad_boy += 1

		if(!bad_boy)
			to_chat(C, "<span class='notice'>You understand that this year you were a good boy!</span>")
			C.adjustBruteLoss(-1)
			C.adjustToxLoss(-1)
			C.adjustFireLoss(-1)
		else if(bad_boy >= 5)
			to_chat(C, "<span class='notice'>You understand that this year you were a bad boy!</span>")
			C.adjustBruteLoss(10)
			C.adjustToxLoss(10)
			C.adjustFireLoss(10)

		var/turf/drop_turf = get_step(src, SOUTH)
		if(!drop_turf || drop_turf.density)
			drop_turf = loc

		for(var/i in 1 to 3)
			new /obj/item/weapon/present(drop_turf)
		if(prob(10))
			for(var/i in 1 to 3)
				new /obj/item/weapon/present/special(drop_turf)
		else
			for(var/i in 1 to 3)
				new /obj/item/weapon/present(drop_turf)
		gifts_dealt = world.time
	else
		C.visible_message(
			"<span class='notice'>[C] shakes [src].</span>",
			"<span class='notice'>You shake [src] but nothing happens. Have patience!</span>"
		)

// Small fir
/obj/item/device/flashlight/lamp/fir_small
	name = "small fir"
	desc = "A small Christmas tree."
	icon = 'icons/holidays/new_year/decorations.dmi'
	icon_state = "small_christmas_tree"
	light_range = 2
	light_power = 0.6
	var/list/light_colors = list("#ff0000", "#6111ff", "#ffa500", "#44faff")
	var/glow_icon_state = "small_christmas_tree_lights"

/obj/item/device/flashlight/lamp/fir_small/Initialize(mapload)
	. = ..()
	light_color = pick(light_colors)
	update_icon()

/obj/item/device/flashlight/lamp/fir_small/update_brightness(var/mob/user = null)
	. = ..()
	if(!(icon_state in icon_states(icon)))
		icon_state = initial(icon_state)
	update_icon()

/obj/item/device/flashlight/lamp/fir_small/update_icon()
	. = ..()
	if(!(icon_state in icon_states(icon)))
		icon_state = initial(icon_state)
	cut_overlays()
	if(on && glow_icon_state)
		var/mutable_appearance/glow = mutable_appearance(icon, glow_icon_state)
		glow.plane = PLANE_LIGHTING_ABOVE
		if(light_color)
			glow.color = light_color
		add_overlay(glow)

/particles/sparkler_sparks
	width = 64
	height = 64
	count = 45
	spawning = 15
	lifespan = 6
	fade = 3
	position = generator("circle", 0, 2, NORMAL_RAND)
	velocity = generator("circle", 1.5, 5.5, UNIFORM_RAND)
	gravity = list(0, -0.4, 0)
	scale = generator("num", 1, 2)
	color = generator("num", 0, 1)
	gradient = list(0, "#ffffff", 0.3, "#fff4a3", 0.7, "#ffae22", 1, "#ff5500")

// Эффект-держатель искр
/obj/effect/sparkler_glow
	name = "sparkler sparks"
	mouse_opacity = 0
	plane = PLANE_LIGHTING_ABOVE
	layer = FLY_LAYER

/obj/effect/sparkler_glow/Initialize(mapload)
	. = ..()
	particles = new /particles/sparkler_sparks()

// Sparkler
/obj/item/weapon/sparkler
	name = "sparkler"
	desc = "Merry, merry, merry Christmas time - Makes all your dreams come true."
	icon = 'icons/holidays/new_year/decorations.dmi'
	icon_state = "sparkler_0"
	w_class = ITEMSIZE_TINY
	var/used = FALSE
	var/lit = FALSE
	var/obj/effect/sparkler_glow/spark_effect
	var/atom/movable/effect_holder

/obj/item/weapon/sparkler/Destroy()
	detach_sparks()
	QDEL_NULL(spark_effect)
	lit = FALSE
	set_light(0)
	return ..()

/obj/item/weapon/sparkler/proc/attach_sparks(atom/movable/target)
	detach_sparks()
	if(!spark_effect || !target)
		return
	effect_holder = target
	effect_holder.vis_contents += spark_effect

/obj/item/weapon/sparkler/proc/detach_sparks()
	if(effect_holder && spark_effect)
		effect_holder.vis_contents -= spark_effect
	effect_holder = null

/obj/item/weapon/sparkler/attack_self(mob/user)
	if(used)
		return

	used = TRUE
	lit = TRUE
	set_light(2, 1, "#ffdd88")
	playsound(src, 'sound/items/matchstick_light.ogg', 50, 1)
	user.visible_message(
		"<span class='notice'>[user] lights \the [src]!</span>",
		"<span class='notice'>You light \the [src]!</span>"
	)

	spark_effect = new /obj/effect/sparkler_glow(src)
	attach_sparks(ismob(loc) ? loc : src)

	addtimer(CALLBACK(src, PROC_REF(stop_sparkler)), 30 SECONDS)

/obj/item/weapon/sparkler/pickup(mob/user)
	. = ..()
	if(lit && spark_effect)
		attach_sparks(user)

/obj/item/weapon/sparkler/dropped(mob/user)
	. = ..()
	if(lit && spark_effect)
		attach_sparks(src)

/obj/item/weapon/sparkler/proc/stop_sparkler()
	lit = FALSE
	set_light(0)
	icon_state = "sparkler_1"
	if(spark_effect?.particles)
		spark_effect.particles.spawning = 0
	addtimer(CALLBACK(src, PROC_REF(cleanup_sparks)), 1 SECOND)

/obj/item/weapon/sparkler/proc/cleanup_sparks()
	detach_sparks()
	QDEL_NULL(spark_effect)

#undef FLICKER_CD_MAX
#undef FLICKER_CD_MIN
