// Console for all the random managerial stuff like calling rabbits or starting core suppressions
/obj/machinery/computer/abnormality_auxiliary
	name = "auxiliary debug console"
	desc = "Should not be here. Tell an admin if you see this."
	resistance_flags = INDESTRUCTIBLE
	icon_screen = "aux"
	/// Currently selected console page
	var/page
	/// All possible pages
	var/list/all_pages = list(
	)
	var/tgui_interface

/obj/machinery/computer/abnormality_auxiliary/Initialize()
	. = ..()
	GLOB.lobotomy_devices += src
	flags_1 |= NODECONSTRUCT_1

/obj/machinery/computer/abnormality_auxiliary/Destroy()
	GLOB.lobotomy_devices -= src
	return ..()

/obj/machinery/computer/abnormality_auxiliary/Topic(href, href_list)
	. = ..()
	if(href_list["switch_style"])
		if(!usr.client.prefs)
			return FALSE

		usr.client.prefs.auxiliary_console_tgui = TRUE
		usr.client.prefs.save_preferences()
		ui_interact(usr)
		return TRUE

	if(.)
		return .

// TGUI stuff onwards, all beware ye who enter
// gather all the assets needed for optional decorative stuff
/datum/asset/simple/sephirah
	assets = list(
		// upper layer

		"SEPHIRAH.yellow.png" = icon('icons/obj/plushes.dmi', "malkuth"),
		"SEPHIRAH.purple.png" = icon('icons/obj/plushes.dmi', "yesod"),
		"SEPHIRAH.green.png" = icon('icons/obj/plushes.dmi', "netzach"),
		"SEPHIRAH.orange.png" = icon('icons/obj/plushes.dmi', "hod"),

		// middle layer

		// command overriden
		"SEPHIRAH.blue.png" = icon('icons/obj/plushes.dmi', "chesed"),
		"SEPHIRAH.red.png" = icon('icons/obj/plushes.dmi', "gebura"),

		// lower layer

		// extraction overriden
		"SEPHIRAH.white.png" = icon('icons/obj/plushes.dmi', "hokma"),

		// icon overrides

		"SEPHIRAH.AYIN.png" = icon('icons/obj/plushes.dmi', "ayin"),
		"SEPHIRAH.TWINS.png" = icon('icons/obj/plushes.dmi', "lisa"),
		"SEPHIRAH.BINAH.png" = icon('icons/obj/plushes.dmi', "binah"),

	)

/obj/machinery/computer/abnormality_auxiliary/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/sephirah),
	)

/obj/machinery/computer/abnormality_auxiliary/ui_act(action, list/params)
	. = ..()
	if(. && !usr.client.holder) // the usr.client.holder check allows admins to bypass the typical TGUI proximity checks
		return

/**
 * Logs interactions with the console
 *
 * arguments:
 * (required) console_user = the user that is using the console (usr)
 * (optional) admin_action = if the current action should be restricted for only admins
 * (optional/required) message_override = if set on any value other than FALSE, the logging message will be replaced by it
 */
/obj/machinery/computer/abnormality_auxiliary/proc/log_action(mob/console_user, admin_action = FALSE, message_override = FALSE)
	if(!console_user)
		CRASH("user not provided in (/obj/machinery/computer/abnormality_auxiliary/proc/log_action)")

	if(!admin_action)
		if(message_override)
			log_game(message_override)
			message_admins(message_override)
			return TRUE
		else // if you are going to use it on non-admin actions, you need a message because we have actually no clue whats happening
			CRASH("message_override not set up on a non-admin action within the TGUI [name] whilst its mandatory!")

	var/is_admin = console_user.client.holder
	if(!is_admin)
		message_admins("[usr] has used an admin-only option in the [name] TGUI whilst not an admin!")
		return FALSE

	if(message_override)
		log_game(message_override)
		message_admins(message_override)
		return TRUE

	log_game("[usr] has used admin powers to trigger an admin-only action in the [name]")
	message_admins("[usr] has used admin powers to trigger an admin-only action in the [name]")
	return TRUE
