//RS FILE
/obj/machinery/drone_helm
	name = "RECS"
	desc = "It's the remote exocraft control system!"
	icon = 'icons/rogue-star/machine64x64.dmi'
	icon_state = "recs"
	density = TRUE
	anchored = TRUE
	layer = MOB_LAYER
	plane = MOB_PLANE
	use_power = USE_POWER_IDLE
	idle_power_usage = 10
	active_power_usage = 1000
	var/obj/overworld_vehicle/drone/deployable
	var/obj/deployable_teleporter/linked_teleporter
	var/datum/mini_hud/drone/hud
	var/deploy_countdown = 0
	var/deploy_cooldown = 300
	var/was_operating = TRUE
	var/flash_countdown = 0
	var/flash_cooldown = 10
	var/flashing = 0
	var/spacelauncher = FALSE
	var/static/list/drone_names = list(
		"Beeps",
		"Peep",
		"Biffany",
		"Chirp",
		"Awa",
		"Heehoo",
		"Ultratron",
		"Microbyte",
		"Meep",
		"Morp",
		"Starlight",
		"Starbright",
		"Starshine",
		"Stardust",
		"Peepero",
		"Bromeo",
		"Wholiet",
		"Droney McDroneface",
		"Who Let The Doglins Out",
		"Johnny",
		"Stevie",
		"Porl",
		"Signwave",
		"Motorin'",
		"Comet",
		"Rogue Meteor",
		"Enemy of Poppy",
		"Lil' SD",
		"Lil' Talon",
		"Aurora",
		"Luna",
		"Sol",
		"Enigma Sniffa",
		"Clown Honker",
		"Greytide",
		"Charolette",
		"Autumn",
		"Spring",
		"Summer",
		"Winter",
		"Red",
		"Blue",
		"Green",
		"Orange",
		"Yellow",
		"Purple",
		"Cyan",
		"Lira Blue",
		"Ultraviolet",
		"Infrared",
		"Octarine",
		"White",
		"Black",
		"Gray",
		"Pink",
		"Burgundy",
		"Maroon",
		"Amber",
		"Amethyst",
		"Brass",
		"Bronze",
		"Aqua",
		"Aquamarine",
		"Ash",
		"Aureolin",
		"Azure",
		"Beige",
		"Bisque",
		"Brown",
		"Tan",
		"Byzantine",
		"Byzantium",
		"Canary",
		"Celeste",
		"Cerulean",
		"Charcoal",
		"Chartreuse",
		"Chestnut",
		"Chocolate",
		"Cinnabar",
		"Citrine",
		"Claret",
		"Copper",
		"Iron",
		"Tungsten",
		"Titanium",
		"Ebony",
		"Erin",
		"Fallow",
		"Flame",
		"Fuchsia",
		"Fuzzy Wuzzy",
		"Glaucous",
		"Gunmetal",
		"Indigo",
		"Isabelline",
		"Jasmine",
		"Kobi",
		"Lavender",
		"Lemon",
		"Coral",
		"Lilac",
		"Mahogany",
		"Malachite",
		"Mango",
		"Mauve",
		"Melon",
		"Mint",
		"Mulberry",
		"Mustard",
		"Mystic",
		"Nickel",
		"Ocher",
		"Opal",
		"Orchid",
		"Peach",
		"Pear",
		"Periwinkle",
		"Petunia",
		"Pewter",
		"Phlox",
		"Pistachio",
		"Platinum",
		"Plum",
		"Puce",
		"Rose",
		"Ruby",
		"Rufous",
		"Rust",
		"Saffron",
		"Sage",
		"Sand",
		"Sapphire",
		"Garnet",
		"Scarlet",
		"Seance",
		"Shadow",
		"Light",
		"Sepia",
		"Sienna",
		"Silver",
		"Sinopia",
		"Skobeloff",
		"Teal",
		"Thistle",
		"Tomato",
		"Tourmalline",
		"Turquoise",
		"Tuscan",
		"Tuscany",
		"Twilight",
		"Sunset",
		"Sunrise",
		"Umber",
		"Vermilion",
		"Violet",
		"Viridian",
		"Veronica",
		"Voronica",
		"Volt",
		"Bolt",
		"Wisteria",
		"Xanadu",
		"Xanthous",
		"Xumo",
		"Zarqa",
		"Zeal",
		"Zinzolin",
		"Zomp",
		"Zork",
		"Zydeco",
		"Zircon",
		"Salmon",
		"Billie",
		"Marissa",
		"Appa",
		"Pip",
		"Charlie",
		"Yimmi",
		"Dee",
		"Awoo",
		"Lasagna Smuggler",
		"3 Kobolds in a Drone",
		"Space Teppi",
		"UwU What's This",
		"OwO What's That",
		"Space Owl",
		"Mana Seed",
		"Fifth Time's The Charm",
		"Mini Space Whale",
		"Child of Space Whale",
		"Space Whale Snack",
		"Vindicator",
		"Hotdog water",
		"Mac n' Breeze",
		"Whale bait",
		"This Drone is Spiders",
		"Nugget",
		"Remote Rescue",
		"The Dog Incident",
		"Drone n' wash",
		"3 gallons of whiskey",
		"Eidolon",
		"Star Splitter",
		"Star Dancer",
		"Galdian",
		"The Mighty Mighty Bossdrones",
		"Moss",
		"Mossy",
		"Moss Eater",
		"Bed Inspector",
		"Larry",
		"Moe",
		"Curly",
		"Shemp",
		"Ab-bot",
		"Dronestello",
		"Laurel & Hardrone",
		"Large Hadrone Collider",
		"Noodler",
		"Dronumbo",
		"Eepsky",
		"Hackman",
		"Bonder",
		"C4-I8",
		"Chippy",
		"Pinger",
		"Ponger",
		"DeeDoss",
		"LoIck",
		"Beeponomous",
		"Peepsky",
		"Misraaks-Kell",
		"Gamboge",
		"Wenge",
		"Smaragdine",
		"Atrovirens",
		"Frangipani",
		"Sinoper",
		"Coquelicot",
		"Caput Mortuum",
		"Lopter",
		"Hampter"
	)

/obj/machinery/drone_helm/Initialize()
	. = ..()
	search_for_teleporter()
	if(linked_teleporter)
		face_atom(linked_teleporter)
		update_icon()

/obj/machinery/drone_helm/process()
	if(deployable)
		if(flashing)	//We should probably do this on the drone but the drone is sometimes processing and sometimes not for movement reasons, so we'll handle its abilities here
			flashing --
			if(flashing <= 0)
				deployable.set_light(2, 3)
				flashing = 0
				flash_countdown = flash_cooldown
		else if(flash_countdown)
			flash_countdown --
			if(flash_countdown <= 0)
				flash_countdown = 0
				if(hud)
					hud.deploy.alpha = 255

	if(inoperable())
		if(was_operating)
			was_operating = FALSE
			if(deployable?.driver)
				disconnect()
			update_icon()
		return
	if(!was_operating)
		was_operating = TRUE
		update_icon()
	if(deploy_countdown > 0)
		deploy_countdown --
		if(deploy_countdown <= 0)
			update_icon()
			deploy_countdown = 0
	if(!deployable)
		return
	if(!deployable.driver)
		return
	if(deployable.driver.machine != src)
		deployable.driver.set_machine(src)
		deployable.driver.looking_elsewhere = 1
		deployable.driver.handle_vision()
		deployable.driver.client.perspective = EYE_PERSPECTIVE
		deployable.driver.client.eye = deployable

/obj/machinery/drone_helm/examine(mob/user, infix, suffix)
	. = ..()
	for(var/thing in contents)
		. += SPAN_NOTICE("You can see \the [thing] inside.")
	if(deployable)
		. += SPAN_OCCULT("It appears to have its antenna deployed. It must be communicating with a drone somewhere.")
	if(deploy_countdown)
		. += SPAN_DANGER("It is in the middle of constructing a new drone! It looks like it's about [100 - (round((deploy_countdown / deploy_cooldown) * 100))]% done.")

/obj/machinery/drone_helm/proc/face_atom(var/atom/A)
	SEND_SIGNAL(src,COMSIG_FACE_ATOM)
	if(!A || !x || !y || !A.x || !A.y) return
	var/dx = A.x - x
	var/dy = A.y - y
	if(!dx && !dy) return

	var/direction
	if(abs(dx) < abs(dy))
		if(dy > 0)	direction = NORTH
		else		direction = SOUTH
	else
		if(dx > 0)	direction = EAST
		else		direction = WEST
	dir = direction

/obj/machinery/drone_helm/proc/search_for_teleporter()
	var/turf/to_search = locate(x,y+1,z)
	for(var/obj/O in to_search.contents)
		if(istype(O,/obj/deployable_teleporter))
			if(!link_teleporter(O))
				continue
			return TRUE
	to_search = locate(x,y-1,z)
	for(var/obj/O in to_search.contents)
		if(istype(O,/obj/deployable_teleporter))
			if(!link_teleporter(O))
				continue
			return TRUE
	to_search = locate(x+1,y,z)
	for(var/obj/O in to_search.contents)
		if(istype(O,/obj/deployable_teleporter))
			if(!link_teleporter(O))
				continue
			return TRUE
	to_search = locate(x-1,y,z)
	for(var/obj/O in to_search.contents)
		if(istype(O,/obj/deployable_teleporter))
			if(!link_teleporter(O))
				continue
			return TRUE
	return FALSE

/obj/machinery/drone_helm/proc/link_teleporter(var/obj/deployable_teleporter/our_teleporter)
	if(!our_teleporter)
		return FALSE
	if(!our_teleporter.deployable_item)
		return FALSE

	linked_teleporter = our_teleporter
	linked_teleporter.deployable_item = FALSE

	RegisterSignal(linked_teleporter, COMSIG_PARENT_QDELETING, PROC_REF(unlink_teleporter), TRUE)

/obj/machinery/drone_helm/proc/unlink_teleporter()
	UnregisterSignal(linked_teleporter, COMSIG_PARENT_QDELETING)
	linked_teleporter = null

/obj/machinery/drone_helm/update_icon()
	cut_overlays()
	if(!stat)
		if(contents.len > 0)
			var/image/occupant = image(icon,null,"recs-occupied", dir = dir)
			occupant.appearance_flags = RESET_COLOR|KEEP_APART|PIXEL_SCALE
			add_overlay(occupant)
		if(deploy_countdown > 0)
			var/image/build = image(icon,null,"recs-building", dir = dir)
			build.appearance_flags = RESET_COLOR|KEEP_APART|PIXEL_SCALE
			add_overlay(build)
	if(deployable)
		var/image/antenna = image(icon,null,"recs-deployed", dir = dir)
		antenna.appearance_flags = RESET_COLOR|KEEP_APART|PIXEL_SCALE
		add_overlay(antenna)

	switch(dir)
		if(NORTH)
			pixel_x = -16
			pixel_y = 0
		if(SOUTH)
			pixel_x = -16
			pixel_y = -8
		if(EAST)
			pixel_x = -30
			pixel_y = 0
		if(WEST)
			pixel_x = -3
			pixel_y = 0

/obj/machinery/drone_helm/attack_hand(mob/living/user)
	. = ..()
	if(!user)
		return FALSE
	if(!isliving(user))
		return FALSE
	if(isAI(user))
		return FALSE
	enter(user)

/obj/machinery/drone_helm/proc/enter(var/mob/living/carbon/human/user)
	if(stat)
		to_chat(user, SPAN_DANGER("It's dark in there..."))
		return
	if(user.loc == src)
		return
	if(contents.len)
		to_chat(user, SPAN_DANGER("It's already occupied."))
		return
	if(!user.IsAdvancedToolUser(FALSE))
		return
	if(tgui_alert(user,"Do you want to enter [src]?","[src]",list("Enter","Do not")) != "Enter")
		return
	if(contents.len)
		to_chat(user, SPAN_DANGER("It's already occupied."))
		return
	user.loc = src
	if(isliving(user))
		if(user.hud_used)
			refresh_hud(user)
	if(deployable)
		if(drone_check())
			look(user)
		else
			trash_deployable()
			tgui_alert(user, "The deployed drone is non-functional. A new drone will need to be deployed to continue operation. Press the deploy button.","[src]",list("Okay"))
	RegisterSignal(user, COMSIG_MOB_LOGIN, /obj/machinery/drone_helm/proc/refresh_hud, TRUE)
	update_health_hud()
	update_energy_hud()
	update_icon()

/obj/machinery/drone_helm/relaymove(mob/user, direction)
	if(deployable)
		if(deployable.relaymove(user, direction))
			hud.moving()

/obj/machinery/drone_helm/check_eye(var/mob/user)
	. = ..()
	if(user.loc != src)
		return FALSE
	return TRUE

/obj/machinery/drone_helm/proc/look(var/mob/user)
	if(!deployable || !user)
		return
	if(deployable.energy <= 0)
		to_chat(user, SPAN_DANGER("\The [deployable] doesn't respond..."))
		return
	deployable.driver = user
	user.set_machine(src)
	if(isliving(user))
		var/mob/living/L = user
		L.looking_elsewhere = 1
		L.handle_vision()
		L.client.perspective = EYE_PERSPECTIVE
		L.client.eye = deployable
	if(hud)
		if(isoverworld(deployable.loc))
			hud.on_om()
		else
			hud.off_om()
	to_chat(user, span_green("\The [deployable] chirps happily as you take the controls."))

/obj/machinery/drone_helm/verb/eject()
	set name = "Eject"
	set category = "Object"
	set src in view(1)

	var/turf/T = get_turf(src)
	if(deployable?.driver)
		deployable.driver = null

	for(var/atom/movable/thing in contents)
		thing.forceMove(T)
		if(!isliving(thing))
			continue
		var/mob/living/L = thing
		UnregisterSignal(L, COMSIG_MOB_LOGIN)
		L.unset_machine()
		L.looking_elsewhere = FALSE
		L.handle_vision()
		if(!L.client)
			continue
		L.reset_look()
		L.client.perspective = MOB_PERSPECTIVE
		L.client.eye = L
	if(hud)
		QDEL_NULL(hud)
	update_icon()

/obj/machinery/drone_helm/proc/refresh_hud(var/mob/living/carbon/human/driver)
	if(!driver)
		for(var/thing in contents)
			if(isliving(thing))
				var/mob/living/carbon/human/H = thing
				if(!H.client)
					continue
				refresh_hud(H)
				return
	if(hud)
		QDEL_NULL(hud)
	hud = new /datum/mini_hud/drone(driver.hud_used, src)
	if(deployable?.on_map)
		hud.on_om()
	look(driver)

/obj/machinery/drone_helm/proc/deploy()
	set name = "Deploy"
	set category = "Object"

	var/mob/user = usr
	if(user.loc != src)
		return
	if(!deployable)
		generate_deployable(user)
		look(user)
		return
	else if(!linked_teleporter)
		search_for_teleporter()
		if(!linked_teleporter)
			to_chat(usr, SPAN_DANGER("\The [src] boops sadly. It is missing a teleporter to link to."))
			return
	else if(linked_teleporter.partner)
		var/choice = tgui_alert(user, "The teleporter is already linked. Do you want to move the teleporter or return the drone to the station?", "Deploy Alert", list("Move","Return"))
		if(!choice)
			return
		if(choice == "Move")
			var/turf/T = get_turf(linked_teleporter.partner)
			deployable.forceMove(T)
			deployable.register_driver(user)
			qdel(linked_teleporter.partner)
			deployable.locked = FALSE
			look()
			to_chat(user, SPAN_NOTICE("\The [deployable] chirps, \"Let's get a move on!\""))
			dronetalk()
			return
		if(choice == "Return")
			trash_deployable()
			return
	if(deployable.on_map)
		flash()
		return
	to_chat(user, SPAN_NOTICE("\The [deployable] chirps, \"Okay just a moment...\""))
	if(do_after(user, 5 SECONDS))
		visible_message(span_green("\The [deployable] chirps, \"I'm all set up! Come on over!\""), runemessage = "! ! !")
		dronelaugh()
		var/obj/deployable_teleporter/drone/new_deployable = new(get_turf(deployable))
		deployable.locked = TRUE
		deployable.loc = new_deployable
		deployable.input_momentum = list(0,0)
		deployable.momentum = list(0,0)

		linked_teleporter.pair(new_deployable)
		eject()

/obj/machinery/drone_helm/proc/generate_deployable(var/mob/living/user)
	if(!user)
		return
	if(deploy_countdown > 0)
		to_chat(user, SPAN_WARNING("\The [src] is still fabricating the next drone. It can not be launched yet."))
		return
	if(deployable)
		trash_deployable()
	var/turf/target
	var/list/potential_spawners = list()
	for(var/obj/effect/landmark/drone_launcher/L in landmarks_list)
		if(!istype(L))
			continue
		if(!AreConnectedZLevels(L.z, z))
			var/turf/where = get_turf(src)
			var/obj/effect/overmap/visitable/V = get_overmap_sector(where.z)
			if(!V)
				continue
			if(!(L.z in V.map_z))
				continue
		potential_spawners |= L
	potential_spawners += "Here"
	if(spacelauncher)
		potential_spawners += "Space"
	var/choice = tgui_input_list(user, "Where would you like the drone to be generated?", "DEPLOYING DRONE", potential_spawners)
	if(!choice)
		return
	if(choice == "Here")
		if(linked_teleporter)
			target = get_turf(linked_teleporter)
		else
			target = get_turf(src)
	else if(choice == "Space")
		target = get_turf(src)
	else if(isobj(choice))
		target = get_turf(choice)
	if(!target)
		to_chat(user, SPAN_WARNING("An error has occured and a drone could not be generated. Contact a developer."))
		return
	deployable = new /obj/overworld_vehicle/drone(target)
	deployable.locked = TRUE
	deployable.register_driver(user)
	var/drone_number = rand(1,99)
	var/list/special_numbers = list(7,13,77)
	if(drone_number in special_numbers)
		if(prob(50))
			deployable.max_health = rand(50,200)
			deployable.health = deployable.max_health
		if(prob(50))
			deployable.max_energy = rand(50,200)
			deployable.energy = deployable.max_energy
	deployable.name = "[pick(drone_names)] [drone_number]"
	name = "RECS - [deployable.name]"
	RegisterSignal(deployable, COMSIG_ENERGY_RELAY, /obj/machinery/drone_helm/proc/update_energy_hud, TRUE)
	RegisterSignal(deployable, COMSIG_HEALTH_RELAY, /obj/machinery/drone_helm/proc/update_health_hud, TRUE)
	RegisterSignal(deployable, COMSIG_VEHICLE_DESTRUCTION, /obj/machinery/drone_helm/proc/vehicle_destroyed, TRUE)
	RegisterSignal(deployable, COMSIG_VEHICLE_POWER_OUT, /obj/machinery/drone_helm/proc/power_out, TRUE)
	hud.RegisterSignal(deployable, COMSIG_VEHICLE_ENTERED_OM, /datum/mini_hud/drone/proc/on_om, TRUE)
	hud.RegisterSignal(deployable, COMSIG_VEHICLE_EXITED_OM, /datum/mini_hud/drone/proc/off_om, TRUE)
	RegisterSignal(deployable, COMSIG_DRONE_COMPLAIN, /obj/machinery/drone_helm/proc/dronecomplain, TRUE)
	update_health_hud()
	update_energy_hud()
	deploy_countdown = deploy_cooldown
	update_icon()
	update_use_power(USE_POWER_ACTIVE)
	to_chat(user, SPAN_NOTICE("\The [deployable] has been deployed."))
	if(prob(25))
		var/intro = pick(list("Hello, I am [deployable].","Hiya, I'm [deployable]!","Hey there, the name is [deployable]!", "Call me [deployable].","Hi! My friends call me [deployable]~","Heh, my name is [deployable]!", "[deployable] here, hello!", "Hewwo, my name is [deployable]."))
		var/sympathetic_greeting = pick(list("Where are we headed, [user]?","Are we exploring? I'm so excited!","I can't wait to see what's in store today!","It's so nice to meet you [user]!","Ouuuh, I got the full synthetic treatment~ I'm so lucky!","I can't wait to get out there!","I hope you're ready [user]! I'm full of pep!","It feels good to move around!","You're pretty cute actually, [user]~","Waaaoow, what a beautiful place!","I am so happy to be alive!","I trust you completely [user]!","I'm glad I have you as my pilot [user]~","Take good care of me please!~","I won't let you down [user]!", "I'll try my best!","Be careful with me!","It's been my dream to see the stars!","Fresh off the assembly line, already having a hard day...","Try to fly slow through meteors and dust, it's safer~","Fly quickly through storms, you wouldn't want my circuits to fry!", "I trust you, [user].","My family is counting on me!","I'll be here for you!","Even if you don't have anyone else, you'll always have me!", "You're my favorite person [user]!", "I am putting all my faith in you, [user].","We're a team [user], we can do anything together!"))
		deployable.visible_message("\The [deployable] chirps, \"[intro] [sympathetic_greeting]\"", runemessage = sympathetic_greeting)
	dronetalk()
	if(choice == "Space")
		deployable.overmap_transition()
	deployable.consider_turf()
	if(isoverworld(deployable.loc))
		update_icon()
	deployable.locked = FALSE

/obj/machinery/drone_helm/proc/trash_deployable()
	if(deployable)
		if(prob(25))
			var/my_final_message = pick(list("I don't blame you...","Don't forget me...","Dust to dust...","OUGH!","Owowowowowowowow...","Why...","Tell my wife I said... hello...","Ohh nooo!","Gosh dangit!","Ouch!","Ouff!","Not like this!","I want a do over!"))
			visible_message("\The [deployable] chirps, \"[my_final_message]\"",runemessage = my_final_message)
		dronetalk()
		if(deployable.driver)
			deployable.driver.unset_machine()
		UnregisterSignal(deployable, COMSIG_ENERGY_RELAY)
		UnregisterSignal(deployable, COMSIG_HEALTH_RELAY)
		UnregisterSignal(deployable, COMSIG_DRONE_COMPLAIN)
		QDEL_NULL(deployable)
	if(linked_teleporter.partner)
		qdel(linked_teleporter.partner)
	update_health_hud()
	update_energy_hud()
	if(hud)
		hud.off_om()
	update_icon()
	update_use_power(USE_POWER_IDLE)
	name = "RECS"

/obj/machinery/drone_helm/proc/report_energy()
	if(deployable)
		to_chat(usr, span_green("[src] chirps, \"[deployable] energy: [deployable.energy].\""))
	else
		to_chat(usr, SPAN_DANGER("You would need to deploy a drone before you can check its energy..."))

/obj/machinery/drone_helm/proc/report_health()
	if(deployable)
		to_chat(usr, SPAN_OCCULT("[src] chirps, \"[deployable] integrity: [deployable.health].\""))
	else
		to_chat(usr, SPAN_DANGER("You would need to deploy a drone before you can check its health..."))

/obj/machinery/drone_helm/proc/land()
	if(!deployable)
		return
	if(!deployable.isstopped())
		halt()
		return
	if(!deployable.on_map)
		to_chat(usr, SPAN_DANGER("\The [deployable] chirps, \"Uh... I'm already landed... You can fly around though if you want?\""))
		return
	var/turf/T = get_turf(deployable)
	if(!T)
		return
	if(!istype(T, /turf/unsimulated/map))
		return
	var/mob/living/user = usr
	if(!isliving(user))
		return
	var/list/destinations = list()
	for(var/obj/effect/overmap/visitable/v in T.contents)
		if(!istype(v, /obj/effect/overmap/visitable))
			continue
		for(var/obj/effect/landmark/drone_landsite/L in landmarks_list)
			if(!istype(L))
				continue
			if(!(L.z in v.map_z))
				continue
			var/turf/lt = get_turf(L)
			if(lt.check_density(FALSE,TRUE))
				continue
			destinations |= L

	if(!destinations.len)
		to_chat(user, SPAN_WARNING("\The [deployable] chirps, \"There is nowhere to land here.\""))
		return
	var/obj/effect/overmap/visitable/our_dest = tgui_input_list(user, "Where will you land?", "Drone Landing", destinations)
	if(!our_dest)
		to_chat(user, SPAN_DANGER("\The [deployable] chirps, \"Landing aborted.\""))
		return
	to_chat(user, span_green("\The [deployable] begins its landing approach..."))
	if(do_after(user, 10 SECONDS))
		if(deployable.loc != T)
			to_chat(user, SPAN_WARNING("\The [deployable] chirps, \"Moved too far from the landing site, sorry boss!\""))
			return
		deployable.forceMove(get_turf(our_dest))
		deployable.momentum = list(0,0)
		to_chat(user, span_green("\The [deployable] chirps, \"I've landed! Good work [user]~\""))
		dronelaugh()
		update_icon()

/obj/machinery/drone_helm/proc/power_out()
	visible_message(SPAN_WARNING("Warning: [deployable] power depleted. Drone lost."), runemessage = "Drone lost...")
	trash_deployable()
	disconnect()

/obj/machinery/drone_helm/proc/disconnect()
	if(!deployable)
		return
	if(!deployable.driver)
		return

	deployable.driver.unset_machine()
	deployable.driver = null

/obj/machinery/drone_helm/proc/drone_check()
	if(!deployable)
		return FALSE
	if(deployable.energy <= 0)
		return FALSE
	if(deployable.health <= 0)
		return FALSE
	return TRUE

/obj/machinery/drone_helm/proc/vehicle_destroyed()
	visible_message(SPAN_WARNING("Warning: [deployable] critical malfunction. Drone lost."), runemessage = "Drone lost...")
	trash_deployable()

/obj/machinery/drone_helm/proc/update_health_hud()
	if(!hud)
		return
	if(!deployable)
		hud.update_health(0)
	else
		hud.update_health((deployable.health / deployable.max_health) * 100)

/obj/machinery/drone_helm/proc/update_energy_hud()
	if(!hud)
		return
	if(!deployable)
		hud.update_energy(0)
	else
		hud.update_energy((deployable.energy / deployable.max_energy) * 100)

/obj/machinery/drone_helm/proc/flash()
	set name = "Flash"
	set category = "Object"
	set src in view(1)

	if(!deployable)
		to_chat(usr, SPAN_DANGER("You haven't deployed a drone yet."))
		return
	if(!deployable.on_map || deployable.locked)
		to_chat(usr, SPAN_DANGER("\The [deployable] can't do that now."))
		return
	if(flash_countdown)
		to_chat(usr, SPAN_DANGER("\The [deployable]'s sensor capacitors haven't fully charged yet."))
		return
	to_chat(usr, "\The [deployable] chirps, \"Flash!\"")
	flashing = 2
	deployable.set_light(4, 3)
	deployable.adjust_energy(-5)
	if(hud)
		hud.deploy.alpha = 75

/obj/machinery/drone_helm/proc/halt()
	set name = "Halt"
	set category = "Object"
	set src in view(1)

	if(!deployable)
		return
	if(deployable.halt())
		hud.stopped()

/obj/machinery/drone_helm/proc/dronetalk()
	playsound(src, "sound/rogue-star/be nice to drones.ogg", 75, 1)
/obj/machinery/drone_helm/proc/dronecomplain()
	playsound(src, "sound/rogue-star/the drone is unhappy.ogg", 75, 1)
/obj/machinery/drone_helm/proc/dronelaugh()
	playsound(src, "sound/rogue-star/drone laugh.ogg", 75, 1)

///// HUD /////

/datum/mini_hud/drone
	var/obj/machinery/drone_helm/owner_console
	var/obj/screen/drone/energy/energy
	var/obj/screen/drone/health/health
	var/obj/screen/drone/deploy/deploy
	var/obj/screen/drone/eject/eject
	var/obj/screen/drone/land/land
	needs_processing = FALSE

/datum/mini_hud/drone/New(var/datum/hud/other, var/obj/machinery/drone_helm/owner)
	owner_console = owner
	energy = new ()
	owner_console.RegisterSignal(energy, COMSIG_CLICK, /obj/machinery/drone_helm/proc/report_energy, TRUE)
	RegisterSignal(owner_console, COMSIG_ENERGY_RELAY, /datum/mini_hud/drone/proc/update_energy, TRUE)
	health = new ()
	owner_console.RegisterSignal(health, COMSIG_CLICK,/obj/machinery/drone_helm/proc/report_health, TRUE)
	RegisterSignal(owner_console, COMSIG_HEALTH_RELAY, /datum/mini_hud/drone/proc/update_health, TRUE)

	deploy = new ()
	owner_console.RegisterSignal(deploy, COMSIG_CLICK, /obj/machinery/drone_helm/proc/deploy, TRUE)
	eject = new ()
	owner_console.RegisterSignal(eject, COMSIG_CLICK, /obj/machinery/drone_helm/verb/eject, TRUE)
	land = new ()
	owner_console.RegisterSignal(land, COMSIG_CLICK, /obj/machinery/drone_helm/proc/land, TRUE)
	screenobjs = list(energy, health, deploy, eject, land)

	for(var/obj/screen/S as anything in screenobjs)
		S.master = owner_console
	..()

/datum/mini_hud/drone/Destroy()
	owner_console.UnregisterSignal(energy, COMSIG_CLICK)
	owner_console.UnregisterSignal(health, COMSIG_CLICK)
	owner_console.UnregisterSignal(deploy, COMSIG_CLICK)
	owner_console.UnregisterSignal(eject, COMSIG_CLICK)
	owner_console.UnregisterSignal(land, COMSIG_CLICK)
	UnregisterSignal(owner_console,COMSIG_ENERGY_RELAY)
	UnregisterSignal(owner_console,COMSIG_HEALTH_RELAY)
	owner_console = null
	. = ..()

/datum/mini_hud/drone/proc/update_health(var/our_health)
	health.update_health(our_health)

/datum/mini_hud/drone/proc/update_energy(var/our_energy)
	energy.update_energy(our_energy)

/datum/mini_hud/drone/proc/on_om()
	deploy.name = "Flash"
	deploy.icon_state = "flash"

/datum/mini_hud/drone/proc/off_om()
	deploy.name = "Deploy"
	deploy.icon_state = "deploy"

/datum/mini_hud/drone/proc/stopped()
	land.name = "Land"
	land.icon_state = "land"

/datum/mini_hud/drone/proc/moving()
	land.name = "Halt"
	land.icon_state = "halt"

/obj/screen/drone
	icon = 'icons/rogue-star/overworld_drone_ui.dmi'
	icon_state = "eject"
	screen_loc = "CENTER-2:16,SOUTH+2:16"

/obj/screen/drone/deploy
	name = "Deploy"
	icon_state = "deploy"

/obj/screen/drone/deploy/Click()
	SEND_SIGNAL(src,COMSIG_CLICK)

/obj/screen/drone/eject
	name = "Eject"
	icon_state = "eject"

/obj/screen/drone/eject/MouseEntered(location, control, params)
	. = ..()
	flick("eject_on", src)

/obj/screen/drone/land
	name = "Land"
	icon_state = "land"

/obj/screen/drone/energy
	name = "Energy"
	icon_state = "energy_frame"
	var/static/icon_cache = list()

/obj/screen/drone/energy/proc/update_energy(var/our_value)
	our_value = round(our_value, 2)
	if(our_value < 0)
		our_value = 0

	var/iconkey = "energy-[our_value]"
	var/image/ourstate = icon_cache[iconkey]

	if(!ourstate)
		var/icon/bar = new('icons/rogue-star/overworld_drone_ui.dmi',"energy_bar")
		var/icon/frame = new('icons/rogue-star/overworld_drone_ui.dmi',"energy_frame")
		if(our_value < 100)
			var/icon/mask = new('icons/rogue-star/overworld_drone_ui.dmi',"mask")
			bar.Blend(mask,ICON_ADD,40 + our_value / 2)
		bar.Blend(frame,ICON_OVERLAY)
		ourstate = image(bar)
		ourstate.appearance_flags = RESET_COLOR|KEEP_APART|PIXEL_SCALE

		icon_cache[iconkey] = ourstate

	icon = ourstate


/obj/screen/drone/health
	name = "Health"
	icon_state = "health_frame"
	var/static/icon_cache = list()

/obj/screen/drone/health/proc/update_health(var/our_value)
	our_value = round(our_value, 2)
	if(our_value < 0)
		our_value = 0

	var/iconkey = "health-[our_value]"
	var/image/ourstate = icon_cache[iconkey]

	if(!ourstate)
		var/bar_state = "health_bar"
		switch(our_value)
			if(76 to INFINITY)
				bar_state = "health_bar"
			if(51 to 75)
				bar_state = "health_bar_yellow"
			if(26 to 50)
				bar_state = "health_bar_orange"
			else
				bar_state = "health_bar_red"
		var/icon/bar = new('icons/rogue-star/overworld_drone_ui.dmi',bar_state)
		var/icon/frame = new('icons/rogue-star/overworld_drone_ui.dmi',"health_frame")
		if(our_value < 100)
			var/icon/mask = new('icons/rogue-star/overworld_drone_ui.dmi',"mask")
			bar.Blend(mask,ICON_ADD,40 + our_value / 2)

		bar.Blend(frame,ICON_OVERLAY)
		ourstate = image(bar)
		ourstate.appearance_flags = RESET_COLOR|KEEP_APART|PIXEL_SCALE

		icon_cache[iconkey] = ourstate

	icon = ourstate

/obj/effect/landmark/drone_launcher
	name = "drone launcher"
	desc = "Launches drones."
	icon = 'icons/rogue-star/misc.dmi'
	icon_state = "tenna"
	invisibility = 0
/obj/effect/landmark/drone_landsite
	name = "drone landsite"
	desc = "Drones land here"
	icon = 'icons/rogue-star/misc.dmi'
	icon_state = "tenna"
