/// LC13 versions of various medical devices.
/obj/machinery/sleeper/facility
	icon_state = "sleeper_s"
	controls_inside = TRUE
	possible_chems = list(
		list(/datum/reagent/medicine/helapoeisis, /datum/reagent/medicine/enkephalin, /datum/reagent/medicine/bolus,  /datum/reagent/medicine/epinephrine),
		list(),
		list(),
		list()
	)

/obj/machinery/hatchery
	name = "prototype hatchery"
	desc = "A high-tech machine that can bring dead agents back to life. Interact with this to see some more info."
	icon = 'icons/obj/machines/body_preservation.dmi'
	icon_state = "bpu"
	var/icon_state_animation = "bpu_animation"
	var/icon_failure = "bpu_failure"
	var/clone_delay_seconds = 90
	density = TRUE
	layer = BELOW_OBJ_LAYER
	use_power = NO_POWER_USE
	var/revival_attribute_penalty = -6
	var/static/list/stored_bodies = list() // Static vars are the same across all objects. This saves on performance vs making a datum or global
	var/static/list/player_lives = list()
	var/signal_registered = FALSE // Allows a new hatchery to recieve a signal if one is somehow deleted.
	var/flick_cooldown_time = 2 SECONDS
	var/flick_cooldown
	resistance_flags = INDESTRUCTIBLE
	max_integrity = 1000000

/obj/machinery/hatchery/Initialize()
	. = ..()
	if(!length(GLOB.hatcheries))
		RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(TryPreserveBody)) // only the first hatchery starts storing information on bodies
		RegisterSignal(SSdcs, COMSIG_GLOB_ORDEAL_END, PROC_REF(RestoreLives)) // only the first hatchery restores lives
		signal_registered = TRUE
	GLOB.hatcheries += src

/obj/machinery/hatchery/Destroy()
	GLOB.hatcheries -= src
	if(signal_registered)
		var/obj/machinery/hatchery/newhatchery = pick(GLOB.hatcheries)
		if(newhatchery) // If we have no other hatcheries, Initialize() will handle this for us.
			newhatchery.RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(TryPreserveBody))
	..()

/obj/machinery/hatchery/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/bodypart/head))
		var/obj/item/bodypart/head/newmob = I
		if(!newmob.brainmob)
			FailureResponse("ERROR: No signs of life.")
			return
		if(GetCoreSuppression(/datum/suppression/safety))
			FailureResponse("ERROR: Machinery is stalled due to anomalous readings.")
			return FALSE
		newmob.brainmob.notify_ghost_cloning("Your head is being placed in the hatchery!")
		newmob.brainmob.grab_ghost()
		if(RevivePreCheck(newmob, null, newmob.brainmob.real_name, newmob.brainmob.ckey, newmob.brainmob.mind, newmob.brainmob.client))
			to_chat(user, span_warning("You start placing [I] into the hatchery."))
			if(!do_after(user, 2 SECONDS, target = I))
				return
			newmob.brainmob.grab_ghost()
			if(!RevivePreCheck(newmob, null, newmob.brainmob.real_name, newmob.brainmob.ckey, newmob.brainmob.mind, newmob.brainmob.client))
				return
			if(revive_body(newmob.brainmob.real_name, newmob.brainmob.ckey, TRUE))
				qdel(I)
	else if(istype(I, /obj/item/organ/brain))
		var/obj/item/organ/brain/newmob = I
		if(!newmob.brainmob)
			FailureResponse("ERROR: No signs of life.")
			return
		if(GetCoreSuppression(/datum/suppression/safety))
			FailureResponse("ERROR: Machinery is stalled due to anomalous readings.")
			return FALSE
		newmob.brainmob.notify_ghost_cloning("Your brain is being placed in the hatchery!")
		newmob.brainmob.grab_ghost()
		if(RevivePreCheck(newmob, null, newmob.brainmob.real_name, newmob.brainmob.ckey, newmob.brainmob.mind, newmob.brainmob.client))
			to_chat(user, span_warning("You start placing [I] into the hatchery."))
			if(!do_after(user, 2 SECONDS, target = I))
				return
			newmob.brainmob.grab_ghost()
			if(!RevivePreCheck(newmob, null, newmob.brainmob.real_name, newmob.brainmob.ckey, newmob.brainmob.mind, newmob.brainmob.client))
				return
			if(revive_body(newmob.brainmob.real_name, newmob.brainmob.ckey, TRUE))
				qdel(I)
	else
		FailureResponse("ERROR: Unknown error. Contact an administrator.")

/obj/machinery/hatchery/proc/RevivePreCheck(obj/item/I, mob/living/carbon/human/H, realname, ckey, mind, client)
	if(!stored_bodies[realname])
		FailureResponse("ERROR: No stored data for [realname].")
		return FALSE
	if(!ckey || !mind)
		FailureResponse("ERROR: [realname] is totally unresponsive.")
		return FALSE
	if(!client)
		FailureResponse("ERROR: [realname] is currently unresponsive, but may return.")
		return FALSE

	if(player_lives[ckey] != null)
		if(player_lives[ckey] <= 0)
			FailureResponse("ERROR : [realname] has been manually revived too many times! Please wait till an ordeal is over to try again!")
			return FALSE
	return TRUE


/obj/machinery/hatchery/proc/RestoreLives()
	for(var/ckey in player_lives)
		player_lives[ckey] = 3
	say("Agent lives have been restored.")

/obj/machinery/hatchery/ui_interact(mob/user)
	. = ..()

	var/dat
	dat += "<b>Hatchery Ver. 1.3.161</b><br>"
	dat += "Patented by Company R<br>----------------------<br>"

	if(isobserver(user))
		dat += "<hr>"
		var/mob/dead/observer/O = user
		var/list/stored_data = stored_bodies[O.real_name]
		if(stored_data)
			if(stored_data["assigned_role"] in list("Agent", "Agent Intern", "Agent Captain"))
				dat += "<span>Warning: To revive in this manner without a body incurs a [revival_attribute_penalty] attribute penalty to all attributes.<br>"
				dat += "<span>Additionally EGO gifts will NOT be preserved unless a body, severed head, or brain is used.<br>"
				dat += "<span>Respawning this way doesn't cost you a life.<br>"
			var/tod = stored_data["time_of_death"]
			var/sec_since_death = (world.time - tod)/10
			if(sec_since_death < clone_delay_seconds)
				var/display_time = ceil(clone_delay_seconds - sec_since_death) // whole numbers only for display time
				dat += "<span>Seconds to cloning remaining: [display_time]<br>"
				dat += "<span>Revival using a body wih an intact brain has a short delay.<br>"
			else if(LAZYLEN(SSlobotomy_corp.current_ordeals))
				dat += "<span>You cannot revive this way until the ongoing ordeal has ended!<br>"
			else
				dat += "<a href='byond://?src=[REF(src)];revive=[O.real_name]'>Revive Stored Body</a><br>"
		else
			dat += "No data found.<br>"
	else
		dat += "<hr>"
		dat += "Insert subject head, brain, or body to initiate incubation sequence.<br>"
		dat += "Reviving someone will have a short delay and will <b>subract a life if they are an Agent</b>.<br>"
		dat += "Once their number of lives reaches 0, <b>they are no longer able to be revived this way</b> until an ordeal is completed.<br>"

	var/datum/browser/popup = new(user, "body_preservation", "Hatchery Interface", 300, 400)
	popup.set_content(dat)
	popup.open()

/obj/machinery/hatchery/Topic(href, href_list)
	if(..() && !isobserver(usr))
		return

	if(href_list["revive"])
		if(flick_cooldown >= world.time)
			to_chat(usr, "<span class='notice'>Hatchery busy.</span>")
			return

		var/mob_name = href_list["revive"]
		revive_body(mob_name, usr.ckey)

	updateUsrDialog()

/obj/machinery/hatchery/proc/TryPreserveBody(datum/source, mob/living/died, gibbed)
	SIGNAL_HANDLER
	if(!ishuman(died))
		return FALSE
	if(!died.ckey)
		return FALSE
	var/mob/living/carbon/human/H = died
	PreserveBody(H)

/obj/machinery/hatchery/proc/store_attributes(mob/living/carbon/human/H, list/preserved_data)
	var/list/attributes = list()
	for(var/type in GLOB.attribute_types)
		if(ispath(type, /datum/attribute))
			var/datum/attribute/atr = new type
			attributes[atr.name] = atr
			var/datum/attribute/old_atr = H.attributes[atr.name]
			atr.level = old_atr.get_raw_level()
			atr.level_limit = old_atr.level_limit
	preserved_data["attributes"] = attributes

/obj/machinery/hatchery/proc/PreserveBody(mob/living/carbon/human/H)
	if(!H || !H.mind)
		return
	if(H.mind.assigned_role == "Test Range Agent")
		return
	var/datum/mind/M = H.mind
	var/list/preserved_data = list()
	preserved_data["ref"] = REF(H)
	preserved_data["ckey"] = M.key
	preserved_data["real_name"] = H.real_name
	preserved_data["species"] = H.dna.species.type
	preserved_data["gender"] = H.gender
	preserved_data["body"] = H.body_type
	var/datum/dna/D = new /datum/dna
	H.dna.copy_dna(D)
	preserved_data["dna"] = D
	preserved_data["assigned_role"] = H.mind.assigned_role
	preserved_data["underwear"] = H.underwear
	preserved_data["underwear_color"] = H.underwear_color
	preserved_data["bank_account"] = H.account_id
	preserved_data["ego_gifts"] = H.ego_gift_list
	preserved_data["time_of_death"] = world.time

	store_attributes(H, preserved_data)

	stored_bodies[H.real_name] = preserved_data

/obj/machinery/hatchery/proc/revive_body(real_name, ckey, nopenalty = FALSE, mob/living/carbon/human/old_body)
	if(!stored_bodies[real_name])
		return FALSE

	if(LAZYLEN(SSlobotomy_corp.current_ordeals))
		FailureResponse("ERROR : An ordeal is currently in progress.")
		return FALSE

	var/list/stored_data = stored_bodies[real_name]

	// Create a new body
	var/mob/living/carbon/human/new_body = new(get_turf(src))

	// Set up the new body with stored data
	new_body.real_name = stored_data["real_name"]
	new_body.gender = stored_data["gender"]
	new_body.body_type = stored_data["body"]
	var/job = stored_data["assigned_role"] // allows for preservation of ID cards.
	if(job)
		new_body.job = job


	// Check if the stored DNA is valid
	if(istype(stored_data["dna"], /datum/dna))
		var/datum/dna/stored_dna = stored_data["dna"]
		stored_dna.transfer_identity(new_body)
	else
		log_game("Body Preservation Unit: Stored DNA for [real_name] was invalid.")
		qdel(new_body)
		FailureResponse("ERROR: Stored DNA for [real_name] was invalid.")
		return FALSE

	// Check if the species type is valid
	var/species_type = stored_data["species"]
	if(ispath(species_type, /datum/species))
		new_body.set_species(species_type)
	else
		log_game("Body Preservation Unit: Stored species type for [real_name] was invalid.")
		qdel(new_body)
		FailureResponse("ERROR: Non-human detected.")
		return FALSE

	var/underwear = stored_data["underwear"]
	if (underwear)
		new_body.underwear = underwear

	var/underwear_color = stored_data["underwear_color"]
	if (underwear_color)
		new_body.underwear_color = underwear_color

	// Revive the new body
	new_body.revive(full_heal = TRUE, admin_revive = FALSE)
	new_body.updateappearance()

	new_body.ckey = ckey
	if(!new_body.ckey)
		log_game("Hatchery: Created a new body for [real_name] without a ckey.")
		FailureResponse("ERROR: No prior brain activity detected.", real_name)
		qdel(new_body)
		return FALSE

	if(job)
		new_body.mind.assigned_role = job
	if(old_body)
		var/old_clothes = old_body.get_item_by_slot(ITEM_SLOT_ICLOTHING) // we need to equip a uniform first for everything else to properly equip
		var/old_armor = old_body.get_item_by_slot(ITEM_SLOT_OCLOTHING)
		if(old_clothes)
			var/obj/item/the_belt = old_body.get_item_by_slot(ITEM_SLOT_BELT)
			var/obj/item/left_pocket = old_body.get_item_by_slot(ITEM_SLOT_LPOCKET)
			var/obj/item/right_pocket = old_body.get_item_by_slot(ITEM_SLOT_RPOCKET)
			var/obj/item/id = old_body.get_item_by_slot(ITEM_SLOT_ID)

			old_body.dropItemToGround(old_clothes, silent = TRUE)
			new_body.equip_to_appropriate_slot(old_clothes, FALSE, TRUE) // If we can grab clothes, then we can also grab belts, pockets, and id

			//Lets place their stuff back in their inventory
			if(the_belt)
				new_body.equip_to_slot_if_possible(the_belt, ITEM_SLOT_BELT, bypass_equip_delay_self = TRUE)
			if(left_pocket)
				new_body.equip_to_slot_if_possible(left_pocket, ITEM_SLOT_LPOCKET, bypass_equip_delay_self = TRUE)
			if(right_pocket)
				new_body.equip_to_slot_if_possible(right_pocket, ITEM_SLOT_RPOCKET, bypass_equip_delay_self = TRUE)
			if(id)
				new_body.equip_to_slot_if_possible(id, ITEM_SLOT_ID, bypass_equip_delay_self = TRUE)
		if(old_armor)
			if(istype(old_armor, /obj/item/clothing/suit/armor/ego_gear))
				var/obj/item/s_store = old_body.s_store
				old_body.dropItemToGround(old_armor, silent = TRUE)
				new_body.equip_to_appropriate_slot(old_armor, FALSE, TRUE)
				if(s_store)
					new_body.equip_to_slot_if_possible(s_store, ITEM_SLOT_SUITSTORE, bypass_equip_delay_self = TRUE)

		// Do not use this to grab belts, pockets, id, equip_to_appropriate_slot does not properly handle that.
		for(var/obj/item/slot_item in old_body.get_all_slots() - list(old_body.w_uniform, old_body.wear_suit, old_body.l_store, old_body.r_store, old_body.s_store, old_body.belt, old_body.wear_id))
			if(slot_item)
				old_body.dropItemToGround(slot_item, silent = TRUE)
				new_body.equip_to_appropriate_slot(slot_item, FALSE, TRUE)
		//A fail safe in case our agent can't equip something they were holding somehow
		var/list/old_items = list()
		for(var/obj/item/I in old_body)
			if(istype(I, /obj/item/storage/box/hatchery))
				continue
			old_items += I
		if(LAZYLEN(old_items))
			var/obj/item/storage/box/hatchery/ourbox = new(get_turf(new_body))
			for(var/obj/item/I in old_items)
				old_body.dropItemToGround(I, force = TRUE)
				I.forceMove(ourbox)
			new_body.put_in_hands(ourbox)
	else
		new_body.equipOutfit(/datum/outfit/job/patient)
		var/obj/item/card/id/I = new_body.get_idcard()
		I.assignment = job
		I.update_label()
		I.update_overlays() // Makes ID card reflect current job.
		var/bank_id = stored_data["bank_account"]
		new_body.account_id = bank_id
		var/datum/bank_account/B = SSeconomy.bank_accounts_by_id["[bank_id]"]
		if(B)
			I.registered_account = B
			B.bank_cards += I
		else
			to_chat(new_body, "<span class='warning'>ERROR - Could not find account information for ID preservation.</span>")

	var/list/ego_gift_list = list()
	ego_gift_list = stored_data["ego_gifts"]
	var/datum/job/J = SSjob.GetJob(job)
	if(!J)
		job = "Civilian" // If our job is not loaded in SSjob (i.e "Unassigned", or any unavailable job), bad things will happen here.
		J = SSjob.GetJob(job)
	J.after_spawn(new_body, new_body, TRUE)
	// Apply attribute penalty and set attributes
	var/list/stored_attributes = stored_data["attributes"]
	if(islist(stored_attributes))
		new_body.attributes = stored_attributes
		var/datum/job/thejob = SSjob.GetJob(job)
		var/minimum = thejob.RespawnStats()
		if(!(stored_data["assigned_role"] in list("Agent", "Agent Intern", "Agent Captain")))
			nopenalty = TRUE // non-agents never lose attributes
		else
			if(nopenalty) // Agents will lose a life if manually revived
				if(!(ckey in player_lives))
					player_lives[ckey] = 3
				player_lives[ckey]--
		// Manually add penalty, in respect to minimum attribute levels.
		if(!nopenalty)
			new_body.adjust_all_attribute_levels(revival_attribute_penalty)
		for(var/atr_type in new_body.attributes)
			var/datum/attribute/atr = new_body.attributes[atr_type]
			if(!istype(atr))
				continue
			atr.level = clamp(atr.level, minimum, atr.level_limit)
	else
		log_game("Body Preservation Unit: Stored attributes for [real_name] were invalid.")
		FailureResponse("ERROR: Invalid attributes.")
		if(old_body)
			new_body.unequip_everything()
		qdel(new_body)
		return FALSE

	var/datum/outfit/U = new J.outfit
	if(U.implants) // apply clerk HUD and such
		for(var/implant_type in U.implants)
			if(ispath(implant_type, /obj/item/implant))
				var/obj/item/implant/M = new implant_type(new_body)
				M.implant(new_body, null, TRUE)
			else if(ispath(implant_type, /obj/item/organ))
				var/obj/item/organ/O = new implant_type(new_body)
				O.Insert(new_body, TRUE, FALSE)
	qdel(U)

	var/chat_message = "You have been revived in a new body, but your attributes have decreased slightly."
	if(nopenalty)
		for(var/slot in ego_gift_list)
			var/datum/ego_gifts/the_gift = ego_gift_list[slot]
			new_body.Apply_Gift(the_gift)
			chat_message = "You have been revived in a new body with no penalty."

	playsound(get_turf(src), 'sound/effects/bin_close.ogg', 35, 3, 3)
	playsound(get_turf(src), 'sound/misc/splort.ogg', 35, 3, 3)
	to_chat(new_body, "<span class='warning'>[chat_message]</span>")
	stored_bodies = stored_bodies - new_body.real_name
	flick(icon_state_animation, src)
	new_body.update_icons()
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_CREWMEMBER_JOINED, new_body, job) // Used to handle cores and such
	return TRUE

/obj/machinery/hatchery/mouse_buckle_handling(mob/living/M, mob/living/user)
	if(!istype(M, /mob/living/carbon/human))
		to_chat(usr, span_warning("It doesn't look like I can't quite fit in."))
		return FALSE // Can only revive humans

	if(M == user)
		return FALSE

	if(M.stat != DEAD)
		to_chat(user, span_warning("[M] is still alive!"))
		return

	if(GetCoreSuppression(/datum/suppression/safety))
		FailureResponse("ERROR: Machinery is stalled due to anomalous readings.")
		return FALSE

	var/mob/living/carbon/human/H = M

	H.grab_ghost()
	if(RevivePreCheck(null, H, H.real_name, H.ckey, H.mind, H.client))
		to_chat(user, span_warning("You start pulling [H] into the hatchery."))
		H.notify_ghost_cloning("Your body is being placed in the hatchery!")
		if(!do_after(user, 4 SECONDS, target = H))
			return
		H.grab_ghost()
		if(!RevivePreCheck(null, H, H.real_name, H.ckey, H.mind, H.client)) // Just to make sure
			return
		if(revive_body(H.real_name, H.ckey, TRUE, H))
			playsound(src, 'sound/effects/blobattack.ogg', 60, TRUE)
			qdel(H)

/obj/machinery/hatchery/proc/FailureResponse(reason)
	if(flick_cooldown >= world.time)
		return
	flick_cooldown = flick_cooldown_time + world.time
	flick(icon_failure, src)
	if(reason)
		say("[reason]")

/obj/item/storage/box/hatchery
	name = "hatchery gear recovery box"
	desc = "Keeps your stuff when you die."
	icon = 'ModularTegustation/Teguicons/refiner.dmi'
	icon_state = "randomcrate"
	illustration = null
	w_class = WEIGHT_CLASS_HUGE
