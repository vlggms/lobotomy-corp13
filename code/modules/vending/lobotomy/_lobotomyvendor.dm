/obj/machinery/vending/lobotomy
	name = "\improper Debug Vendor"
	desc = "A vending machine for testing. Report this to an admin."
	icon_state = "generic" //Placeholder
	icon_deny = null
	req_access = null //Shouldn't need access on lc13, can be changed
	vend_reply = "ERROR."
	products = list(/obj/item/food/bread/bongbread = 20,
	)

	refill_canister = null //Refill it with the clothing of the dead.
	payment_department = ACCOUNT_SRV //Placeholder. Has no impact on gameplay since everything is 0.
	var/light_icon_state = null

/obj/machinery/vending/lobotomy/Initialize()
	. = ..()

/obj/machinery/vending/lobotomy/canLoadItem(obj/item/I,mob/user)
	return (I.type in products)

/obj/machinery/vending/lobotomy/update_overlays()
	. = ..()
	SSvis_overlays.remove_vis_overlay(src, managed_vis_overlays) // Clear old overlays
	SSvis_overlays.add_vis_overlay(src, icon, light_icon_state, layer, plane, dir)
	SSvis_overlays.add_vis_overlay(src, icon, light_icon_state, layer, EMISSIVE_PLANE, dir)
