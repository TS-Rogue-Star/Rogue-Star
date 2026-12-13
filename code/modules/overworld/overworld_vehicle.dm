//RS FILE

#define OWV_WALK	1
#define OWV_DRIVE	2
#define OWV_SPACE	3

var/global/list/every_overworld_vehicle = list()
var/global/list/Zs_with_active_overworld_vehicle = list()
/proc/recalc_overworld_vehicle_zs()
	Zs_with_active_overworld_vehicle.Cut()
	for(var/obj/overworld_vehicle/O in every_overworld_vehicle)
		Zs_with_active_overworld_vehicle |= O.z

/obj/overworld_vehicle
	name = "vehicle"
	desc = "I'm not driving I'm travelling!"
	icon = 'icons/rogue-star/overworld.dmi'
	icon_state = "pip"
	appearance_flags = TILE_BOUND|PIXEL_SCALE|KEEP_TOGETHER
	animate_movement = 0
	glide_size = 0

	var/ground_state = "pip"
	var/space_state = "pip"
	var/water_state = "pip"
	var/map_state = "pip"
	var/speed = 1							//We're basing our movement around 1 pixel!
	var/mob/living/driver					//The mob who's input we care about.
	var/list/passengers = list()			//All the player mobs we care about
	var/seats = 4							//How many players are allowed to ride
	var/list/mounts = list()				//All the mobs and vehicles that might be affecting our ability to get around
	var/list/cargo = list()					//All the cargo that we decided to bring
	var/list/turfpos = list(0,0)

	var/last_input							//The time of the last accepted input
	var/input_cooldown = 0.25 SECONDS		//How often we think about inputs we recieve
	var/list/input_momentum = list(0,0)		//What direction vector we will next process

	var/list/momentum = list(0,0)			//What direction vector are we currently moving in

	var/ground_accelleration = 1			//How many pixels per input we accellerate on the ground
	var/max_ground_momentum = 1				//How many pixels per process we are allowed to move on the ground
	var/water_accelleration = 0.1			//How many pixels per input we accellerate in the water
	var/max_water_momentum = 0.5			//How many pixels per process we are allowed to move in the water
	var/air_accelleration = 0				//How many pixels per input we accellerate in the air
	var/max_air_momentum = 5				//How many pixels per process we are allowed to move in the air
	var/space_accelleration = 0				//How many pixels per input we accellerate in space
	var/max_space_momentum = 10				//How many pixels per process we are allowed to move in space

	var/movement_mode = OWV_WALK			//Our current movement mode, determines how our inputs are interpretted and how our momentum is processed
	var/remote_controlled = FALSE			//If true our driver won't be in passengers
	var/on_map = FALSE						//If true it's on the OM, and may behave differently
	var/locked = FALSE
	var/health = 100
	var/max_health = 100
	var/energy = 100
	var/max_energy = 100

/obj/overworld_vehicle/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ATOM_ENTERING, /obj/overworld_vehicle/proc/consider_turf)
	every_overworld_vehicle |= src
	recalc_overworld_vehicle_zs()

/obj/overworld_vehicle/Destroy()
	every_overworld_vehicle -= src
	. = ..()
	recalc_overworld_vehicle_zs()

/obj/overworld_vehicle/update_icon()
	. = ..()
	if(isoverworld(loc))
		icon_state = map_state
	else if(isspace(loc))
		icon_state = space_state
	else
		icon_state = ground_state

	if(!isstopped())
		dir = angle2dir(round(get_heading_degrees(momentum), 45))
		icon_state = "[icon_state]_m"

/obj/overworld_vehicle/process()
	switch(movement_mode)
		if(OWV_WALK)
			if(world.time > last_input + input_cooldown)
				STOP_PROCESSING(SSprocessing,src)
				update_icon()
			return
		if(OWV_DRIVE)
			process_drive()
		if(OWV_SPACE)
			process_space()

	if(isstopped())
		STOP_PROCESSING(SSprocessing,src)
		update_icon()

/obj/overworld_vehicle/attack_hand(mob/living/user)
	if(passengers.len >= seats)
		to_chat(SPAN_DANGER("\The [src] is full."))
		return
	user.loc = src
	passengers += user
	if(!driver)
		driver = user

/obj/overworld_vehicle/touch_map_edge()
	if(z in using_map.sealed_levels)
		return

	if(using_map.use_overmap)
		overmap_transition()

/obj/overworld_vehicle/proc/overmap_transition()
	var/turf/T = get_turf(src)
	if(!T)
		return
	var/obj/effect/overmap/visitable/M = get_overmap_sector(T.z)
	if (!M)
		return

	if(!isturf(M.loc))
		return

	var/where_x = (((x - 1) / (world.maxx - 1)) * 32) - 16
	var/where_y = (((y - 1) / (world.maxy - 1)) * 32) - 16
	var/velx = momentum[1]
	var/vely = momentum[2]
	forceMove(M.loc)
	turfpos[1] = where_x
	turfpos[2] = where_y
	pixel_x = where_x
	pixel_y = where_y
	momentum[1] = velx *= 0.01
	momentum[2] = vely *= 0.01

/obj/overworld_vehicle/proc/manifest(var/list/our_manifest)	//We need to figure out how to get a list of things this object will care about
	if(!our_manifest)
		qdel(src)
		return

/obj/overworld_vehicle/proc/register_driver(var/mob/living/new_driver)
	if(!new_driver || driver)
		return
	driver = new_driver

/obj/overworld_vehicle/relaymove(mob/user, direction)
	if(user != driver)
		return FALSE
	if(energy <= 0)
		return FALSE
	if(health <= 0)
		return FALSE

	if(world.time < last_input + input_cooldown)
		return FALSE
	last_input = world.time

	var/xmo = 0
	var/ymo = 0
	switch(direction)
		if(NORTH)
			ymo = 1
		if(SOUTH)
			ymo = -1
		if(EAST)
			xmo = 1
		if(WEST)
			xmo = -1
		if(NORTHEAST)
			xmo = 0.5
			ymo = 0.5
		if(NORTHWEST)
			xmo = -0.5
			ymo = 0.5
		if(SOUTHEAST)
			xmo = 0.5
			ymo = -0.5
		if(SOUTHWEST)
			xmo = -0.5
			ymo = -0.5

	input_momentum[1] = xmo
	input_momentum[2] = ymo
	if(movement_mode == OWV_WALK)
		process_walk()
	if(isstopped())
		START_PROCESSING(SSprocessing, src)
	return TRUE

/obj/overworld_vehicle/proc/get_slowdown()
	var/turf/T = get_turf(src)
	if(!T)
		return FALSE
	return T.movement_cost

/obj/overworld_vehicle/proc/actually_move(var/animate_movement = TRUE)

	input_momentum[1] = 0
	input_momentum[2] = 0

	var/slowdown = 1 + max(0, get_slowdown())
	var/move_x = momentum[1] * speed / slowdown
	var/move_y = momentum[2] * speed / slowdown
	var/move_steps = max(1, CEILING(max(abs(move_x), abs(move_y)) / 32, 1))
	var/start_x = x * 32 + pixel_x
	var/start_y = y * 32 + pixel_y
	for(var/i = 1 to move_steps)
		if(!actually_move_step(momentum[1] ? move_x / move_steps : 0, momentum[2] ? move_y / move_steps : 0, animate_movement && move_steps == 1))
			return
	if(animate_movement && move_steps > 1)
		pixel_x = start_x - x * 32
		pixel_y = start_y - y * 32
		match_client_pix()
		animate_move(turfpos[1],turfpos[2])

/obj/overworld_vehicle/proc/actually_move_step(var/move_x, var/move_y, var/animate_movement = TRUE)
	var/continue_moving = TRUE
	var/new_pos_x = turfpos[1] + move_x
	var/new_pos_y = turfpos[2] + move_y
	var/newx = x
	var/newy = y
	if(new_pos_x > 16)
		newx ++
		new_pos_x -= 32
	if(new_pos_x < -16)
		newx --
		new_pos_x += 32
	if(new_pos_y > 16)
		newy ++
		new_pos_y -= 32
	if(new_pos_y < -16)
		newy--
		new_pos_y += 32

	if(newx != x || newy != y)
		var/turf/T = locate(newx,newy,z)
		var/list/locdata = consider_location(T)
		var/final_x = x
		var/final_y = y
		continue_moving = locdata[3]
		animate_movement = animate_movement && continue_moving

		if(locdata[1])
			final_x = newx
		else
			new_pos_x = pixel_x
			if(continue_moving)
				bonk(momentum[1])
				momentum[1] = 0

		if(locdata[2])
			final_y = newy
		else
			new_pos_y = pixel_y
			if(continue_moving)
				bonk(momentum[2])
				momentum[2] = 0

		if(final_x != x || final_y != y)
			var/turf/final_turf = locate(final_x,final_y,z)
			if(!final_turf)
				return
			pixel_x += (final_turf.x - x) * -32
			pixel_y += (final_turf.y - y) * -32
			match_client_pix()
			forceMove(final_turf,NONE,0)
			if(loc != final_turf)
				continue_moving = FALSE
				new_pos_x = turfpos[1]
				new_pos_y = turfpos[2]

	turfpos[1] = new_pos_x
	turfpos[2] = new_pos_y
	update_icon()

	if(animate_movement)
		animate_move(new_pos_x,new_pos_y)
	else
		pixel_x = new_pos_x
		pixel_y = new_pos_y
		match_client_pix()
	return continue_moving

/obj/overworld_vehicle/proc/consider_turf()
	var/old_om = on_map
	if(isoverworld(loc))
		on_map = TRUE
		if(old_om != on_map)
			SEND_SIGNAL(src,COMSIG_VEHICLE_ENTERED_OM)
		var/turf/unsimulated/map/consider = loc
		if(!consider.friction)
			update_movement_mode(OWV_SPACE)
		return
	on_map = FALSE
	if(old_om != on_map)
		SEND_SIGNAL(src,COMSIG_VEHICLE_EXITED_OM)

	if(isspace(loc))
		update_movement_mode(OWV_SPACE)
	else
		update_movement_mode(OWV_WALK)

/obj/overworld_vehicle/proc/update_movement_mode(var/new_mode)
	if(!new_mode)
		return
	if(new_mode == movement_mode)
		return
	movement_mode = new_mode
	switch(movement_mode)
		if(OWV_WALK)
		if(OWV_DRIVE)
			START_PROCESSING(SSprocessing, src)
		if(OWV_SPACE)
			START_PROCESSING(SSprocessing, src)



/obj/overworld_vehicle/proc/process_walk()
	var/momentum_add = ground_accelleration
	var/friction = TRUE

	if(isoverworld(loc))
		var/turf/unsimulated/map/T = loc
		friction = T.friction
	if(noinput())
		return
	var/modified_max_momentum = max_ground_momentum
	if(momentum_add > 0)
		if(!on_map)
			modified_max_momentum *= 2
			momentum_add *= 10

	if(input_momentum[1])
		momentum[1] = clamp(momentum[1] + (input_momentum[1] * momentum_add) ,-modified_max_momentum,modified_max_momentum)
	if(input_momentum[2])
		momentum[2] = clamp(momentum[2] + (input_momentum[2] * momentum_add) ,-modified_max_momentum,modified_max_momentum)

	momentum_check(modified_max_momentum)
	actually_move()
	if(friction)
		momentum[1] = 0
		momentum[2] = 0



/obj/overworld_vehicle/proc/process_drive()
	if(momentum[1] == 0 && momentum[2] == 0 & input_momentum[1] == 0 && input_momentum[2] == 0)
		return

	var/momentum_add = ground_accelleration
	var/friction = 0.1

	if(isoverworld(loc))
		var/turf/unsimulated/map/T = loc
		friction = T.friction
	if(!input_momentum[1])
		if(friction)
			momentum[1] *= friction
			if(momentum[1] < 1)
				momentum[1] = 0
	else
		momentum[1] = clamp(momentum[1] + input_momentum[1] * momentum_add ,-max_ground_momentum,max_ground_momentum)
	if(!input_momentum[2])
		if(friction)
			momentum[2] *= friction
			if(momentum[2] < 1)
				momentum[2] = 0
	else
		momentum[2] = clamp(momentum[2] + input_momentum[2] * momentum_add ,-max_ground_momentum,max_ground_momentum)

	actually_move()



/obj/overworld_vehicle/proc/process_space()
	if(isstopped())
		if(space_accelleration <= 0)
			input_momentum[1] = 0
			input_momentum[2] = 0
			return
		if(noinput())
			return
	if(noinput())
		if(!isoverworld(src.loc))
			if(icon_state != space_state)
				icon_state = space_state

	consider_space_weather()

	var/modified_max_space_momentum = max_space_momentum
	var/momentum_add = space_accelleration
	if(momentum_add > 0)
		if(!on_map)
			modified_max_space_momentum *= 2
			momentum_add *= 10

		if(input_momentum[1])
			momentum[1] = clamp(momentum[1] + (input_momentum[1] * momentum_add) ,-modified_max_space_momentum,modified_max_space_momentum)
		if(input_momentum[2])
			momentum[2] = clamp(momentum[2] + (input_momentum[2] * momentum_add) ,-modified_max_space_momentum,modified_max_space_momentum)

	momentum_check(modified_max_space_momentum)
	actually_move()



/obj/overworld_vehicle/proc/animate_move(var/pixx,var/pixy)
	var/anim_time = 1 SECOND
	if(movement_mode == OWV_WALK)
		anim_time = 0.25 SECONDS

	animate(src, pixel_x = pixx, pixel_y = pixy, time = anim_time, flags = ANIMATION_END_NOW)
	if(remote_controlled)
		if(driver?.client)
			animate(driver.client, pixel_x = pixx, pixel_y = pixy, time = anim_time, flags = ANIMATION_END_NOW)
	for(var/mob/living/passenger in passengers)
		if(passenger.client)
			animate(passenger.client, pixel_x = pixx, pixel_y = pixy, time = anim_time, flags = ANIMATION_END_NOW)

/obj/overworld_vehicle/proc/consider_location(var/turf/location)
	var/list/locdata = list(TRUE,TRUE,TRUE)	//1 = x density 2 = y density 3 = should we animate our movement
	if(!location)
		return list(FALSE,FALSE,TRUE)
	if(!isturf(location))
		location = get_turf(location)
	if(location.check_density_and_bump(FALSE,TRUE,src))
		if(location.x != x)
			locdata[1] = FALSE
		if(location.y != y)
			locdata[2] = FALSE
	if(istype(location,/turf/unsimulated/map/edge))
		location.Bumped(src)
		locdata[3] = FALSE
		if(!locdata[1])
			wrap("x")
		if(!locdata[2])
			wrap("y")
	return locdata

/obj/overworld_vehicle/proc/wrap(var/which)
	switch(which)
		if("x")
			pixel_x *= -1
		if("y")
			pixel_y *= -1

	pixel_x = CLAMP(pixel_x, -16,16)
	pixel_y = CLAMP(pixel_y, -16,16)

/obj/overworld_vehicle/proc/match_client_pix()
	if(remote_controlled)
		if(driver?.client)
			driver.client.pixel_x = pixel_x
			driver.client.pixel_y = pixel_y
	for(var/mob/living/passenger in passengers)
		if(passenger.client)
			passenger.client.pixel_x = pixel_x
			passenger.client.pixel_y = pixel_y

/obj/overworld_vehicle/proc/noinput()
	if(input_momentum[1] == 0 && input_momentum[2] == 0)
		return TRUE
	return FALSE

/obj/overworld_vehicle/proc/isstopped()
	if(momentum[1] == 0 && momentum[2] == 0)
		return TRUE
	return FALSE

/obj/overworld_vehicle/proc/momentum_check(var/ourlimit)
	var/xmo = abs(momentum[1])
	var/ymo = abs(momentum[2])

	if(xmo < 0.001)
		momentum[1] = 0
	if(ymo < 0.001)
		momentum[2] = 0

	var/total_mo = xmo + ymo

	if(total_mo <= ourlimit)
		return

	var/ratio = ourlimit / total_mo

	momentum[1] *= ratio
	momentum[2] *= ratio

/obj/overworld_vehicle/proc/process_drive_move()

/obj/overworld_vehicle/proc/bonk(var/bonk_momentum)
	if(!bonk_momentum)
		return
	if(movement_mode == OWV_WALK)
		return
	bonk_momentum = abs(bonk_momentum)
	if(on_map)
		bonk_momentum *= 100
		if(bonk_momentum > 0.05)
			adjust_health(-bonk_momentum)
	else if(bonk_momentum > 2)
		adjust_health(-bonk_momentum)

/obj/overworld_vehicle/proc/destruction()
	SEND_SIGNAL(src,COMSIG_VEHICLE_DESTRUCTION)
	return

/obj/overworld_vehicle/proc/power_out()
	SEND_SIGNAL(src,COMSIG_VEHICLE_POWER_OUT)
	return

/obj/overworld_vehicle/proc/consider_space_weather()
	var/total_momentum = abs(momentum[1]) + abs(momentum[2])
	for(var/obj/effect/overmap/event/E in loc.contents)
		if(!istype(E, /obj/effect/overmap/event))
			continue
		if(istype(E,/obj/effect/overmap/event/meteor))
			if(prob(total_momentum * 10))
				if(driver)
					to_chat(driver, SPAN_WARNING("\The [src] impacted a meteor!!!"))
				momentum[1] = 0
				momentum[2] = 0
				bonk(total_momentum)
		if(istype(E,/obj/effect/overmap/event/dust))
			if(prob(total_momentum * 5))
				if(driver)
					to_chat(driver, SPAN_WARNING("\The [src] impacted debris!!!"))
				bonk(total_momentum * 0.5)
		if(istype(E,/obj/effect/overmap/event/carp))
			if(prob(total_momentum * 5))
				if(driver)
					to_chat(driver, SPAN_WARNING("\The [src] impacted a carp!!!"))
				adjust_health(-25)
		if(istype(E,/obj/effect/overmap/event/ion))
			if(prob(5))
				if(driver)
					to_chat(driver, SPAN_WARNING("\The [src]'s circuits are overheating!!!"))
				adjust_health(-50)
				adjust_energy(-25)
			else
				adjust_energy(-5)
		if(istype(E,/obj/effect/overmap/event/electric))
			var/over = adjust_energy(5, TRUE)
			if(over)
				if(prob(over))
					max_energy -= rand(10,30)
					energy = max_energy * 0.5
					if(max_energy <= 0)
						if(driver)
							to_chat(driver, SPAN_WARNING("Battery fire detected!"))
						destruction()
						return
					if(driver)
						to_chat(driver, SPAN_WARNING("\The [src]'s battery has overloaded and taken damage!!! New max energy: [max_energy]!"))

					adjust_health(-10)
//			if(prob(5))
//				if(driver)
//					to_chat(driver, SPAN_WARNING("\The [src] was struck by lightning!!!"))
//				adjust_health(-25)

/obj/overworld_vehicle/emp_act(severity)
	. = ..()
	adjust_energy(-25)
	switch(severity)
		if(1.0)
			adjust_health(-25)
		if(2.0)
			adjust_health(-50)
		if(3.0)
			adjust_health(-100)

/obj/overworld_vehicle/ex_act(strength)
	. = ..()
	switch(strength)
		if(1.0)
			adjust_health(-50)
		if(2.0)
			adjust_health(-100)
		if(3.0)
			adjust_health(-100)

/obj/overworld_vehicle/airlock_crush(crush_damage)
	. = ..()
	adjust_health(-100)

/obj/overworld_vehicle/attack_generic(mob/user)
	. = ..()

/obj/overworld_vehicle/bullet_act(obj/item/projectile/Proj)
	var/damage = round(Proj.get_structure_damage() * 1.33)
	if(damage > 0)
		if(driver)
			to_chat(driver, SPAN_WARNING("\The [src] is taking fire!!!"))
	adjust_health(-damage)

/obj/overworld_vehicle/attack_generic(mob/living/L, damage)
	if(damage > 0)
		if(driver)
			to_chat(driver, SPAN_WARNING("\The [src] is under attack!!!"))
	adjust_health(-damage)

/obj/overworld_vehicle/attackby(obj/item/O, mob/user)
	. = ..()
	if(user.a_intent != I_HELP)
		user.setClickCooldown(user.get_attack_speed(O))
		if(O.force > 0)
			if(driver)
				to_chat(driver, SPAN_WARNING("\The [src] is under attack!!!"))
		adjust_health(-O.force)
	else if(istype(O, /obj/item/weapon/weldingtool))
		var/obj/item/weapon/weldingtool/our_welder = O
		if(our_welder.remove_fuel(1,user))
			adjust_health(25)
			to_chat(user, SPAN_NOTICE("You repair \the [src]!"))

/obj/overworld_vehicle/forceMove(atom/destination)
	. = ..()
	recalc_overworld_vehicle_zs()

/turf/unsimulated/map
	var/friction = 0

/proc/get_heading_degrees(var/list/heading)
	if(heading)
		return (ATAN2(heading[2], heading[1]) + 360) % 360

/obj/overworld_vehicle/proc/halt()
	set name = "Halt"
	set category = "Object"
	set src in view(1)

	if(locked)
		return FALSE
	if(isstopped())
		to_chat(usr, SPAN_NOTICE("\The [src] is stopped."))
		return TRUE
	if(world.time < last_input + input_cooldown)
		return FALSE
	last_input = world.time
	adjust_energy(-0.1)
	var/xmo = momentum[1]
	var/ymo	 = momentum[2]
	var/total_mo = abs(xmo) + abs(ymo)
	var/budget = space_accelleration
	if(!isoverworld(loc))
		budget *= 10
	if(total_mo <= budget)
		momentum = list(0,0)
		return TRUE
	if(xmo != 0)
		var/xbudget = budget * (abs(xmo) / total_mo)
		var/new_x = 0
		if(xmo > 0)
			new_x = xmo - xbudget
			if(new_x < space_accelleration)
				new_x = 0
		else
			new_x = xmo + xbudget
			if(new_x > -space_accelleration)
				new_x = 0
		momentum[1] = new_x
	if(ymo != 0)
		var/ybudget = budget * (abs(ymo) / total_mo)
		var/new_y = 0
		if(ymo > 0)
			new_y = ymo - ybudget
			if(new_y < space_accelleration)
				new_y = 0
		else
			new_y = ymo + ybudget
			if(new_y > -space_accelleration)
				new_y = 0
		momentum[2] = new_y
	if(isstopped())
		return TRUE
	return FALSE

///// DRONE /////
/obj/overworld_vehicle/drone
	name = "drone"
	desc = "No thoughts"
	icon = 'icons/rogue-star/overworld.dmi'
	icon_state = "drone_g"
	ground_state = "drone_g"
	space_state = "drone_s"
	map_state = "drone_pip"
	seats = 0
	remote_controlled = TRUE
	speed = 10
	space_accelleration = 0.1

/obj/overworld_vehicle/drone/Initialize(mapload)
	. = ..()
	set_light(2,3)

/obj/overworld_vehicle/drone/relaymove(mob/user, direction)
	if(locked)
		return
	. = ..()

	if(.)
		adjust_energy(-0.1)

/obj/overworld_vehicle/proc/adjust_health(var/amount)
	if(!amount)
		return
	health += amount
	if(amount < 0)
		SEND_SIGNAL(src,COMSIG_DRONE_COMPLAIN)
	SEND_SIGNAL(src,COMSIG_HEALTH_RELAY, health)
	if(health <= 0)
		destruction()

/obj/overworld_vehicle/proc/adjust_energy(var/amount, var/allow_overload = FALSE)
	if(!amount)
		return 0
	energy += amount
	SEND_SIGNAL(src,COMSIG_ENERGY_RELAY, energy)
	if(energy <= 0)
		energy = 0
		power_out()
		set_light(0)
	if(energy > max_energy)
		if(allow_overload)
			return energy - max_energy
		else
			energy = max_energy
	return 0

#undef OWV_WALK
#undef OWV_DRIVE
#undef OWV_SPACE
