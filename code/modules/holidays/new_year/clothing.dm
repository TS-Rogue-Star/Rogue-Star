//////////////////////////////////////////////
////////////Santa suit & hat//////////////////
//////////////////////////////////////////////

/obj/item/clothing/head/santahat
	name = "Santa's hat"
	desc = "Ho ho ho. Merry X-mas!"
	icon_state = "santahat"
	item_state = "santahat"
	icon_override = 'icons/holidays/new_year/mob.dmi'
	flags_inv = BLOCKHEADHAIR
	body_parts_covered = HEAD

/obj/item/clothing/suit/santa
	name = "Santa's suit"
	desc = "Festive!"
	icon_state = "santa"
	item_state = "santa"
	icon_override = 'icons/holidays/new_year/mob.dmi'
	allowed = list(/obj/item) // for stuffing extra special presents

/obj/item/clothing/head/santa_new
	name = "christmas hat"
	desc = "Perfect for hot winter in Siberia, da?"
	icon_state = "santa_s"
	item_state = "santa_s"
	icon = 'icons/holidays/new_year/clothing.dmi'
	icon_override = 'icons/holidays/new_year/mob.dmi'
	flags_inv = HIDEEARS
	cold_protection = HEAD

/obj/item/clothing/head/rim_deer
	name = "deer antlers"
	desc = "A pair of festive deer antlers."
	icon = 'icons/holidays/new_year/clothing.dmi'
	icon_override = 'icons/holidays/new_year/mob.dmi'
	icon_state = "rim_deer"
	item_state = "rim_deer"
	body_parts_covered = 0

/obj/item/clothing/head/rim_rabbit
	name = "rabbit ears"
	desc = "A pair of fluffy rabbit ears."
	icon = 'icons/holidays/new_year/clothing.dmi'
	icon_override = 'icons/holidays/new_year/mob.dmi'
	icon_state = "rim_rabbit"
	item_state = "rim_rabbit"
	body_parts_covered = 0

/obj/item/clothing/head/rim_fox
	name = "fox ears"
	desc = "A pair of fluffy fox ears."
	icon = 'icons/holidays/new_year/clothing.dmi'
	icon_override = 'icons/holidays/new_year/mob.dmi'
	icon_state = "rim_fox"
	item_state = "rim_fox"
	body_parts_covered = 0
