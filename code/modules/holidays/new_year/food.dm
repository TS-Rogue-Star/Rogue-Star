/obj/item/weapon/reagent_containers/food/snacks/gingerbreadman
	name = "gingerbread man"
	desc = "A little gingerbread man."
	icon = 'icons/holidays/new_year/food.dmi'
	icon_state = "gingerbread_man"
	filling_color = "#dbc94f"
	nutriment_amt = 3
	nutriment_desc = list("gingerbread" = 3)
	bitesize = 1

/obj/item/weapon/reagent_containers/food/snacks/gingerbreadman/Initialize()
	. = ..()
	reagents.add_reagent("sugar", 2)

/obj/item/weapon/reagent_containers/food/snacks/gingerbreadstar
	name = "gingerbread star"
	desc = "A little gingerbread star covered in icing."
	icon = 'icons/holidays/new_year/food.dmi'
	icon_state = "gingerbread_star"
	filling_color = "#dbc94f"
	nutriment_amt = 2
	nutriment_desc = list("gingerbread" = 2, "icing" = 1)
	bitesize = 1

/obj/item/weapon/reagent_containers/food/snacks/gingerbreadstar/Initialize()
	. = ..()
	reagents.add_reagent("sugar", 3)

/obj/item/weapon/reagent_containers/food/snacks/candy/lollipop
	name = "lollipop"
	desc = "A sweet lollipop on a stick."
	icon = 'icons/holidays/new_year/food.dmi'
	icon_state = "lollipop"
	filling_color = "#f2f2f2"
	nutriment_amt = 0
	bitesize = 2

/obj/item/weapon/reagent_containers/food/snacks/candy/lollipop/Initialize()
	. = ..()
	reagents.add_reagent("sugar", 10)

/obj/item/weapon/reagent_containers/food/snacks/chocolate_bunny
	name = "chocolate bunny"
	desc = "A chocolate bunny."
	icon = 'icons/holidays/new_year/food.dmi'
	icon_state = "choco_rabbit"
	filling_color = "#7d5f46"
	nutriment_amt = 1
	nutriment_desc = list("chocolate" = 1)
	bitesize = 2

/obj/item/weapon/reagent_containers/food/snacks/chocolate_bunny/Initialize()
	. = ..()
	reagents.add_reagent("sugar", 3)
	reagents.add_reagent("coco", 4)
