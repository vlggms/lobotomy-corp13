/*
Assistant
*/
GLOBAL_LIST_EMPTY(spawned_clerks)

/datum/job/assistant
	title = "Clerk"
	faction = "Station"
	total_positions = -1
	spawn_positions = -1
	supervisors = "absolutely everyone"
	selection_color = "#dddddd"

	outfit = /datum/outfit/job/assistant
	antag_rep = 7 // Persistant currency but currently unusable
	display_order = JOB_DISPLAY_ORDER_CLERK

	access = list(ACCESS_ROBOTICS) // Let their be bot maintenance!
	minimal_access = list(ACCESS_ROBOTICS)
	departments = DEPARTMENT_SERVICE

	mind_traits = list(TRAIT_WORK_FORBIDDEN, TRAIT_CLERK_PANIC, TRAIT_ATTRIBUTES_VISION)
	liver_traits = list(TRAIT_GREYTIDE_METABOLISM)

	allow_bureaucratic_error = FALSE
	job_important = "\
		You are a Clerk. \
		Since you are unable to work with Abnormalities, you are expected to do cleanup, cooking, medical and other miscellaneous tasks. \
		You are fragile but have access to a variety of support tools. \
	"

	job_abbreviation = "CLK"

	job_attribute_limit = 20
	roundstart_attributes = list(FORTITUDE_ATTRIBUTE, PRUDENCE_ATTRIBUTE, TEMPERANCE_ATTRIBUTE, JUSTICE_ATTRIBUTE)
	normal_attribute_level = 20

//Cannot Gain stats.
/datum/job/assistant/after_spawn(mob/living/carbon/human/outfit_owner, mob/M, latejoin = FALSE)
	//. = ..()
	if(outfit_owner.ckey in GLOB.spawned_clerks)
		return
	GLOB.spawned_clerks += outfit_owner.ckey
	outfit_owner.equip_to_slot_or_del(new /obj/item/storage/belt/clerk(outfit_owner),ITEM_SLOT_HANDS, TRUE)
	. = ..()

/datum/outfit/job/assistant
	name = "Clerk"
	jobtype = /datum/job/assistant
	uniform = /obj/item/clothing/under/suit/lobotomy/control
	l_pocket = /obj/item/sensor_device
	implants = list(/obj/item/organ/cyberimp/eyes/hud/medical)
	box = /obj/item/storage/box/survival/lobotomy

/datum/outfit/job/assistant/pre_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	var/department = "Control"
	if(H && H.client && H.client.prefs)
		department = H.client.prefs.prefered_employee_department
	switch(department)
		if("Information")
			uniform = /obj/item/clothing/under/suit/lobotomy/information
		if("Safety")
			uniform = /obj/item/clothing/under/suit/lobotomy/safety
		if("Training")
			uniform = /obj/item/clothing/under/suit/lobotomy/training
		if("Command")
			uniform = /obj/item/clothing/under/suit/lobotomy/command
		if("Disciplinary")
			uniform = /obj/item/clothing/under/suit/lobotomy/discipline
		if("Welfare")
			uniform = /obj/item/clothing/under/suit/lobotomy/welfare
		if("Extraction")
			uniform = /obj/item/clothing/under/suit/lobotomy/extraction
		if("Record")
			uniform = /obj/item/clothing/under/suit/lobotomy/records
		if("Architecture")
			uniform = /obj/item/clothing/under/suit/lobotomy/architecture
