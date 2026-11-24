/mob/living/simple_animal/hostile/abnormality/cozy_bed
	name = "Cozy Bed"
	desc = "A completely safe and comfortable bed. Probably."
	icon = 'ModularTegustation/Teguicons/64x48.dmi'
	icon_state = "cozy_bed"
	icon_living = "cozy_bed"
//	icon_dead = "cozy_bed_dead"
	portrait = "cozy_bed"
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
		ABNORMALITY_WORK_INSTINCT = list(40, 45, 55, 55, 55),
		ABNORMALITY_WORK_INSIGHT = list(-50, -50, -50, -50, -50),
		ABNORMALITY_WORK_ATTACHMENT = 45,
		ABNORMALITY_WORK_REPRESSION = list(40, 40, 45, 45, 45),
	)
	work_damage_upper = 4
	work_damage_lower = 3
	work_damage_type = RED_DAMAGE
	chem_type = /datum/reagent/abnormality/sin/sloth

	ego_list = list(
		/datum/ego_datum/weapon/christmas_nightmare,
		/datum/ego_datum/armor/christmas_nightmare,
	)
	gift_type =  /datum/ego_gifts/christmas_nightmare
	abnormality_origin = ABNORMALITY_ORIGIN_LIMBUS

	observation_prompt = "An old, creaky bed sits solemnly in the middle of the room. <br>\
		I hear a sound of something dragging across the floor accompanied by a sensation of a cold, clammy gaze peering intently in my direction... <br>\
		What could possibly lie beneath that bed?"
	observation_choices = list(
		"Nothing lives under the bed." = list(TRUE, "There's a snuffed lantern and a candlestick, both toppled over.<br>\
			My worst fears are nowhere to be seen. <br>\
			Nothing lives under the bed."),
		"A monster lives under the bed." = list(FALSE, "Lights surrounding the bed dance ominously, as though to warn me to not approach it.<br>\
			Wihout a doubt, there is a monster underneath that bed."),
	)

	work_start_lines = list("%PERSON thought they saw something dart across the room.", "%PERSON thought they heard something scratching the floor and the walls.")
	middle_work_lines = list("The floor near %ABNO creaks in ways a metal floor isn't supposed to.")
	work_end_lines = list("If %PERSON were to sleep on the %ABNO, they may not come back to work the next day.")
