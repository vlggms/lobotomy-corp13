#define FACILITY_UPGRADES "Facility Upgrades"

// Base item for non-manager consoles to save on code copypasta.
/obj/machinery/computer/abnormality_auxiliary/cargo_account
	name = "debug console"
	desc = "If you see this, call a coder."
	icon_screen = "aux"
	/// Currently selected console page
	page = FACILITY_UPGRADES
	/// All possible pages
	all_pages = list(
		FACILITY_UPGRADES,
	)
	tgui_interface = "CargoConsoleFacility"
	var/console_name = "Debug Console"
	var/list/upgrade_categories = list(
		"Facility" = list(),
		"Unsorted" = list(),
	)
	// The restricted role variable should only be used for role-restricted accounts such as the officer accounts.
	var/restricted_role

/obj/machinery/computer/abnormality_auxiliary/cargo_account/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	if(user?.client?.prefs.auxiliary_console_tgui == TRUE)
		ui = SStgui.try_update_ui(user, src, ui)
		if(!ui)
			ui = new(user, src, tgui_interface)
			ui.open()
			ui.set_autoupdate(TRUE)
		return

	var/dat
	for(var/p in all_pages)
		dat += "<A href='byond://?src=[REF(src)];set_page=[p]'>[p == page ? "<b><u>[p]</u></b>" : "[p]"]</A>"
	dat += "<A href='byond://?src=[REF(src)];switch_style=1'>Switch UI style to TGUI</A>"
	dat += "<hr>"
	switch(page)
		if(FACILITY_UPGRADES)
			dat += "<b>LOB Points:</b> [round(SSlobotomy_corp.lob_points, 0.001)]"
			dat += "<hr>"
			for(var/datum/facility_upgrade/F in SSlobotomy_corp.upgrades)
				if(!F.CanShowUpgrade())
					continue
				if(!(F.category in upgrade_categories))
					continue
				upgrade_categories[F.category] |= F
			for(var/i = 1 to length(upgrade_categories))
				var/cat = upgrade_categories[i]
				if(!LAZYLEN(upgrade_categories[cat]))
					continue
				dat += "<b>[cat]</b><br>"
				for(var/datum/facility_upgrade/F in upgrade_categories[cat])
					dat += "- [F.CanUpgrade() ? "<A href='byond://?src=[REF(src)];upgrade=[F.name]'>Upgrade \[[F.cost]\]</A> " : (F.value >= F.max_value ? "" : "\[[F.cost]\] ")]<b>[F.name]</b>: [F.DisplayValue()]"
					var/info = html_encode(F.PrintOutInfo())
					if(F.info)
						dat += " - <A href='byond://?src=[REF(src)];info=[info]'>Info</A> <br>"
					else
						dat += "<br>"
				if(i != length(upgrade_categories))
					dat += "<hr>"
	var/datum/browser/popup = new(user, "abno_auxiliary", console_name, 480, 640)
	popup.set_content(dat)
	popup.open()
	return

/obj/machinery/computer/abnormality_auxiliary/cargo_account/Topic(href, href_list)
	. = ..()
	if(ishuman(usr))
		usr.set_machine(src)
		add_fingerprint(usr)
		// Basic topics
		if(href_list["set_page"])
			var/new_page = href_list["set_page"]
			if((new_page in all_pages) && new_page != page)
				page = new_page
				playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
				updateUsrDialog()
				return TRUE
			return FALSE

		// Facility upgrade topics
		if(href_list["upgrade"])
			var/datum/facility_upgrade/U = GetFacilityUpgrade(href_list["upgrade"])
			if(!istype(U) || !U.CanUpgrade())
				updateUsrDialog()
				return FALSE
			if(restricted_role)
				if(usr.mind.assigned_role != restricted_role)
					updateUsrDialog()
					to_chat(usr, span_warning("Only the [restricted_role] can buy this."))
					playsound(get_turf(src), 'sound/machines/terminal_prompt_deny.ogg', 50, TRUE)
					return
			U.Upgrade()
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
			updateUsrDialog()
			return TRUE
		if(href_list["info"])
			var/dat = html_decode(href_list["info"])
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
			var/datum/browser/popup = new(usr, "upgrade_info", console_name, 340, 400)
			popup.set_content(dat)
			popup.open()
			return

/obj/machinery/computer/abnormality_auxiliary/cargo_account/ui_static_data(mob/user)
	. = ..()
	var/list/data = list()
	var/is_admin
	if(user.client.holder)
		is_admin = TRUE
	else
		is_admin = FALSE
	data["is_admin"] = is_admin // used to determine if we unlock special admin-only options
	return data


/obj/machinery/computer/abnormality_auxiliary/cargo_account/ui_act(action, list/params)
	. = ..()
	switch(action)
		if("Switch Style")
			if(!usr.client.prefs)
				return
			usr.client.prefs.auxiliary_console_tgui = FALSE
			usr.client.prefs.save_preferences()
			ui_interact(usr)

		if("Buy Upgrade") // Buys an upgrade, looking for a parameter that is given to the upgrade thats being bought on the TGUI side
			var/datum/facility_upgrade/U = locate(params["selected_upgrade"]) in SSlobotomy_corp.upgrades
			if(!istype(U) || !U.CanUpgrade())
				return
			if(restricted_role)
				if(usr.mind.assigned_role != restricted_role)
					to_chat(usr, span_warning("Only the [restricted_role] can buy this."))
					playsound(get_turf(src), 'sound/machines/terminal_prompt_deny.ogg', 50, TRUE)
					return
			log_action(usr,
				message_override = "[usr] has purchased the [U.name] facility upgrade"
			)
			U.Upgrade()
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
		if("Info")
			var/datum/facility_upgrade/U = locate(params["selected_upgrade"]) in SSlobotomy_corp.upgrades
			if(!istype(U))
				return
			var/dat = U.PrintOutInfo()
			var/datum/browser/popup = new(usr, "upgrade_info", console_name, 340, 400)
			popup.set_content(dat)
			popup.open()
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
			return

		if("Change LOB Points")
			var/amount = params["LOB_amount"]
			if(!log_action(usr, admin_action = TRUE,
				message_override = "[usr] has used admin powers to [amount > 0 ? "add" : "remove"] [amount] LOB point[(amount > 1 || amount < -1) ? "s" : ""] in the auxiliary console"
			))
				update_static_data_for_all_viewers()
				return
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
			SSlobotomy_corp.lob_points += amount

		else // something bad happened, refresh the data and it hopefully fixes itself
			update_static_data_for_all_viewers()
