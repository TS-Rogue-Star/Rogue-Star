//burn after reading

/obj/item/device/flashlight/lamp/fir
	name = "xmas tree"
	desc = "Goodbye, happy holidays..."
	icon = 'icons/holidays/new_year/furtree.dmi'
	icon_state = "tree"
	light_range = 5
	anchored = TRUE
	layer = 4.1

/obj/item/device/flashlight/lamp/fir/attackby(obj/item/I, mob/user, params)
	if(I.is_wrench())
		to_chat(user, "<span class='notice'>You begin [anchored ? "unwrenching" : "wrenching"] \the [src].</span>")
		playsound(src, 'sound/items/Ratchet.ogg', 50, 1)
		if(do_after(user, 4 SECONDS, target = src))
			anchored = !anchored
			to_chat(user, "<span class='notice'>You [anchored ? "wrench" : "unwrench"] \the [src].</span>")
		return
	return ..()

/obj/item/device/flashlight/lamp/fir/attack_hand(mob/user)
	return

/obj/item/device/flashlight/lamp/fir/Initialize(mapload)
	. = ..()
	var/matrix/M = matrix()
	M.Scale(1.4, 1.4)
	transform = M
