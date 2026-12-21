//////////////////////////////////////////////
////////////Santa suit & hat//////////////////
//////////////////////////////////////////////

/obj/item/clothing/head/santahat
	name = "Santa's hat"
	desc = "Ho ho ho. Merry X-mas!"
	icon_state = "santahat"
	flags_inv = BLOCKHEADHAIR
	body_parts_covered = HEAD

/obj/item/clothing/suit/santa
	name = "Santa's suit"
	desc = "Festive!"
	icon_state = "santa"
	item_state = "santa"
	allowed = list(/obj/item) // for stuffing extra special presents

/obj/item/clothing/head/santa
	name = "christmas hat"
	desc = "Perfect for hot winter in Siberia, da?"
	icon_state = "santa"
	item_state = "santa"
	flags_inv = HIDEEARS
	cold_protection = HEAD

/obj/item/clothing/under/sexy_santa
	name = "sexy santa suit"
	desc = "Prepare to jingle all the bells."
	icon = 'icons/holidays/new_year/clothing.dmi'
	icon_state = "sexy_santa"
	item_state = "sexy_santa"
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 10, rad = 0)

/obj/item/clothing/head/rim_deer
	name = "deer antlers"
	desc = "A pair of festive deer antlers."
	icon = 'icons/holidays/new_year/clothing.dmi'
	icon_state = "rim_deer"
	body_parts_covered = 0

/obj/item/clothing/head/rim_rabbit
	name = "rabbit ears"
	desc = "A pair of fluffy rabbit ears."
	icon = 'icons/holidays/new_year/clothing.dmi'
	icon_state = "rim_rabbit"
	body_parts_covered = 0

/obj/item/clothing/head/rim_fox
	name = "fox ears"
	desc = "A pair of fluffy fox ears."
	icon = 'icons/holidays/new_year/clothing.dmi'
	icon_state = "rim_fox"
	body_parts_covered = 0
