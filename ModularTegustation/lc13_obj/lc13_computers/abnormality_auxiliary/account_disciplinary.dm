/obj/machinery/computer/abnormality_auxiliary/cargo_account/disciplinary
	name = "disciplinary team console"
	desc = "Used for various services provided by the disciplinary department."
	console_name = "Disciplinary Team Console"
	upgrade_categories = list(
		"Disciplinary" = list(),
	)

/obj/machinery/computer/abnormality_auxiliary/cargo_account/disciplinary/ui_data(mob/user)
	. = ..()
	var/list/data = list()
	data["TGUIHeader"] = console_name
	data["TGUISubHeader"] = "Disciplinary Team upgrade system"

	// start facility upgrade info
	data["Upgrade_points"] = round(SSlobotomy_corp.lob_points, 0.001)

	// preferably this would be in static, but the cost and avaibility needs to be updated whenever an action is performed
	var/list/abnormality_upgrades = list()

	for(var/thing in SSlobotomy_corp.upgrades)
		var/datum/facility_upgrade/upgrade = thing
		if(!upgrade.CanShowUpgrade())
			continue

		var/available = TRUE
		if(upgrade.value >= upgrade.max_value)
			available = FALSE

		var/modified_upgrade_name
		if(upgrade.value == 0) // if the upgrade is just a toggle, there's no point in showing its value now, is there?
			modified_upgrade_name = upgrade.name
		else
			modified_upgrade_name = "[upgrade.name] ([upgrade.DisplayValue() ? upgrade.DisplayValue() :upgrade.value])"


		var/list/upgrade_data = list(list(
			"name" = modified_upgrade_name,
			"ref" = REF(upgrade),
			"cost" = upgrade.cost,
			"available" = available,
		))

		var/upgrade_category = upgrade.category
		switch(upgrade_category) // sort them into different lists depending on what category they fit in
			if("Disciplinary")
				abnormality_upgrades += upgrade_data

	data["abnormality_upgrades"] = abnormality_upgrades
	// end facility upgrade info
	return data
