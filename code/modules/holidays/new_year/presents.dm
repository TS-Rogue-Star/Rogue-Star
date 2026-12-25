/obj/item/weapon/present
	name = "gift"
	desc = "Holiday gift. What's in the box?"
	icon = 'icons/holidays/new_year/presents.dmi'
	icon_state = "gift1"

	var/bad_chance = 0	// Chance of having bad gift
	var/list/gifts = list(
		/obj/item/weapon/reagent_containers/food/snacks/cookie 				= 5,
		/obj/item/weapon/reagent_containers/food/snacks/chocolatebar 		= 3,
		/obj/item/clothing/head/santahat 									= 5,
		/obj/item/weapon/storage/box/snappops 								= 2,
		/obj/item/clothing/accessory/medal/gold						 		= 2,
		/obj/item/toy/blink 												= 2,
		/obj/item/clothing/under/syndicate/tacticool 						= 2,
		/obj/item/toy/sword 												= 2,
		/obj/item/weapon/gun/energy/sizegun 								= 10,
		/obj/item/clothing/suit/syndicatefake 								= 2,
		/obj/item/weapon/storage/fancy/crayons 								= 2,
		/obj/item/toy/plushie			 									= 25,
		/obj/item/weapon/bikehorn 											= 5,
		/obj/item/weapon/soap/deluxe 										= 5,
		/obj/item/instrument/guitar 										= 5,
		/obj/item/weapon/grenade/smokebomb									= 5,
		/obj/item/weapon/corncob											= 3,
		/obj/item/poster/custom												= 3,
		/obj/item/weapon/bikehorn											= 3,
		/obj/item/weapon/gun/projectile/revolver/toy/crossbow				= 3,
		/obj/item/weapon/storage/box/capguntoy								= 3,
		/obj/item/clothing/head/rim_deer 									= 6,
		/obj/item/clothing/head/rim_fox										= 6,
		/obj/item/weapon/reagent_containers/food/snacks/gingerbreadman		= 10,
		/obj/item/weapon/reagent_containers/food/snacks/gingerbreadstar		= 10,
		/obj/item/weapon/reagent_containers/food/snacks/chocolate_bunny		= 10,
		/obj/item/weapon/reagent_containers/food/snacks/lasagna				= 1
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
