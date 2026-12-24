/obj/machinery/vending/lobotomy/control
	name = "\improper Clerk Vendor"
	desc = "A vending machine for clerks by the control team. The items inside are only usable by clerks."
	icon_state = "control"
	light_icon_state = "training-light-mask"
	icon_deny = null
	vend_reply = "Enjoy your short life!"
	default_price = 300
	products = list(
	/obj/item/clerkbot_gadget = 100, // Costs 250
	/obj/item/hypo_upgrade/cap_increase = 100,
	/obj/item/safety_kit = 100, // Costs 300
	/obj/item/trait_injector/shrimp_injector = 100,
	/obj/item/reagent_containers/hypospray/emais = 100,
	)
	product_slogans = "Clerk lives matter! Nope, couldn't say it with a straight face!"
	product_ads = "Come spend your money here!"
