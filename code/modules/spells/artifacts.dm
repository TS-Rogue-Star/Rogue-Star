//////////////////////Scrying orb//////////////////////

/obj/item/weapon/scrying
	name = "scrying orb"
	desc = "An incandescent orb of otherworldly energy, staring into it gives you vision beyond mortal means."
	icon = 'icons/obj/projectiles.dmi'
	icon_state = "bluespace"
	throw_speed = 3
	throw_range = 7
	throwforce = 10
	damtype = BURN
	force = 10
	hitsound = 'sound/items/welder2.ogg'
	var/universal = FALSE // RS Add: Universal wizard (Lira, April 2026)

/obj/item/weapon/scrying/attack_self(mob/user as mob)
	if(!universal && (user.mind && !wizards.is_antagonist(user.mind))) // RS Edit: Universal wizard (Lira, April 2026)
		to_chat(user, "<span class='warning'>You stare into the orb and see nothing but your own reflection.</span>")
		return

	to_chat(user, "<span class='info'>You can see... everything!</span>")
	visible_message("<span class='danger'>[user] stares into [src], their eyes glazing over.</span>")

	// RS Edit Start: No dchat for scrying ghosts (Lira, April 2026)
	var/mob/observer/dead/scrying_ghost = user.ghostize(1)
	if(!scrying_ghost)
		return
	scrying_ghost.forbid_seeing_deadchat = TRUE
	user.setTeleop(scrying_ghost)
	announce_ghost_joinleave(scrying_ghost, 1, "You feel that they used a powerful artifact to [pick("invade","disturb","disrupt","infest","taint","spoil","blight")] this place with their presence.")
	// RS Edit End
	return

// RS Add: Universal wizard (Lira, April 2026)
/obj/item/weapon/scrying/universal
	name = "universal scrying orb"
	desc = "An incandescent orb of otherworldly energy, set to focus for the magically uninitiated."
	universal = TRUE
