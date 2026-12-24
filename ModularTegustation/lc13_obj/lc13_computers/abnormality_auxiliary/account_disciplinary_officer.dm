/obj/machinery/computer/abnormality_auxiliary/cargo_account/disciplinary_officer
	name = "disciplinary officer console"
	desc = "Provides upgrade options to the facility Disciplinary Officer."
	tgui_interface = "CargoConsoleOfficer"
	console_name = "Disciplinary Officer Console"
	upgrade_categories = list(
		"Disciplinary Officer Specialization Tier 1" = list(),
		"Disciplinary Officer Specialization Tier 2" = list(),
	)
	restricted_role = "Disciplinary Officer"

/obj/machinery/computer/abnormality_auxiliary/cargo_account/disciplinary_officer/ui_data(mob/user)
	. = ..()
	var/list/data = list()

	data["TGUIHeader"] = console_name
	data["TGUISubHeader"] = "Disciplinary Officer upgrade system"

	// start facility upgrade info
	data["Upgrade_points"] = round(SSlobotomy_corp.lob_points, 0.001)

	// preferably this would be in static, but the cost and avaibility needs to be updated whenever an action is performed
	var/list/lvl_1_special_upgrades = list()
	var/list/lvl_2_special_upgrades = list()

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
			if("Disciplinary Officer Specialization Tier 1")
				lvl_1_special_upgrades += upgrade_data
			if("Disciplinary Officer Specialization Tier 2")
				lvl_2_special_upgrades += upgrade_data

	data["lvl1_upgrades"] = lvl_1_special_upgrades
	data["lvl2_upgrades"] = lvl_2_special_upgrades
	// end facility upgrade info
	return data
