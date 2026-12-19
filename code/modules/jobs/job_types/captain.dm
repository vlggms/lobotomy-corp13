
// Captain
/datum/job/agent/captain
	title = "Agent Captain"
	selection_color = "#BB9999"
	total_positions = 1
	spawn_positions = 1
	outfit = /datum/outfit/job/agent/captain
	display_order = JOB_DISPLAY_ORDER_CAPTAIN
	alts_only = TRUE

	access = list(ACCESS_COMMAND) // LC13:To-Do
	departments = DEPARTMENT_COMMAND | DEPARTMENT_SECURITY
	exp_requirements = 6000
	exp_type = EXP_TYPE_CREW
	exp_type_department = EXP_TYPE_SECURITY
	mapexclude = list("wonderlabs", "mini")
	job_important = "You are an Agent Captain. As an experienced Agent, you are expected to disseminate important information and use your experience lead other Agents."

	job_abbreviation = "CPT"

/datum/job/agent/captain/after_spawn(mob/living/carbon/human/outfit_owner, mob/M, latejoin = FALSE)
	var/dept = M.client.prefs.prefered_employee_department
	var/my_rank = M.client.prefs.alt_titles_preferences[title]
	switch(my_rank)
		if("Control Team Captain")
			department = "Control"
		if("Information Team Captain")
			department = "Information"
		if("Training Team Captain")
			department = "Training"
		if("Safety Team Captain")
			department = "Safety"
		if("Welfare Team Captain")
			department = "Welfare"
		if("Disciplinary Team Captain")
			department = "Disciplinary"
		if("Central Command Team Captain")
			department = "Command"
		if("Extraction Team Captain")
			department = "Extraction"
		if("Record Team Captain")
			department = "Record"
		if("Architecture Team Captain")
			department = "Architecture"
	M.client.prefs.prefered_employee_department = department//Agent captains are a subtype of agents, so we temporarily change the character sheet for their armband.
	..()
	var/datum/action/G = new /datum/action/cooldown/warbanner/captain
	G.Grant(outfit_owner)

	G = new /datum/action/cooldown/warcry/captain
	G.Grant(outfit_owner)
	M.client.prefs.prefered_employee_department = dept//After the armband is generated, change the pref back to its original state.

/datum/outfit/job/agent/captain
	name = "Agent Captain"
	jobtype = /datum/job/agent/captain
	head = /obj/item/clothing/head/hos/beret
	ears = /obj/item/radio/headset/heads/agent_captain/alt
	l_pocket = /obj/item/commandprojector
	l_hand = null

	backpack_contents = list(
		/obj/item/melee/classic_baton,
		/obj/item/info_printer,
		/obj/item/announcementmaker/lcorp,
		/obj/item/reagent_containers/hypospray/medipen/safety/kcorp,
		/obj/item/reagent_containers/hypospray/medipen/safety/lcorp,
	)

/datum/action/cooldown/warbanner/captain
	range = 6
	affect_self = FALSE

/datum/action/cooldown/warcry/captain
	range = 6
	affect_self = FALSE
