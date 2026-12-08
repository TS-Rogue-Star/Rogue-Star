/obj/item/weapon/cell/attack_self(mob/living/user as mob)
//	var/coefficient = 0.9 // Available to adjust later if needed, adding in more than a 10% loss on top of how much it drains your nutrition to refill the battery feels like a bit much.
// User must be an Electrovore, the cell must have power, and the intent must be set to harm or help when used in hand
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/batterylicker = user
	if(!batterylicker.species.electrovore)
		return
	if(!maxcharge)
		return
	if(batterylicker.a_intent == I_GRAB && batterylicker.species.organic_food_coeff == 0 && batterylicker.nutrition)
		batterylicker.recharge_powercell(src)
	if(!charge)
		batterylicker.show_message("<span class='warning'>You take a look at \the [src] and notice it has nothing in it!</span>")
		return
	if(batterylicker.a_intent == I_HURT)
		batterylicker.drain_powercell(src)

/mob/living/proc/drain_powercell(var/lickable)
	setClickCooldown(get_attack_speed())
	if(!ishuman(usr))
		return
	var/mob/living/carbon/human/user = usr
	if(!user.species?.electrovore)
		return
	if(!lickable)
		return

	var/totransfer = 0
	var/max_transfer = 1500
	var/obj/item/weapon/cell/our_cell

	if(istype(lickable, /obj/machinery/power/apc))
		var/obj/machinery/power/apc/our_apc = lickable
		if(!our_apc.cell)
			to_chat(user, "\The [our_apc] doesn't have a cell...")
			return
		our_cell = our_apc.cell
		our_apc.charging = 0
		our_apc.update_icon()
		max_transfer = 375

	if(istype(lickable, /obj/item/weapon/cell))
		our_cell = lickable

	totransfer = min(our_cell.charge,max_transfer)
	our_cell.use(totransfer)
	our_cell.update_icon()

	if(!totransfer)
		to_chat(user, SPAN_WARNING("\The [our_cell] is dry..."))
		return

	user.visible_message(span_red("[user] causes sparks to emit from \the [lickable] as it loses its charge!"), SPAN_WARNING("Sparks fly from \the [lickable] as you drain energy from it!"), runemessage = "slorp. . .")
	adjust_nutrition((totransfer / 15) * 0.95)	//Transfer loses 5%
	var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
	s.set_up(3, 0, get_turf(src))
	s.start()

/mob/living/proc/recharge_powercell(var/lickable)
	setClickCooldown(get_attack_speed())
	if(nutrition < 50)
		to_chat(usr, SPAN_WARNING("You're too drained to give up any energy..."))
		return
	if(!ishuman(usr))
		return
	var/mob/living/carbon/human/user = usr
	if(!user.species.electrovore)
		return
	if(!lickable)
		return

	var/obj/item/weapon/cell/our_cell
	var/mult = 0.2
	if(istype(lickable, /obj/machinery/power/apc))
		var/obj/machinery/power/apc/our_apc = lickable
		if(our_apc.cell)
			our_cell = our_apc.cell
			mult = 0.05
		else
			to_chat(user, SPAN_WARNING("There is no cell in \the [our_apc]..."))
			return
		our_apc.charging = 1
		our_apc.update_icon()
	if(istype(lickable, /obj/item/weapon/cell))
		our_cell = lickable

	if(!our_cell.maxcharge)
		to_chat(user, "\The [our_cell] can't be charged.")
		return
	if(our_cell.charge == our_cell.maxcharge)
		to_chat(user, "\The [our_cell] is full and won't accept any more charge.")
		return

	user.visible_message(SPAN_NOTICE("[user] squeezes \the [our_cell] tightly, and charges it!") ,SPAN_WARNING("Power surges from you and flows into \the [our_cell], increasing its charge!"), runemessage = "slorp. . .")
	var/totransfer = round(nutrition * mult)
	var/to_cell = round((totransfer * 15) * 0.95) //Transfer loses 5%
	if(to_cell + our_cell.charge > our_cell.maxcharge)
		to_cell = our_cell.maxcharge - our_cell.charge
		totransfer = round(to_cell / 15)
	adjust_nutrition(-totransfer)
	our_cell.give(to_cell)
	our_cell.update_icon()
