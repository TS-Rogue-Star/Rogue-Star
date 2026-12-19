//RS FILE
/mob/living/simple_mob/hostile/singer
	name = "The Singer"
	desc = "It's her..."
	icon = 'icons/rogue-star/mobx64.dmi'
	icon_state = "singer"
	icon_dead = "seething_dead"

	faction = "holiday"
	load_owner = "seriouslydontsavethis"

	movement_cooldown = -3
	melee_damage_lower = 1
	melee_damage_upper = 2
	attack_sound = 'sound/effects/screech.ogg'
	attacktext = list("sings at")

	projectiletype = /obj/item/projectile/snowball
	projectilesound = 'sound/effects/screech.ogg'
	projectile_dispersion = 5
	projectile_accuracy = 0
	reload_max = 7
	reload_count = 7
	needs_reload = TRUE
	ranged_attack_delay = 0.5 SECONDS
	base_attack_cooldown = 10

	maxHealth = 4000
	health = 4000
	armor = list(
		"melee" = 0,
		"bullet" = 0,
		"laser" = 0,
		"energy" = 0,
		"bomb" = 0,
		"bio" = 0,
		"rad" = 0)

	armor_soak = list(
		"melee" = 0,
		"bullet" = 0,
		"laser" = 0,
		"energy" = 0,
		"bomb" = 0,
		"bio" = 0,
		"rad" = 0
		)

	minbodytemp = -1
	maxbodytemp = 9999
	heat_damage_per_tick = 3
	cold_damage_per_tick = 0
	min_oxy = 0
	max_oxy = 0
	min_tox = 0
	max_tox = 0
	min_co2 = 0
	max_co2 = 0
	min_n2 = 0
	max_n2 = 0
	unsuitable_atoms_damage = 0

	ai_holder_type = /datum/ai_holder/simple_mob/ranged/aggressive/holiday_boss
	particles = new/particles/weather/snowfall/blizzard/core
	special_attack_cooldown = 20 SECONDS
	special_attack_min_range = 0
	special_attack_max_range = 8
	pixel_x = -16
	default_pixel_x = -16
	pixel_y = -10
	default_pixel_y = -10
	var/teleport_charge = 0
	var/last_health = 0
	var/phase = 1

/mob/living/simple_mob/hostile/singer/Initialize()
	. = ..()
	update_icon()
	last_health = maxHealth
	particles.spawning = 0

/mob/living/simple_mob/hostile/singer/death(deathmessage = "is sealed away in ice!")
	. = ..()
	particles.spawning = 0
	update_icon()
	var/obj/structure/snowgrave/sg = new (get_turf(src))
	sg.particles = new/particles/weather/snowfall/tile
	sg.particles.spawning = 0.25
	sg.density = TRUE
	sg.visible_message(SPAN_OCCULT("\The [src] is sealed away in ice!!!"), runemessage = "! ! !")
	qdel(src)

/mob/living/simple_mob/hostile/singer/updatehealth()
	. = ..()
	assess_phase()

/mob/living/simple_mob/hostile/singer/proc/assess_phase()
	var/current_phase = phase
	var/current_percent = round((health / maxHealth) * 100)
	if(particles)
		if(stat)
			particles.spawning = 0
		if(health < last_health)
			particles.spawning = 100 - current_percent

	switch(current_percent)
		if(80 to INFINITY)
			phase = 1
		if(50 to 79)
			phase = 2
		if(25 to 49)
			phase = 3
		if(0 to 24)
			phase = 4

	if(current_phase == phase)
		return
	log_and_message_admins(span_alert("[src] has entered phase [phase]."))
	switch(phase)
		if(1)
			special_attack_cooldown = 30 SECONDS
		if(2)
			special_attack_cooldown = 25 SECONDS
			movement_cooldown = 6
			if(!ai_holder)
				return
			if(istype(ai_holder, /datum/ai_holder/simple_mob/ranged/aggressive))
				var/datum/ai_holder/simple_mob/ranged/aggressive/ai = ai_holder
				ai.approach = TRUE
		if(3)
			special_attack_cooldown = 20 SECONDS
			movement_cooldown = 3
		if(4)
			special_attack_cooldown = 10 SECONDS
			movement_cooldown = -1
			projectiletype = /obj/item/projectile/forcebolt
			reload_count = 2
			ranged_attack_delay = 3 SECONDS

/mob/living/simple_mob/hostile/singer/update_icon()
	. = ..()
	cut_overlays()
	if(stat)
		return
	var/image/our_overlay = image(icon,null,icon_state)
	our_overlay.color = color
	our_overlay.plane = PLANE_LIGHTING_ABOVE
	our_overlay.layer = MOB_LAYER
	our_overlay.appearance_flags = RESET_COLOR|KEEP_APART|PIXEL_SCALE
	add_overlay(our_overlay)

/mob/living/simple_mob/hostile/singer/Life()
	. = ..()
	if(stat)
		return
	if(!isturf(src.loc))
		holiday_teleport(get_turf(src.loc))
	for(var/mob/living/L in oviewers(world.view, src))
		if(!isliving(L))
			continue
		if(L.faction == faction)
			continue
		sing(L)

	if(!ai_holder)
		return
	if(ai_holder.stance == STANCE_IDLE)
		return
	if(phase > 1 && teleport_charge >= 50)
		holiday_teleport()
	teleport_charge ++

/mob/living/simple_mob/hostile/singer/proc/sing(var/mob/living/L)
	if(stat)
		return
	if(!L)
		return
	if(!isliving(L))
		return
	if(L.stat)
		return
	var/max = 55 - (phase * 5)
	var/chancetime = rand(1,max)
	if(chancetime > 15)
		return
	switch(chancetime)
		if(1)
			var/throwdir = get_dir(src,L)
			L.throw_at(get_edge_target_turf(L, throwdir),5,10)
			L.adjustEtherDamage(25)
		if(2 to 5)
			var/throwdir = get_dir(src,L)
			L.throw_at(get_edge_target_turf(L, throwdir),2,10)
			L.adjustEtherDamage(10)
		if(5 to 15)
			L.adjustEtherDamage(1)

/mob/living/simple_mob/hostile/singer/proc/holiday_spawn(var/turf/where)
	if(prob(25))
		new /obj/effect/falling_effect/holiday_elf/ranged(get_turf(src))
	else
		if(!where)
			where = get_turf(src)
		if(!isturf(where))
			where = get_turf(where)
		new /obj/effect/falling_effect/holiday_elf(where)

/mob/living/simple_mob/hostile/singer/proc/holiday_teleport(var/destination)
	if(stat)
		return
	teleport_charge = 0
	var/turf/where
	if(!destination)
		var/list/potential = list()
		for(var/mob/M in oviewers(world.view, src))
			if(!isliving(M))
				continue
			if(M.stat)
				continue
			if(M.faction == faction)
				continue
			potential += M
		if(potential.len <= 0)
			return
		var/mob/living/thing = pick(potential)
		if(!isliving(thing))
			return
		where = get_turf(thing)
	else
		where = get_turf(destination)
	if(!where)
		return
	holiday_trap(where)
	forceMove(where)
	if(ai_holder)
		ai_holder.lose_target()

/mob/living/simple_mob/hostile/singer/proc/holiday_trap(var/target)
	if(!target)
		return
	var/turf/T = get_turf(target)
	if(!T)
		return
	var/list/viable = list()
	for(var/mob/living/L in T.contents)
		if(!isliving(L))
			continue
		if(L.faction == faction)
			continue
		viable += L
	if(viable.len <= 0)
		return

	var/obj/structure/present/pr = new(T)
	for(var/mob/living/L in viable)
		L.AdjustStunned(3)
		L.AdjustWeakened(3)
		T.visible_message(SPAN_WARNING("\The [L] is sealed away inside of \the [pr]!!!"), runemessage = "M M P H! ! !")
		L.forceMove(pr)

/mob/living/simple_mob/hostile/singer/adjustBruteLoss(amount, include_robo)
	. = ..()
	if(amount > 0)
		teleport_charge += amount * 0.25

/mob/living/simple_mob/hostile/singer/adjustFireLoss(amount, include_robo)
	. = ..()
	if(amount > 0)
		teleport_charge += amount * 0.25

/mob/living/simple_mob/hostile/singer/do_special_attack(atom/A)
	if(prob(50))
		holiday_spawn(A)
	if(phase >= 2)
		if(prob(25))
			visible_message(span_alert("\The [src] lunges at \the [A]!!!"), runemessage = "! ! !")
			throw_at(A, 10, 10, spin = FALSE)
		if(prob(50))
			holiday_spawn(A)
	if(phase >= 3)
		if(prob(50))
			holiday_spawn(A)
	if(phase >= 4)
		if(prob(50))
			holiday_spawn(A)

/datum/ai_holder/simple_mob/ranged/aggressive/holiday_boss
	hostile = TRUE
	retaliate = TRUE
	can_flee = FALSE
	flee_when_dying = FALSE
	pointblank = FALSE
	approach = FALSE

/datum/ai_holder/holiday_boss
	hostile = TRUE
	retaliate = TRUE
	can_flee = FALSE
	flee_when_dying = FALSE

/obj/effect/falling_effect/holiday_elf
	falling_type = /mob/living/simple_mob/elf/hostile
	crushing = FALSE

/obj/effect/falling_effect/holiday_elf/ranged
	falling_type = /mob/living/simple_mob/elf/hostile/ranged

/mob/living/simple_mob/elf/hostile
	ai_holder_type = /datum/ai_holder/holiday_boss
	loot_list = list()

/mob/living/simple_mob/elf/hostile/death(deathmessage)
	. = ..()
	if(prob(25))
		new /obj/random/projectile/random(get_turf(src))

/mob/living/simple_mob/elf/hostile/ranged
	projectiletype = /obj/item/projectile/snowball
	projectile_dispersion = 30
	projectile_accuracy = -10
	reload_max = 2
	reload_count = 2
	needs_reload = TRUE
	ranged_attack_delay = 2 SECONDS

/obj/structure/present
	name = "present"
	desc = "The past is a memory, the future is a promise, and today is a present."
	icon = 'icons/obj/items.dmi'
	icon_state = "gift3"
	var/health = 25

/obj/structure/present/attack_hand(mob/user)
	. = ..()
	if(!isliving(user))
		return
	if(!Adjacent(user))
		return
	var/turf/T = get_turf(src)
	T.visible_message(SPAN_DANGER("\The [user] tears \the [src] open!"), runemessage = "R I I I I P")
	open()

/obj/structure/present/proc/open()
	var/turf/where = get_turf(src)
	for(var/atom/movable/thing in contents)
		thing.forceMove(where)

		if(ismob(thing))
			var/mob/M = thing
			if(M.client && M.client.eye == src)
				M.client.eye = M

	qdel(src)

/obj/structure/present/proc/attempt_escape(var/mob/living/L)
	L.setClickCooldown(L.get_attack_speed())

	var/turf/T = get_turf(src)
	if(prob(5))
		T.visible_message(SPAN_DANGER("\The [L] bursts out of \the [src]!!!"), runemessage = "R I I I I P")
		open()
	else
		health --
		if(health)
			T.visible_message(SPAN_DANGER("\The [src] wobbles as something moves within..."), runemessage = "M M P H")
		else
			T.visible_message(SPAN_DANGER("\The [L] bursts out of \the [src]!!!"), runemessage = "R I I I I P")
			open()

/obj/structure/present/container_resist(var/mob/living/L)
	attempt_escape(L)

/obj/structure/present/relaymove(mob/user, direction)
	if(!user.checkClickCooldown())
		return
	attempt_escape(user)

/datum/modifier/snowballed
	name = "Snowballed"
	desc = "The normal kind of snowballed, not the other kind."
	var/snow = 0
	var/frozen_counter = 10
	var/last_added_snow = 0

/datum/modifier/snowballed/New(new_holder, new_origin)
	. = ..()
	last_added_snow = world.time
	holder.throw_alert("snowballed", /obj/screen/alert/snowballed)
	RegisterSignal(holder, COMSIG_LIVING_RESIST, PROC_REF(resisted))
	add_snow()

/datum/modifier/snowballed/proc/add_snow()
	last_added_snow = world.time
	snow ++
	consider_snow()

/datum/modifier/snowballed/proc/remove_snow()
	snow --
	consider_snow()

/datum/modifier/snowballed/proc/consider_snow()
	if(snow >= 10)
		snow = 10
		slowdown = 100
		mob_overlay_icon = 'icons/rogue-star/miscx64.dmi'
		mob_overlay_state = "snowgrave"
		holder.SetStunned(10)
		holder.update_modifier_visuals()
		holder.visible_message(SPAN_DANGER("\The [holder] is frozen solid!!!"), SPAN_DANGER("You are frozen solid!!!"), runemessage = "! ! !")
	else if(snow >= 5)
		slowdown = 3
		mob_overlay_icon = 'icons/obj/weapons.dmi'
		mob_overlay_state = "snowball"
		holder.update_modifier_visuals()
	else if(snow > 3)
		slowdown = 1
	if(snow <= 0)
		expire()

/datum/modifier/snowballed/tick()
	if(snow < 10)
		if(last_added_snow + 5 SECONDS < world.time)
			remove_snow()
	else
		frozen_counter --
		if(frozen_counter <= 0)
			expire()

/datum/modifier/snowballed/proc/resisted()
	if(prob(10))
		holder.SetStunned(-10)
	if(prob(25))
		remove_snow()
	holder.visible_message(SPAN_DANGER("\The [holder] wiggles inside of the ice..."), SPAN_DANGER("You squirm inside of the ice..."), runemessage = ". . .")

/datum/modifier/snowballed/expire(silent)
	. = ..()
	holder.clear_alert("snowballed")
	holder.SetStunned(0)
	if(snow >= 10)
		holder.visible_message(SPAN_DANGER("\The [holder] cracks out of the ice!!!"), SPAN_DANGER("You free yourself from the ice!!!"), runemessage = "! ! !")


/obj/screen/alert/snowballed
	name = "Snowballed"
	desc = "The normal kind of snowballed, not the other kind..."
	icon = 'icons/obj/weapons.dmi'
	icon_state = "snowball"

/mob/living/proc/snowballed()
	var/datum/modifier/snowballed/mod = get_modifier_of_type(/datum/modifier/snowballed)
	if(mod)
		mod.add_snow()
	else
		add_modifier(/datum/modifier/snowballed)

/obj/item/projectile/snowball
	name = "snowball"
	desc = "Ball of snow."
	icon = 'icons/obj/weapons.dmi'
	icon_state = "snowball"
	hitsound = 'sound/rogue-star/bwom b.ogg'
	damage = 1
	check_armour = "melee"

/obj/item/projectile/snowball/Bump(atom/A)
	. = ..()
	if(.)
		if(isliving(A))
			var/mob/living/L = A
			L.snowballed()
