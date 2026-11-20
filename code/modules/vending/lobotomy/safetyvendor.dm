/obj/machinery/vending/lobotomy/safety
	name = "\improper Safety Team Vendor"
	desc = "A vending machine for the safety team."
	icon_state = "safety"
	light_icon_state = "safety-light-mask"
	icon_deny = null
	vend_reply = "Item vended."
	default_price = 100
	products = list(
		//Medical
		/obj/item/clothing/gloves/color/latex/nitrile = 100, // cost 5
		/obj/item/storage/firstaid/regular = 100, // cost 10
		/obj/structure/closet/crate/freezer/surplus_limbs = 100, // cost 50
		/obj/item/reagent_containers/hypospray/medipen/safety/rcorp = 100, // all of these cost 50
		/obj/item/reagent_containers/hypospray/medipen/safety/kcorp = 100,
		/obj/item/reagent_containers/hypospray/medipen/safety/lcorp = 100,
		/obj/item/storage/box/bodybags = 100, // cost 60
		/obj/item/safety_bandage/kcorp = 100, // default price of 100 for these
		/obj/item/safety_bandage/mcorp = 100,
		/obj/item/safety_bandage/hcorp = 100,
		/obj/item/serpentspoison = 100,
		/obj/item/ego_weapon/ranged/flammenwerfer = 100,
		/obj/item/work_console_upgrade/chemical_extraction_attachment = 100, // cost 150
		/obj/structure/closet/crate/science/abnochem_startercrate = 100, // cost 250
		/obj/item/storage/firstaid/revival = 100, // cost 300
		/obj/item/shears = 100, // cost 1050
	)
	product_slogans = "Now with less side effects!;Probably not bad for you!;I got a healin' feelin!"
	product_ads = "It's what the agents crave!;Enkephalin use may have side effects including drowsiness, hallucinations, and...."
