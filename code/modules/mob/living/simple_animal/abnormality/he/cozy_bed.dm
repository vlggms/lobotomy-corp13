/mob/living/simple_animal/hostile/abnormality/cozy_bed
	name = "Cozy Bed"
	desc = "A completely safe and comfortable bed. Probably."
	icon = 'ModularTegustation/Teguicons/64x48.dmi'
	icon_state = "cozy_bed" // No sprites yet
	icon_living = "cozy_bed"
	icon_dead = "cozy_bed_dead"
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

	observation_prompt = ""
	observation_choices = list(
		"Did not open the present" = list(TRUE, ""),
		"Opened the present" = list(FALSE, ""),
	)

	work_start_lines = list("")
	early_work_lines = list("")
	middle_work_lines = list("")
	late_work_lines = list("")
