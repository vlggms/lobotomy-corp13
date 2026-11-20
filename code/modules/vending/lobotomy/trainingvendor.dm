/obj/machinery/vending/lobotomy/training
	name = "\improper Training Team Vendor"
	desc = "A vending machine for the training team."
	icon_state = "training"
	light_icon_state = "welfare-light-mask"
	icon_deny = null
	vend_reply = "Tool vended."
	default_price = 20
	products = list(
	/obj/item/pinpointer/wayfinding = 100, // costs 1
	/obj/item/lightreplacer = 100, // cost 5
	/obj/item/storage/toolbox/mechanical = 100,
	/obj/item/reagent_containers/spray/chemsprayer/janitor/clerk = 100,
	/obj/item/mop/advanced/lc13 = 100,
	/obj/item/extinguisher = 100,
	/obj/item/extinguisher/mini = 100, // cost 40
	/obj/item/stock_parts/cell/super = 100, // cost 100
	)
	product_slogans = "Hey! Listen!;Clean up in aisle 4!"
	product_ads = "Clean up, chop chop!"
