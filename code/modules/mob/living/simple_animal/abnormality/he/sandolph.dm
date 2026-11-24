/mob/living/simple_animal/hostile/abnormality/sandolph
	name = "Sandolph"
	desc = "A creature resembling a northern giant. Bellows and guffaws with holiday cheer."
	icon = 'ModularTegustation/Teguicons/64x48.dmi'
	icon_state = "sandolph"
	icon_living = "sandolph"
	icon_dead = "sandolph_dead" // No sprite yet
	portrait = "sandolph"
	maxHealth = 450
	health = 450
	pixel_x = -16
	base_pixel_x = -16
	damage_coeff = list(RED_DAMAGE = 1, WHITE_DAMAGE = 0.5, BLACK_DAMAGE = 1.5, PALE_DAMAGE = 2, FIRE = 1.5)
	stat_attack = HARD_CRIT
	can_breach = TRUE
	threat_level = HE_LEVEL
	start_qliphoth = 2
	move_to_delay = 6
	work_chances = list(
		ABNORMALITY_WORK_INSTINCT = list(50, 60, 60, 55, 50),
		ABNORMALITY_WORK_INSIGHT = list(20, 40, 40, 35, 0),
		ABNORMALITY_WORK_ATTACHMENT = list(40, 50, 50, 45, 40),
		ABNORMALITY_WORK_REPRESSION = 0,
	)
	work_damage_upper = 4
	work_damage_lower = 3
	work_damage_type = RED_DAMAGE
	chem_type = /datum/reagent/abnormality/sin/wrath
	max_boxes = 18
	friendly_verb_continuous = "scorns"
	friendly_verb_simple = "scorns"

	ego_list = list(
		/datum/ego_datum/weapon/holiday,
		/datum/ego_datum/armor/holiday,
	)
	gift_type =  /datum/ego_gifts/holiday
	abnormality_origin = ABNORMALITY_ORIGIN_LIMBUS

	observation_prompt = "Sandolph's present is in front of you. You..."
	observation_choices = list(
		"Opened the present" = list(TRUE, "Jolly kids deserve presents!"),
		"Did not open the present" = list(FALSE, "Crying, pouting kids should not get presents...! <br>\
		Have you been naughty this year?"),
	)

	work_start_lines = list("%ABNO is busy wrapping gifts for the jolly kids this year.")
