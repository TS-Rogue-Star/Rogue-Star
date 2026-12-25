/obj/item/weapon/present
	name = "gift"
	desc = "Holiday gift. What's in the box?"
	icon = 'icons/holidays/new_year/presents.dmi'
	icon_state = "gift1"

	var/bad_chance = 0	// Chance of having bad gift
	var/list/gifts = list(
		/obj/item/weapon/reagent_containers/food/snacks/cookie 				= 12,
		/obj/item/weapon/reagent_containers/food/snacks/chocolatebar 		= 11,
		/obj/item/clothing/head/santahat 									= 6,
		/obj/item/weapon/storage/box/snappops 								= 3,
		/obj/item/clothing/accessory/medal/gold						 		= 5,
		/obj/item/toy/blink 												= 3,
		/obj/item/clothing/under/syndicate/tacticool 						= 3,
		/obj/item/toy/sword 												= 3,
		/obj/item/weapon/gun/energy/sizegun 								= 13,
		/obj/item/clothing/suit/syndicatefake 								= 2,
		/obj/item/weapon/storage/fancy/crayons 								= 2,
		/obj/item/toy/plushie			 									= 30,
		/obj/item/weapon/soap/deluxe 										= 5,
		/obj/item/instrument/guitar 										= 6,
		/obj/item/instrument/drumkit										= 6,
		/obj/item/weapon/grenade/smokebomb									= 5,
		/obj/item/weapon/corncob											= 3,
		/obj/item/poster/custom												= 3,
		/obj/item/weapon/bikehorn											= 3,
		/obj/item/weapon/gun/projectile/revolver/toy/crossbow				= 3,
		/obj/item/weapon/storage/box/capguntoy								= 3,
		/obj/item/clothing/head/rim_deer 									= 8,
		/obj/item/clothing/head/rim_fox										= 8,
		/obj/item/weapon/reagent_containers/food/snacks/gingerbreadman		= 15,
		/obj/item/weapon/reagent_containers/food/snacks/gingerbreadstar		= 15,
		/obj/item/weapon/reagent_containers/food/snacks/chocolate_bunny		= 15,
		/obj/item/weapon/reagent_containers/food/snacks/lasagna				= 1,
		/obj/item/instrument/piano_synth/advanced							= 0.1,

		/obj/item/toy/plushie/lasagna										= 7 //im always was evil

	)

/obj/item/weapon/present/Initialize(mapload)
	. = ..()
	icon_state = "gift[rand(1, 9)]"
	pixel_x = rand(-6, 6)
	pixel_y = rand(-6, 1)

/obj/item/weapon/present/attack_self(mob/user)
	var/giftselect = pickweight(gifts)
	var/obj/item/present
	if(giftselect == /obj/item/toy/plushie)
		var/static/list/gift_plushies = subtypesof(/obj/item/toy/plushie) - typesof(
			/obj/item/toy/plushie/fluff,
			/obj/item/toy/plushie/mouse/fluff,
			/obj/item/toy/plushie/snakeplushie/fluff,
			/obj/item/toy/plushie/portal
		) - list(
			/obj/item/toy/plushie/borgplushie/drake,
			/obj/item/toy/plushie/squid,
			/obj/item/toy/plushie/therapy
		)
		giftselect = pick(gift_plushies)

	// Checks for jobbans and increases chance of bad gift
	if(job_master)
		for(var/datum/job/job in job_master.occupations)
			if(jobban_isbanned(user, job.title))
				bad_chance += 5

	user.visible_message(
		"<span class='notice'>[user] carefully opens \the [src].</span>",
		"<span class='notice'>You carefully open \the [src].</span>"
	)
	playsound(src, 'sound/bureaucracy/papercrumple.ogg', 50, 1)

	// For absolutely bad players we have special presents ;D
	if(bad_chance >= 30)
		for(var/i in 1 to 3)
			new /obj/item/weapon/ore/coal/special(get_turf(src))
		if(prob(5) && ishuman(user))
			var/mob/living/carbon/human/H = user
			if(H.h_style != "Bald")
				H.visible_message(
					"[user] begins balding.",
					"<span class='notice'>You become bald from shame.</span>"
				)
				H.h_style = "Bald"
				H.update_hair()
		qdel(src)
		return

	if(prob(bad_chance))
		present = new /obj/item/weapon/ore/coal/special(get_turf(src))
	else
		present = new giftselect(get_turf(src))

	user.drop_from_inventory(src)
	qdel(src)
	user.put_in_hands(present)

/obj/item/weapon/present/special
	desc = "Gift wrapping of this is extraordinarily beautiful."

/obj/item/weapon/ore/coal/special
	name = "coal"
	desc = "You've been a bad boy this year."

/obj/item/toy/plushie/goat
	name = "Goat 2327"
	desc = "New Year is the Year of the Goat! Meet the plush goat of the year!"
	icon_state = "realgoat"
	icon = 'icons/holidays/new_year/plushes.dmi'
	drop_sound = "sound/items/goatsound.ogg"
	pokephrase = "BAAAAAA!"

/obj/item/toy/plushie/goat/attack_self(mob/user as mob)
	if(cooldown < world.time - 35)
		to_chat(user, "<span class='notice'>You press [src], and it emits a GOAAAT noise!</span>")
		playsound(src, 'sound/items/goatsound.ogg', 20, 1)
		cooldown = world.time

/obj/item/toy/plushie/goat_talon
	name = "Goat Lori"
	desc = "This plush toy reminds of something from past centuries, but it’s made in a different design made by Talon LLC, and it’s also a GOAT. After all, it’s 2327, the Year of the Goat?!"
	icon_state = "goat"
	icon = 'icons/holidays/new_year/plushes.dmi'
	pokephrase = "Beeeeep!"
	var/cooldown = 0

/obj/item/toy/plushie/goat_talon/attack_self(mob/user as mob)
	if(cooldown < world.time - 35)
		to_chat(user, "<span class='notice'>You press [src], and it emits a robotic noise!</span>")
		playsound(src, 'sound/voice/roboboop.ogg', 50, 1)
		cooldown = world.time
