//Abnormality rewards
//Fire Bird

//Less lame now - Crabby
/obj/item/ego_weapon/feather
	name = "feather of honor"
	desc = "A flaming, but very sharp, feather."
	icon_state = "featherofhonor"
	worn_icon_state = "featherofhonor"
	inhand_icon_state = "featherofhonor"
	force = 16
	attack_speed = 0.7
	swingstyle = WEAPONSWING_LARGESWEEP
	special = "This E.G.O. functions as both a ranged and a melee weapon."
	damtype = WHITE_DAMAGE
	attack_verb_continuous = list("slices", "slashes", "stabs")
	attack_verb_simple = list("slice", "slash", "stab")
	hitsound = 'sound/weapons/bladeslice.ogg'
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 60
	)
	var/gun_cooldown
	var/gun_cooldown_time = 3 SECONDS


/obj/item/ego_weapon/feather/proc/get_adjacent_open_turfs_feather(atom/center)
	. = list(get_open_turf_in_dir(center, NORTH),
			get_open_turf_in_dir(center, SOUTH),
			get_open_turf_in_dir(center, EAST),
			get_open_turf_in_dir(center, WEST),
			get_open_turf_in_dir(center, NORTHWEST),
			get_open_turf_in_dir(center, SOUTHWEST),
			get_open_turf_in_dir(center, NORTHEAST),
			get_open_turf_in_dir(center, SOUTHEAST))
	listclearnulls(.)

/obj/item/ego_weapon/feather/afterattack(atom/target, mob/living/user, proximity_flag, clickparams)
	if(!CanUseEgo(user))
		return
	if(!proximity_flag && gun_cooldown <= world.time)
		var/turf/proj_turf = user.loc
		var/turf/target_turf = get_turf(target)
		if(!isturf(proj_turf))
			return
		user.changeNext_move(CLICK_CD_MELEE)
		var/list/OT = get_adjacent_open_turfs_feather(user)
		for(var/i = 1 to 4)
			if(OT.len <= 0)
				OT = get_adjacent_open_turfs_feather(user)
			var/turf/T = pick(OT)
			OT -= T
			var/obj/projectile/ego_bullet/ego_feather/F = new(T)
			F.starting = T
			F.firer = user
			F.fired_from = T
			F.yo = target_turf.y - T.y
			F.xo = target_turf.x - T.x
			F.original = target_turf
			F.preparePixelProjectile(target_turf, T)
			addtimer(CALLBACK (F, TYPE_PROC_REF(/obj/projectile, fire)), 2 + (i*2))
			F.damage*=force_multiplier
		playsound(target_turf, 'sound/abnormalities/firebird/Firebird_Hit.ogg', 50, 0, 4)
		gun_cooldown = world.time + gun_cooldown_time
		return

//White Night
/obj/item/ego_weapon/paradise
	name = "paradise lost"
	desc = "\"Behold: you stood at the door and knocked, and it was opened to you. \
	I come from the end, and I am here to stay for but a moment.\""
	special = "This weapon has a ranged attack that also happens on hit that heals you."
	icon_state = "paradise"
	worn_icon_state = "paradise"
	force = 40
	damtype = PALE_DAMAGE
	swingstyle = WEAPONSWING_LARGESWEEP //It has a large slash attack in LC
	attack_verb_continuous = list("purges", "purifies")
	attack_verb_simple = list("purge", "purify")
	hitsound = 'sound/weapons/ego/paradise.ogg'
	attribute_requirements = list(
		FORTITUDE_ATTRIBUTE = 100,
		PRUDENCE_ATTRIBUTE = 100,
		TEMPERANCE_ATTRIBUTE = 100,
		JUSTICE_ATTRIBUTE = 100,
	)
	var/aoe_damage = 30
	var/aoe_cap = 6
	var/healing_amount = 0
	var/healing = 2
	var/list/been_hit = list()

/obj/item/ego_weapon/paradise/attack(mob/living/M, mob/living/user)
	. = ..()
	if(!.)
		return FALSE
	var/turf/target_turf = get_turf(M)
	healing_amount += healing
	been_hit += M
	DoAoe(user, target_turf)

/obj/item/ego_weapon/paradise/afterattack(atom/A, mob/living/user, proximity_flag, params)
	if(!CanUseEgo(user))
		return
	var/turf/target_turf = get_turf(A)
	if(!istype(target_turf))
		return
	if((get_dist(user, target_turf) < 2) || !(target_turf in view(10, user)))
		return
	..()
	user.changeNext_move(CLICK_CD_MELEE)
	DoAoe(user, target_turf)

/obj/item/ego_weapon/paradise/proc/DoAoe(mob/living/user, turf/target_turf)
	playsound(target_turf, 'sound/weapons/ego/paradise_ranged.ogg', 50, TRUE)
	var/justicemod = get_attack_multiplier(user)
	var/modified_damage = (aoe_damage*force_multiplier) * justicemod
	new /obj/effect/temp_visual/paradise_attack_large(target_turf)
	for(var/dir in list(NORTH,SOUTH))
		if(get_open_turf_in_dir(target_turf, dir))
			new /obj/effect/temp_visual/paradise_attack_large(get_step(target_turf,dir))
	for(var/dir in list(NORTHWEST,WEST, SOUTHWEST))
		if(get_open_turf_in_dir(target_turf, dir))
			new /obj/effect/temp_visual/paradise_attack_large/left(get_step(target_turf,dir))
	for(var/dir in list(NORTHEAST,EAST, SOUTHEAST))
		if(get_open_turf_in_dir(target_turf, dir))
			new /obj/effect/temp_visual/paradise_attack_large/right(get_step(target_turf,dir))
	for(var/turf/open/T in range(target_turf, 1))
		for(var/mob/living/L in user.HurtInTurf(T, been_hit, modified_damage, PALE_DAMAGE, hurt_mechs = TRUE, attack_type = (ATTACK_TYPE_RANGED | ATTACK_TYPE_SPECIAL)))
			been_hit += L
			if((L.stat < DEAD) && !(L.status_flags & GODMODE))
				healing_amount += healing
	var/enemies = 0
	for(var/mob/living/L in oview(6, get_turf(src)))
		if(enemies > aoe_cap)
			break
		if(user.faction_check_mob(L))
			continue
		if(L in been_hit)
			continue
		been_hit += L
		enemies += 1
		if((L.stat < DEAD) && !(L.status_flags & GODMODE))
			healing_amount += healing
			L.deal_damage(modified_damage, PALE_DAMAGE, user, attack_type = (ATTACK_TYPE_RANGED | ATTACK_TYPE_SPECIAL))
			new /obj/effect/temp_visual/paradise_attack(get_turf(L))
	if(healing_amount > 0)
		var/mob/living/carbon/human/H = user
		H.adjustStaminaLoss(-healing_amount*2)
		H.adjustBruteLoss(-healing_amount)
		H.adjustFireLoss(-healing_amount)
		H.adjustSanityLoss(-healing_amount)
	been_hit = list()
	healing_amount = 0

/obj/item/ego_weapon/paradise/get_clamped_volume()
	return 40

//Apocalypse Bird
/obj/item/ego_weapon/twilight
	name = "twilight"
	desc = "Just like how the ever-watching eyes, the scale that could measure any and all sin, \
	and the beak that could swallow everything protected the peace of the Black Forest... \
	The wielder of this armament may also bring peace as they did."
	special = "This weapon can attack from a distance on a cooldown and perform a large area attack when used in hand."
	icon_state = "twilight"
	worn_icon_state = "twilight"
	force = 20
	swingstyle = WEAPONSWING_LARGESWEEP
	damtype = RED_DAMAGE // It's all damage types, actually
	attack_verb_continuous = list("slashes", "slices", "rips", "cuts")
	attack_verb_simple = list("slash", "slice", "rip", "cut")
	hitsound = 'sound/weapons/ego/twilight.ogg'
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 120,
							PRUDENCE_ATTRIBUTE = 120,
							TEMPERANCE_ATTRIBUTE = 120,
							JUSTICE_ATTRIBUTE = 120
							)
	var/ranged_cooldown_time = 5 SECONDS
	var/ranged_cooldown
	var/aoe_cooldown_time = 3 SECONDS
	var/aoe_cooldown
	var/max_targets = 10 // Max targets for the AOE. 30 projectiles is a lot.

/obj/item/ego_weapon/twilight/afterattack(atom/A, mob/living/user, proximity_flag, params) // Special melee attack from up to 10 tiles away
	if(!CanUseEgo(user))
		return
	if(ranged_cooldown > world.time)
		return
	if(!isliving(A))
		return
	var/target_turf = get_turf(A)
	if((get_dist(user, target_turf) < 2) || (get_dist(user, target_turf) > 10))
		return
	var/mob/living/the_target = A
	force *= 1.5
	playsound(the_target, hitsound, get_clamped_volume(), TRUE, -1)
	var/turf/landing_turf = get_step(target_turf, pick(1,2,4,5,6,8,9,10))
	if(!isopenturf(landing_turf))
		landing_turf = target_turf
	get_thrust_turfs(A, user)
	get_sweep_turfs(A, user)
	the_target.attacked_by(src, user)
	for(var/damage_type in list(WHITE_DAMAGE, BLACK_DAMAGE, PALE_DAMAGE))
		damtype = damage_type
		the_target.attacked_by(src, user)
	damtype = initial(damtype)
	force = initial(force)
	var/attacktime = (CLICK_CD_MELEE * attack_speed * 1.5)
	user.changeNext_move(attacktime)
	user.Immobilize(attacktime + 0.2)
	user.HealingEffect("stun")
	ranged_cooldown = world.time + ranged_cooldown_time

/obj/item/ego_weapon/twilight/attack(mob/living/M, mob/living/user)
	if(!CanUseEgo(user))
		return
	..()
	for(var/damage_type in list(WHITE_DAMAGE, BLACK_DAMAGE, PALE_DAMAGE))
		damtype = damage_type
		M.attacked_by(src, user)
	damtype = initial(damtype)

/obj/item/ego_weapon/twilight/EgoAttackInfo(mob/user)
	if(force_multiplier != 1)
		return span_notice("It deals [round((force * 4) * force_multiplier)] red, white, black and pale damage combined. (+ [(force_multiplier - 1) * 100]%)")
	return span_notice("It deals [force * 4] red, white, black and pale damage combined.")

/obj/item/ego_weapon/twilight/attack_self(mob/user) //spin attack with knockback
	if(!CanUseEgo(user))
		return
	if(aoe_cooldown > world.time)
		to_chat(user, span_notice("This ability is on cooldown."))
		return
	var/list/candidates = list()
	var/current_targets = 0
	for(var/mob/living/L in view(8, user))
		if(user.faction_check_mob(L, FALSE))
			continue
		if(L.stat == DEAD)
			continue
		if(current_targets >= max_targets)
			return
		candidates += L
		current_targets += 1
	if(!LAZYLEN(candidates))
		return
	aoe_cooldown = aoe_cooldown_time + world.time
	playsound(user, 'sound/abnormalities/apocalypse/pre_attack.ogg', 75, FALSE, 4)
	for(var/mob/living/C in candidates)
		C.add_filter("target_outline", 1, drop_shadow_filter(color = "#8eff6c", size = 2))
		addtimer(CALLBACK(C, TYPE_PROC_REF(/atom, remove_filter),"target_outline"), 30)
		user.add_filter("user_outline", 1, drop_shadow_filter(color = "#04080FAA", size = -8))
		addtimer(CALLBACK(user, TYPE_PROC_REF(/atom, remove_filter),"user_outline"), 30)
	if(!do_after(user, 30, src))
		return
	var/justicemod = get_attack_multiplier(user)
	var/newdamage = (force * 1.2)
	newdamage *= justicemod
	newdamage *= force_multiplier
	listclearnulls(candidates)
	for(var/i = 1 to 3 * length(candidates))
		var/atom/PT
		PT = pick(candidates)
		if(!PT || QDELETED(PT))
			continue
		var/turf/T = get_step(get_turf(PT), pick(GLOB.alldirs))
		new /obj/effect/projectile_delayed(T, PT, user, /obj/projectile/ego_twilight, 5)
	playsound(user, 'sound/abnormalities/apocalypse/fire.ogg', 50, FALSE, 12)

/obj/projectile/ego_twilight
	name = "light"
	icon_state = "apocalypse"
	damage_type = BLACK_DAMAGE
	damage = 10
	alpha = 0
	spread = 45
	projectile_phasing = (ALL & (~PASSMOB))

/obj/projectile/ego_twilight/Initialize()
	. = ..()
	animate(src, alpha = 255, pixel_x = rand(-10,10), pixel_y = rand(-10,10), time = 0.3 SECONDS)

//Distorted Form
/obj/item/ego_weapon/shield/distortion
	name = "distortion"
	desc = "The fragile human mind is fated to twist and distort."
	special = "This weapon requires two hands to use and always blocks ranged attacks. When blocking, the first attack successfully blocked results in 1 of 14 random effects. This does not apply to damage that is fully blocked."
	icon_state = "distortion"
	force = 20 //Twilight but lower in terms of damage
	attack_speed = 2
	damtype = RED_DAMAGE
	knockback = KNOCKBACK_MEDIUM
	attack_verb_continuous = list("pulverizes", "bashes", "slams", "blockades")
	attack_verb_simple = list("pulverize", "bash", "slam", "blockade")
	hitsound = 'sound/abnormalities/distortedform/slam.ogg'
	reductions = list(60, 60, 60, 60)
	projectile_block_duration = 0 SECONDS
	block_duration = 4.5 SECONDS
	block_cooldown = 2.5 SECONDS
	block_sound = 'sound/weapons/ego/heavy_guard.ogg'
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 100,
							PRUDENCE_ATTRIBUTE = 100,
							TEMPERANCE_ATTRIBUTE = 100,
							JUSTICE_ATTRIBUTE = 100
							)

	attacking = TRUE //ALWAYS blocking ranged attacks
	var/chaos = TRUE


/obj/item/ego_weapon/shield/distortion/Initialize()
	. = ..()
	aggro_on_block *= 4

/obj/item/ego_weapon/shield/distortion/EgoAttackInfo(mob/user)
	return span_notice("It deals [force * 4] red, white, black and pale damage combined.")

/obj/item/ego_weapon/shield/distortion/attack(mob/living/target, mob/living/user)
	. = ..()
	if(!.)
		return
	for(var/damage_type in list(WHITE_DAMAGE, BLACK_DAMAGE, PALE_DAMAGE))
		damtype = damage_type
		target.attacked_by(src, user)
	damtype = initial(damtype)

/obj/item/ego_weapon/shield/distortion/CanUseEgo(mob/living/user)
	. = ..()
	if(user.get_inactive_held_item())
		to_chat(user, span_notice("You cannot use [src] with only one hand!"))
		return FALSE

/obj/item/ego_weapon/shield/distortion/AnnounceBlock(mob/living/carbon/human/source, damage, damagetype, def_zone, mob/attacker, damage_flags, attack_type)
	if(src != source.get_active_held_item() || !CanUseEgo(source))
		DisableBlock(source)
		return
	..()
	if(damage <= 0 || source == attacker || !isliving(attacker) || (attack_type & (ATTACK_TYPE_COUNTER | ATTACK_TYPE_ENVIRONMENT | ATTACK_TYPE_STATUS)))
		return
	if(!(attacker in livinginview(8, source)))
		return
	if(!chaos)
		return
	chaos = FALSE
	var/roll = rand(1,34)
	INVOKE_ASYNC(src, PROC_REF(ChaosShield), source, attacker, roll)
	if(roll == 13 || roll == 14)//Done here to nullify the damage taken
		to_chat(source,span_nicegreen("Your [src] fully nullified the attack!"))
		source.HealingEffect("no_dam")
		return COMPONENT_MOB_DENY_DAMAGE


/obj/item/ego_weapon/shield/distortion/proc/ChaosShield(mob/living/carbon/human/user, mob/living/attacker, roll)
	playsound(get_turf(user), 'sound/weapons/black_silence/snap.ogg', 50)
	switch(roll)
		if(1, 2)
			user.adjustBruteLoss(-8)
		if(3, 4)
			user.adjustSanityLoss(-8)
		if(5, 6)
			user.adjustBruteLoss(-5)
			user.adjustSanityLoss(-5)
		if(7, 8)
			user.apply_shield(/datum/status_effect/interventionshield, shield_health = 50, shield_duration = 15 SECONDS)
		if(9, 10)
			user.apply_shield(/datum/status_effect/interventionshield/white, shield_health = 50, shield_duration = 15 SECONDS)
		if(11, 12)
			user.apply_shield(/datum/status_effect/interventionshield/black, shield_health = 50, shield_duration = 15 SECONDS)
		if(15, 16)
			user.apply_shield(/datum/status_effect/interventionshield/pale, shield_health = 50, shield_duration = 15 SECONDS)
		if(17, 18)
			var/turf/proj_turf = user.loc
			if(!isturf(proj_turf))
				return
			var/obj/projectile/ego_bullet/swan/S = new /obj/projectile/ego_bullet/swan(proj_turf)
			S.fired_from = src //for signal check
			playsound(user, 'sound/weapons/resonator_blast.ogg', 30, TRUE)
			S.firer = user
			S.preparePixelProjectile(attacker, user)
			S.fire()
			S.damage *= force_multiplier * 2 * get_attack_multiplier(user)
		if(19, 20)
			user.visible_message(span_danger("[user]'s [src] screaches!"), \
					span_userdanger("Your [src] screaches!"), vision_distance = COMBAT_MESSAGE_RANGE, ignored_mobs = user)
			playsound(user, "sound/abnormalities/distortedform/screech4.ogg", 75, FALSE, 8)
			new /obj/effect/temp_visual/fragment_song(get_turf(src))
			for(var/mob/living/L in ohearers(8, src))
				if(L.z != z || (L.status_flags & GODMODE))
					continue
				if(user.faction_check_mob(L, FALSE))
					continue
				if(L.stat == DEAD)
					continue
				L.deal_damage(30 * get_attack_multiplier(user), WHITE_DAMAGE, user, attack_type = (ATTACK_TYPE_SPECIAL))
		if(21, 22)
			user.visible_message(span_danger("[user]'s [src] explodes!"), \
						span_userdanger("Your [src] explodes!"), ignored_mobs = user)
			for(var/mob/living/L in view(1, user))
				if(user.faction_check_mob(L))
					continue
				L.deal_damage(45 * get_attack_multiplier(user), RED_DAMAGE, user, attack_type = (ATTACK_TYPE_SPECIAL))
			new /obj/effect/explosion(get_turf(user))
		if(23)
			to_chat(user,span_nicegreen("Your [src] creates some soothing music."))
			playsound(user, 'sound/abnormalities/siren/sirenhappy.ogg', 100, FALSE, 10)
			for(var/mob/living/carbon/human/H in orange(10, src))
				if(user.faction_check_mob(H, FALSE))
					if(H != user)
						to_chat(H,span_nicegreen("You hear some soothing music."))
					H.adjustSanityLoss(-12)
		if(24)
			playsound(get_turf(attacker), 'sound/abnormalities/thunderbird/tbird_bolt.ogg', 50, FALSE, -3)
			for(var/mob/living/L in get_turf(attacker))
				if(user.faction_check_mob(L, FALSE))
					continue
				if(L.stat == DEAD)
					continue
				L.deal_damage(150 * get_attack_multiplier(user), PALE_DAMAGE, attack_type = (ATTACK_TYPE_SPECIAL))
			new /obj/effect/temp_visual/beam_in(get_turf(src))
		if(25)
			for(var/mob/living/carbon/human/L in livinginview(8, user))
				if((!ishuman(L)) || L.stat == DEAD)
					continue
				L.apply_shield(/datum/status_effect/interventionshield/perfect, shield_health = 100, shield_duration = 15 SECONDS)

/obj/item/ego_weapon/shield/distortion/DisableBlock(mob/living/carbon/human/user)
	if(!block)
		return
	..()
	chaos = TRUE

/obj/item/ego_weapon/shield/distortion/get_clamped_volume()
	return 40

/obj/item/ego_weapon/shield/distortion/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	if(!CanUseEgo(owner)) //No blocking with one hand
		return 0
	return ..()

/obj/item/ego_weapon/shield/distortion/DropStance() //ALWAYS blocking ranged attacks, NEVER drop your stance!
	return

//Oberon
/obj/item/ego_weapon/oberon
	name = "fairy king"
	desc = "Then yes, I am the Oberon you seek."
	special = "Use this weapon in hand to swap between forms. This form has higher reach, hits 3 times, and builds up attack speed before unleasheing a powerful burst of damage."
	icon_state = "oberon_whip"
	lefthand_file = 'icons/mob/inhands/64x64_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/64x64_righthand.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	force = 20
	attack_speed = 0.8
	reach = 3
	damtype = BLACK_DAMAGE
	attack_verb_continuous = list("lacerates", "disciplines")
	attack_verb_simple = list("lacerate", "discipline")
	hitsound = 'sound/weapons/whip.ogg'
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 120,
							PRUDENCE_ATTRIBUTE = 120,
							TEMPERANCE_ATTRIBUTE = 120,
							JUSTICE_ATTRIBUTE = 120
							)
	var/mob/current_holder
	var/form = "whip"
	var/list/weapon_list = list(
		"whip" = list(20, 0.8, 3, list("lacerates", "disciplines"), list("lacerate", "discipline"), 'sound/weapons/whip.ogg', BLACK_DAMAGE, "This form has higher reach, hits 3 times, and builds up attack speed before unleasheing a powerful burst of damage."),
		"sword" = list(30, 0.8, 1, list("tears", "slices", "mutilates"), list("tear", "slice","mutilate"), 'sound/weapons/fixer/generic/blade4.ogg', BLACK_DAMAGE, "This form can fire a projectile and does both RED DAMAGE and BLACK DAMAGE."),
		"hammer" = list(25, 1.4, 1, list("crushes"), list("crush"), 'sound/weapons/fixer/generic/baton2.ogg', BLACK_DAMAGE, "This form deals damage in an area and incease the RED and BLACK vulnerability by 0.2 to everything in that area."),
		"bat" = list(80, 1.6, 1, list("bludgeons", "bashes"), list("bludgeon", "bash"), 'sound/weapons/fixer/generic/gen1.ogg', RED_DAMAGE, "This form does RED DAMAGE and knocks back enemies."),
		"scythe" = list(50, 1.2, 1, list("slashes", "slices", "rips", "cuts"), list("slash", "slice", "rip", "cut"), 'sound/abnormalities/nothingthere/attack.ogg', RED_DAMAGE, "This form does RED DAMAGE and does 50% more damage when hitting targets below 50% health.")
		)
	var/gun_cooldown
	var/gun_cooldown_time = 1 SECONDS
	var/build_up = 0.8
	var/smashing = FALSE
	var/combo_time
	var/combo_wait = 15

/*
	Each form is meant to have their own purpose and niche,
	Whip: Far reaching melee and raw fast attacking black damage.(It looks cool as hell and has good dps I think. It's an aleph fusion of logging and aninmalism with animalism's multiple hits when you attack and loggings attack speed build up into aoe burst.)
	Sword: Raw mixed damage/ranged weapon also.(Since its like a buffed soulmate without the mark gimmick.)
	Hammer: Black damage aoe support/armor weakener.(Meant to combo with the other weapons with the red and black rend it has and to deal with groups also incase you somehow kill oberon before amber midnight.)
	Bat: Slow attacking red damage with knockback.(Simple yes, but it's useful versus stuff like Censored or Black Fixer. I guess it's an upgrade/sidegrade of flesh is willing and summer solstice but that wasn't intentional since it was black before I changed it.)
	Scythe: A good finisher that has dps on par with the sword when the target has 50% hp or lower while being slightly worse than aleph dps wise otherwise I think.(Used to be a shittier mimicry)
	Whip, Sword, and Bat are meant to be raw damage, Hammer is meant to be utility, and  Scythe is meant to be a finisher.
*/

/obj/item/ego_weapon/oberon/Initialize()
	. = ..()
	AddElement(/datum/element/update_icon_updates_onmob)

/obj/item/ego_weapon/oberon/attack_self(mob/user)
	. = ..()
	if(!CanUseEgo(user))
		return
	SwitchForm(user)

/obj/item/ego_weapon/oberon/equipped(mob/user, slot)
	. = ..()
	if(!user)
		return
	current_holder = user

/obj/item/ego_weapon/oberon/dropped(mob/user)
	. = ..()
	current_holder = null

/obj/item/ego_weapon/oberon/attack(mob/living/target, mob/living/carbon/human/user)
	if(world.time > combo_time)
		build_up = 0.8
	combo_time = world.time + combo_wait
	knockback = FALSE
	switch(form)
		if("scythe")
			if(target.health <= (target.maxHealth * 0.5))
				playsound(get_turf(target), 'sound/abnormalities/nothingthere/goodbye_attack.ogg', 75, 0, 7)
				new /obj/effect/temp_visual/nobody_grab(get_turf(target))
				force = 75
			else
				force = 50

		if("bat")
			knockback = KNOCKBACK_MEDIUM

	. = ..()
	if(!.)
		return

	var/justicemod = get_attack_multiplier(user)

	switch(form)
		if("sword")
			var/red = force
			red*=justicemod
			target.deal_damage(red * force_multiplier, RED_DAMAGE, user, attack_type = (ATTACK_TYPE_MELEE))

		if("whip")
			var/multihit = force
			multihit*= justicemod
			for(var/i = 1 to 2)
				sleep(2)
				if(target in view(reach,user))
					playsound(loc, hitsound, get_clamped_volume(), TRUE, extrarange = stealthy_audio ? SILENCED_SOUND_EXTRARANGE : -1, falloff_distance = 0)
					user.do_attack_animation(target)
					target.attacked_by(src, user)
					log_combat(user, target, pick(attack_verb_continuous), src.name, "(INTENT: [uppertext(user.a_intent)]) (DAMTYPE: [uppertext(damtype)])")

		if("hammer")
			for(var/mob/living/L in view(2, target))
				var/aoe = force
				aoe*=justicemod
				if(user.faction_check_mob(L))
					continue
				L.deal_damage(aoe * force_multiplier, BLACK_DAMAGE, user, attack_type = (ATTACK_TYPE_MELEE))
				new /obj/effect/temp_visual/small_smoke/halfsecond(get_turf(L))
				if(!ishuman(L))
					L.apply_status_effect(/datum/status_effect/display/rend/black)
					L.apply_status_effect(/datum/status_effect/display/rend)

/obj/item/ego_weapon/oberon/melee_attack_chain(mob/user, atom/target, params)
	..()
	switch(form)
		if("whip")
			if(isliving(target))
				user.changeNext_move(CLICK_CD_MELEE * build_up) // Starts a little fast, but....
				if (build_up <= 0.1)
					build_up = 0.8
					user.changeNext_move(CLICK_CD_MELEE * 4)
					if(!smashing)
						to_chat(user,span_warning("The whip starts to thrash around uncontrollably!"))
						Smash(user, target)
				else
					build_up -= (0.1/3)//sortof silly but its a way to fix each whip hit from increasing build up 3 times as it should.
			else
				user.changeNext_move(CLICK_CD_MELEE * 0.8)

/obj/item/ego_weapon/oberon/proc/Smash(mob/user, atom/target)
	smashing = TRUE
	playsound(user, 'sound/abnormalities/woodsman/woodsman_prepare.ogg', 50, 0, 3)
	var/justicemod = get_attack_multiplier(user)
	var/smash_damage = 85
	smash_damage *= justicemod
	sleep(0.5 SECONDS)
	for(var/i = 0; i < 3; i++)
		for(var/turf/T in view(3, user))
			new /obj/effect/temp_visual/nobody_grab(T)
			for(var/mob/living/L in T)
				if(user.faction_check_mob(L))
					continue
				L.deal_damage(smash_damage * force_multiplier, BLACK_DAMAGE, user, attack_type = (ATTACK_TYPE_MELEE | ATTACK_TYPE_SPECIAL))
		playsound(user, 'sound/abnormalities/fairy_longlegs/attack.ogg', 75, 0, 3)
		sleep(0.5 SECONDS)
	smashing = FALSE
	return

/obj/item/ego_weapon/oberon/get_clamped_volume()
	return 40

/obj/item/ego_weapon/oberon/afterattack(atom/target, mob/living/user, proximity_flag, clickparams)
	if(!CanUseEgo(user))
		return
	switch(form)
		if("sword")
			if(!proximity_flag && gun_cooldown <= world.time)
				var/turf/proj_turf = user.loc
				if(!isturf(proj_turf))
					return
				var/obj/projectile/ego_bullet/gunblade/G = new /obj/projectile/ego_bullet/gunblade(proj_turf)
				G.damage = 45
				G.icon_state = "red_laser"
				playsound(user, 'sound/weapons/ionrifle.ogg', 100, TRUE)
				G.firer = user
				G.preparePixelProjectile(target, user, clickparams)
				G.fire()
				G.damage *= force_multiplier
				gun_cooldown = world.time + gun_cooldown_time
				return
// Radial menu
/obj/item/ego_weapon/oberon/proc/SwitchForm(mob/user)
	var/list/armament_icons = list(
		"whip" = image(icon = src.icon, icon_state = "oberon_whip"),
		"sword"  = image(icon = src.icon, icon_state = "oberon_sword"),
		"hammer"  = image(icon = src.icon, icon_state = "oberon_hammer"),
		"bat"  = image(icon = src.icon, icon_state = "oberon_bat"),
		"scythe" = image(icon = src.icon, icon_state = "oberon_scythe")
	)
	armament_icons = sortList(armament_icons)
	var/choice = show_radial_menu(user, src , armament_icons, custom_check = CALLBACK(src, PROC_REF(CheckMenu), user), radius = 42, require_near = TRUE)
	if(!choice || !CheckMenu(user))
		return
	form = choice
	Transform()

/obj/item/ego_weapon/oberon/proc/CheckMenu(mob/user)
	if(!istype(user))
		return FALSE
	if(QDELETED(src))
		return FALSE
	if(user.incapacitated() || !user.is_holding(src))
		return FALSE
	return TRUE

/obj/item/ego_weapon/oberon/proc/Transform()
	icon_state = "oberon_[form]"
	update_icon_state()
	if(current_holder)
		to_chat(current_holder,span_notice("[src] suddenly transforms!"))
		current_holder.update_inv_hands()
		current_holder.playsound_local(current_holder, 'sound/effects/blobattack.ogg', 75, FALSE)
	force = weapon_list[form][1]
	attack_speed = weapon_list[form][2]
	reach = weapon_list[form][3]
	attack_verb_continuous = weapon_list[form][4]
	attack_verb_simple = weapon_list[form][5]
	hitsound = weapon_list[form][6]
	damtype = weapon_list[form][7]
	special = "Use this weapon in hand to swap between forms. [weapon_list[form][8]]"
	build_up = 0.8

//Bottle of Tears
/**
 * Here's how it works. It scales with Fortitude.
 * This is more balanced than it sounds.
 * Think of it as if Fortitude adjusted base force.
 * Once you get yourself to 80, an additional scaling factor begins to kick in that will let you keep up through the endgame.
 * This scaling factor only applies if it's the only weapon in your inventory, however. Use it faithfully, and it can cut through even enemies immune to black.
 * Why? Because well Catt has been stated to work on WAWs, which means that she's at least level 3-4.
 * Why is she still using Eyeball Scooper from a Zayin? Maybe it scales with fortitude?
 */
/obj/item/ego_weapon/eyeball
	name = "eyeball scooper"
	desc = "Mind if I take them?"
	special = "This weapon grows more powerful as you do, but its potential is limited if you possess any other EGO weapons."
	icon_state = "eyeball1"
	force = 12
	damtype = BLACK_DAMAGE

	attack_verb_continuous = list("cuts", "smacks", "bashes")
	attack_verb_simple = list("cuts", "smacks", "bashes")
	attribute_requirements = list(
		FORTITUDE_ATTRIBUTE = 20, //It's 20 to keep clerks from using it
	)

/obj/item/ego_weapon/eyeball/attack(mob/living/target, mob/living/carbon/human/user)
	force = initial(force)
	damtype = initial(damtype)
	var/userfort = (get_attribute_level(user, FORTITUDE_ATTRIBUTE))
	var/fortitude_mod = clamp((userfort - 40) / 4 + 2, 0, 50) // 3 at 40 fortitude, 17 at 100 fortitude
	var/extra_mod = fortitude_mod * 0.5
	var/list/search_area = user.contents.Copy()
	for(var/obj/item/storage/spare_space in search_area)
		search_area |= spare_space.contents
	for(var/obj/item/ego_weapon/ranged/disloyal_gun in search_area)
		extra_mod = 0
		break
	for(var/obj/item/ego_weapon/disloyal_weapon in search_area)
		if(disloyal_weapon == src)
			continue
		extra_mod = 0
		break
	force = 12 + fortitude_mod
	if(extra_mod > 0)
		var/resistance = target.run_armor_check(null, damtype)
		icon_state = "eyeball2"				// Cool sprite
		if(isanimal(target))
			var/mob/living/simple_animal/S = target
			if(S.damage_coeff.getCoeff(damtype) <= 0)
				resistance = 100
		if(resistance >= 100) // If the eyeball wielder is going no-balls and using one fucking weapon, let's throw them a bone.
			force *= 0.1
			damtype = BRUTE //Armor-piercing
	else
		icon_state = "eyeball1" //Cool sprite gone
	if(ishuman(target))
		force *= 1.3
	return ..()

//Pile of Mail
/obj/item/ego_weapon/mail_satchel
	name = "envelope"
	desc = "Heavy satchel filled to the brim with letters."
	icon_state = "mailsatchel"
	force = 6
	attack_speed = 1.2
	damtype = WHITE_DAMAGE

	attack_verb_continuous = list("slams", "bashes", "strikes")
	attack_verb_simple = list("slams", "bashes", "strikes")
	attribute_requirements = list(TEMPERANCE_ATTRIBUTE = 20) //pesky clerks!

/obj/item/ego_weapon/mail_satchel/attack(atom/A, mob/living/user, proximity_flag, params)
	force = initial(force)
	var/usertemp = (get_attribute_level(user, TEMPERANCE_ATTRIBUTE))
	var/temperance_mod = clamp((usertemp - 20) / 4 + 2, 0, 14)
	force = 6 + temperance_mod
	if(prob(30))
		new /obj/effect/temp_visual/maildecal(get_turf(A))

	return ..()

//Puss in Boots
/obj/item/ego_weapon/lance/famiglia
	name = "famiglia"
	desc = "Do not be cast down, for I will provide for your well-being as well as mine."
	icon_state = "famiglia"
	lefthand_file = 'icons/mob/inhands/96x96_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/96x96_righthand.dmi'
	inhand_x_dimension = 96
	inhand_y_dimension = 96
	force = 20
	reach = 2		//Has 2 Square Reach.
	stuntime = 5	//Longer reach, gives you a short stun.
	attack_speed = 1.4// slow
	damtype = RED_DAMAGE

	attack_verb_continuous = list("bludgeons", "whacks")
	attack_verb_simple = list("bludgeon", "whack")
	hitsound = 'sound/weapons/ego/mace1.ogg'

/obj/item/ego_weapon/lance/famiglia/CanUseEgo(mob/living/carbon/human/user)
	. = ..()
	var/datum/status_effect/chosen/C = user.has_status_effect(/datum/status_effect/chosen)
	if(!C)
		to_chat(user, span_notice("You cannot use [src], only the abnormality's chosen can!"))
		return FALSE

/obj/item/ego_weapon/lance/famiglia/attack(mob/living/target, mob/living/user)
	if(raised)
		knockback = KNOCKBACK_LIGHT
	else
		knockback = FALSE

	return ..()

/obj/item/ego_weapon/lance/famiglia/LowerLance(mob/user)
	hitsound = 'sound/weapons/ego/spear1.ogg'
	..()

/obj/item/ego_weapon/lance/famiglia/RaiseLance(mob/user)
	hitsound = 'sound/weapons/ego/mace1.ogg'
	..()

//We Can Change Anything
/obj/item/ego_weapon/iron_maiden
	name = "iron maiden"
	desc = "Just open up the machine, step inside, and press the button to make it shut. Now everything will be just fine.."
	special = "This weapon builds up the amount of times it hits as you attack, at maximum speed it will damage you per hit, increasing more and more, use it in hands."
	icon_state = "iron_maiden"
	lefthand_file = 'icons/mob/inhands/64x64_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/64x64_righthand.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	force = 14 //DPS of 14, 28, 42, 56 at each ramping level
	damtype = RED_DAMAGE

	attack_verb_continuous = list("clamps")
	attack_verb_simple = list("clamp")
	hitsound = 'sound/abnormalities/helper/attack.ogg'
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 100,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 80
							)
	var/ramping_speed = 0 //maximum of 10
	var/ramping_damage = 0 //no maximum, will stack as long as people are attacking with it.

/obj/item/ego_weapon/iron_maiden/Initialize()
	. = ..()
	AddElement(/datum/element/update_icon_updates_onmob)

/obj/item/ego_weapon/iron_maiden/proc/Multihit(mob/living/target, mob/living/user, attack_amount)
	sleep(1)
	for(var/i = 1 to attack_amount)
		switch(attack_amount)
			if(1)
				sleep(5)
			if(2)
				sleep(3)
			if(3)
				sleep(2)
		if(target in view(reach,user))
			playsound(loc, hitsound, get_clamped_volume(), TRUE, extrarange = stealthy_audio ? SILENCED_SOUND_EXTRARANGE : -1, falloff_distance = 0)
			user.do_attack_animation(target)
			target.attacked_by(src, user)
			log_combat(user, target, pick(attack_verb_continuous), src.name, "(INTENT: [uppertext(user.a_intent)]) (DAMTYPE: [uppertext(damtype)])")

/obj/item/ego_weapon/iron_maiden/melee_attack_chain(mob/living/user, atom/target, params)
	..()
	if(isliving(target))
		new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(target), pick(GLOB.alldirs))

/obj/item/ego_weapon/iron_maiden/attack(mob/living/target, mob/living/user)
	if(!..())
		return
	if (ramping_speed < 25)
		ramping_speed += 1
	else
		ramping_damage += 0.02
		user.adjustBruteLoss(user.maxHealth*ramping_damage)
		new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))
	playsound(loc, 'sound/abnormalities/we_can_change_anything/change_generate.ogg', get_clamped_volume(), FALSE, extrarange = stealthy_audio ? SILENCED_SOUND_EXTRARANGE : -1, falloff_distance = 0)
	switch(ramping_speed)
		if(5 to 10)
			Multihit(target, user, 1)
		if(10 to 15)
			Multihit(target, user, 2)
		if(15 to 25)
			if(icon_state != "iron_maiden_open")
				playsound(src, 'sound/abnormalities/we_can_change_anything/change_gas.ogg', 50, TRUE)
				icon_state = "iron_maiden_open"
				update_icon_state()
			Multihit(target, user, 3)
	return

/obj/item/ego_weapon/iron_maiden/attack_self(mob/user)
	if(ramping_speed == 0)
		to_chat(user,span_notice("It is already revved down!"))
		return
	to_chat(user,span_notice("You being to cool down [src]."))
	playsound(src, 'sound/abnormalities/we_can_change_anything/change_gas.ogg', 50, TRUE)
	if(do_after(user, 2 SECONDS, src))
		icon_state = "iron_maiden"
		update_icon_state()
		playsound(src, 'sound/abnormalities/we_can_change_anything/change_start.ogg', 50, FALSE)
		ramping_speed = 0
		ramping_damage = 0
		force = initial(force)
		to_chat(user,span_notice("The mechanism on [src] dies down!"))

//Nihil Event rewards
/obj/item/ego_weapon/greed_nihil
	name = "worthless greed"
	desc = "The magical girl, who was no longer a magical girl, ate many things. \
	Authority, money, fame, and many other forms of pleasure. She ended up eating away anything in her sight."
	special = "This weapon dashes to the target and deals its damage after a short windup. This weapon can prepare an attack from up to 3 tiles from the target.<br>\
	Use in hand to preform a charge attack."
	hitsound = 'sound/abnormalities/kog/GreedHit2.ogg'
	icon_state = "greed"
	force = 50
	modified_attack_speed = 0.7
	attack_verb_continuous = list("mauls", "crunches", "chews")
	attack_verb_simple = list("maul", "crunch", "chew")
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 120,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 80

						)

	var/charging = FALSE
	var/charge_damage = 150
	var/charge_wind_up = 0.5 SECONDS
	var/can_charge = TRUE
	var/prepare_charge = FALSE
	var/charge_cooldown_time = 4.5 SECONDS

/obj/item/ego_weapon/greed_nihil/attack(mob/living/target, mob/living/user)
	if(!CanUseEgo(user) || charging)
		return
	charging = TRUE
	if(do_after(user, CLICK_CD_MELEE * 0.4 * user.next_move_modifier, src, 0, extra_checks=CALLBACK(src, PROC_REF(attack_check), user, target)))
		charging = FALSE
		if(!target.Adjacent(user))
			playsound(src, 'sound/weapons/fwoosh.ogg', 300, FALSE, 9)
			for(var/i in 2 to get_dist(user, target))
				var/turf/T = get_step(get_turf(user), get_dir(user, target))
				var/stop_charge = FALSE
				if(T.density)
					stop_charge = TRUE
					break
				for(var/obj/structure/window/W in T.contents)
					stop_charge = TRUE
					break
				for(var/obj/machinery/door/MD in T.contents)
					if(!MD.CanAStarPass(null))
						stop_charge = TRUE
						break
					if(MD.density)
						INVOKE_ASYNC(MD, TYPE_PROC_REF(/obj/machinery/door, open), 2)
				if(stop_charge)
					break

				var/obj/effect/temp_visual/decoy/D = new /obj/effect/temp_visual/decoy(get_turf(user), user)
				D.alpha = min(150 + (i-1)*15, 255)
				animate(D, alpha = 0, time = 4 + (i-1))
				user.forceMove(T)

			if(!target.Adjacent(user))
				to_chat(user, "<span class='spider'><b>Your attack was interrupted!</b></span>")
				return
			user.Immobilize(1) // We don't really want someone attacking and moving back out over and over
			to_chat(user, span_danger("You rush towards [target]!"))
		var/old_stat = target.stat
		target.visible_message(span_danger("[user] rears up and slams into [target]!"), \
						span_userdanger("[user] mauls you with everything they got!!"), vision_distance = COMBAT_MESSAGE_RANGE, ignored_mobs = user)
		to_chat(user, span_danger("You throw your entire body into this punch!"))
		user.changeNext_move(CLICK_CD_MELEE * 0.3)
		..()
		if((target.stat == DEAD && old_stat != DEAD) && !(target.status_flags & GODMODE))
			target.gib()
			Greed_Check(user)
	else
		charging = FALSE
		to_chat(user, "<span class='spider'><b>Your attack was interrupted!</b></span>")
		return

/obj/item/ego_weapon/greed_nihil/proc/attack_check(mob/living/user, mob/living/target)
	if(!target || !user)
		return FALSE
	if(QDELETED(target) || QDELETED(user))
		return FALSE
	if((get_dist(user, target) > 6) || (!(can_see(user, target, 6))))
		return FALSE
	if(target.stat == DEAD)
		return FALSE
	return TRUE

/obj/item/ego_weapon/greed_nihil/attack_self(mob/user) //spin attack with knockback
	if(!CanUseEgo(user) || charging)
		return
	if(!can_charge)
		to_chat(user,span_warning("You attacked too recently."))
		return
	if(!prepare_charge)
		prepare_charge = TRUE
		to_chat(user,span_notice("You prepare to preform a dash."))
		filters += filter(type="drop_shadow", x=0, y=0, size=5, offset=2, color=rgb(100, 100, 100))
	else
		prepare_charge = FALSE
		to_chat(user,span_notice("You decide to not preform a dash."))
		filters = null
	. = ..()

/obj/item/ego_weapon/greed_nihil/dropped(mob/user)
	. = ..()
	filters = null
	prepare_charge = FALSE

/obj/item/ego_weapon/greed_nihil/afterattack(atom/A, mob/living/user, proximity_flag, params)
	if(!CanUseEgo(user) || charging)
		return
	if(!prepare_charge)
		if(!isliving(A) || !(A in view(user, 3)))
			return
		if(!(A.Adjacent(user)) && attack_check(user, A))
			attack(A, user)
		return
	var/turf/target_turf = get_turf(A)
	if(!istype(target_turf))
		return
	..()
	to_chat(user,span_notice("You start charging."))
	filters = null
	prepare_charge = FALSE
	charging = TRUE
	ADD_TRAIT(src, TRAIT_NODROP, STICKY_NODROP)
	can_charge = FALSE
	var/list/been_hit = list()
	var/turf/end_turf = get_ranged_target_turf_direct(user, target_turf, 12, 0)
	var/list/turf_list = getline(user, end_turf)
	for(var/turf/T in turf_list)
		var/dir = get_dir(get_turf(src), T)
		user.setDir(dir)
		var/stop_charge = FALSE
		if(T.density)
			break
		for(var/obj/structure/window/W in T.contents)
			stop_charge = TRUE
			break
		for(var/obj/machinery/door/MD in T.contents)
			if(!MD.CanAStarPass(null))
				stop_charge = TRUE
				break
			if(MD.density)
				INVOKE_ASYNC(MD, TYPE_PROC_REF(/obj/machinery/door, open), 2)
		if(stop_charge)
			break
		if(QDELETED(user))
			charge_reset_forced()
			return
		user.forceMove(T)
		var/aoe = charge_damage
		var/justicemod = get_attack_multiplier(user)
		aoe *= justicemod
		aoe *= force_multiplier
		for(var/mob/living/L in range(1, user))
			if(L == user)
				continue
			if(user.faction_check_mob(L))
				continue
			if(L in been_hit)
				continue
			if(L.stat == DEAD)
				continue
			been_hit += L
			L.deal_damage(aoe, RED_DAMAGE, user, attack_type = (ATTACK_TYPE_MELEE | ATTACK_TYPE_SPECIAL))
			var/throw_target = get_edge_target_turf(L, dir)
			var/whack_speed = (prob(60) ? 2 : 4)
			L.throw_at(throw_target, rand(2, 4), whack_speed, user)
			L.visible_message(span_danger("[user] tackles [L]!"))
			playsound(T, 'sound/abnormalities/kog/GreedHit1.ogg', 40, 1)
			playsound(T, 'sound/abnormalities/kog/GreedHit2.ogg', 30, 1)
			if((L.stat == DEAD) && !(L.status_flags & GODMODE))
				L.gib()
				Greed_Check(user)
		for(var/turf/open/R in range(1, T))
			new /obj/effect/temp_visual/small_smoke/halfsecond(R)
			playsound(src,'sound/effects/bamf.ogg', 70, TRUE, 20)
		user.setDir(dir)
		user.Immobilize(0.3)
		sleep(0.3)
	REMOVE_TRAIT(src, TRAIT_NODROP, STICKY_NODROP)
	addtimer(CALLBACK(src, PROC_REF(charge_reset)), charge_cooldown_time)
	charging = FALSE

/obj/item/ego_weapon/greed_nihil/proc/charge_reset_forced()
	REMOVE_TRAIT(src, TRAIT_NODROP, STICKY_NODROP)
	charge_reset()

/obj/item/ego_weapon/greed_nihil/proc/charge_reset()
	can_charge = TRUE
	charging = FALSE

/obj/item/ego_weapon/greed_nihil/proc/Greed_Check(mob/living/carbon/human/user)
	var/obj/item/clothing/suit/armor/ego_gear/greed_nihil/Z = user.get_item_by_slot(ITEM_SLOT_OCLOTHING)
	if(!istype(Z))
		return
	if(!user.has_status_effect(/datum/status_effect/display/worthless_greed))
		to_chat(user,span_notice("Greed starts to seep into your heart, enpowering your strength."))
		new /obj/effect/particle_effect/sparks(get_turf(user))
	user.adjustBruteLoss(-8)
	user.apply_status_effect(/datum/status_effect/display/worthless_greed)

/datum/status_effect/display/worthless_greed
	id = "worthless_greed"
	status_type = STATUS_EFFECT_REFRESH
	display_name = "greed"
	duration = 150 // 15 seconds
	alert_type = null

/datum/status_effect/display/worthless_greed/on_apply()
	. = ..()
	owner.damage_mult *= 1.3

/datum/status_effect/display/worthless_greed/on_remove()
	. = ..()
	owner.damage_mult /= 1.3

/obj/item/ego_weapon/shield/despair_nihil
	name = "meaningless despair"
	desc = "When Justice turns its back once more, several dozen blades will rove without a purpose. \
	The swords will eventually point at those she could not protect."
	special = "This weapon has a combo system."
	icon_state = "despair_nihil"
	force = 16
	attack_speed = 1
	modified_attack_speed = 0.4
	damtype = WHITE_DAMAGE

	attack_verb_continuous = list("stabs", "attacks", "slashes")
	attack_verb_simple = list("stab", "attack", "slash")
	hitsound = 'sound/weapons/ego/rapier1.ogg'
	reductions = list(50, 50, 50, 60) //210 - 300
	projectile_block_duration = 0.4 SECONDS
	block_duration = 1.5 SECONDS
	block_cooldown = 2 SECONDS
	debuff_duration = 0
	block_message = "You attempt to parry the attack!"
	hit_message = "parries the attack!"
	block_cooldown_message = "You rearm your blade."
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 120
							)
	var/combo = 1
	var/combo_time
	var/combo_wait = 10
	var/mob/living/current_holder
	var/list/protection_list = list()
	var/list/current_beams = list()

/obj/item/ego_weapon/shield/despair_nihil/equipped(mob/user, slot)
	. = ..()
	if(!user)
		return
	current_holder = user

/obj/item/ego_weapon/shield/despair_nihil/dropped(mob/user)
	. = ..()
	current_holder = null

/obj/item/ego_weapon/shield/despair_nihil/Destroy(mob/user)
	CleanUpProtection(user)
	return ..()

//This is like an anime character attacking like 4 times with the 4th one as a finisher attack.
/obj/item/ego_weapon/shield/despair_nihil/attack(mob/living/M, mob/living/user)
	if(!CanUseEgo(user))
		return
	if(world.time > combo_time)
		combo = 1
	combo_time = world.time + combo_wait
	if(combo==4)
		combo = 1
		projectile_block_duration = 2 SECONDS
		user.changeNext_move(CLICK_CD_MELEE * 2)
		force *= 5	// Should actually keep up with normal damage.
		playsound(src, 'sound/weapons/fixer/generic/sword5.ogg', 50, FALSE, 9)
		to_chat(user,span_warning("You are offbalance, you take a moment to reset your stance."))
	else
		user.changeNext_move(CLICK_CD_MELEE * 0.4)
		projectile_block_duration = 0.4 SECONDS
	..()
	combo += 1
	force = initial(force)

/obj/item/ego_weapon/shield/despair_nihil/EnableBlock(mob/living/carbon/human/user)
	block_duration = initial(block_duration)
	for(var/i = 1 to 3)
		reductions[i] = initial(reductions[i])
	var/obj/item/clothing/suit/armor/ego_gear/despair_nihil/Z = user.get_item_by_slot(ITEM_SLOT_OCLOTHING)
	if(!istype(Z) || user.has_status_effect(/datum/status_effect/despair_nihil))
		calculate_resistances_list()
		return ..()
	if(LAZYLEN(protection_list) || LAZYLEN(current_beams))
		CleanUpProtection(user)
	var/friend_count = 0
	var/armor_boost = 50
	for(var/mob/living/carbon/human/friend in oview(user, 10))
		if(friend.ckey && friend.stat != DEAD && friend != user)
			if(friend.has_status_effect(/datum/status_effect/despair_nihil))
				continue
			block_duration += 1 SECONDS
			Protect(user, friend)
			friend_count++
			armor_boost += 10
			if(friend_count >= 3)
				break
	user.apply_status_effect(/datum/status_effect/despair_nihil)
	for(var/i = 1 to 3)
		reductions[i] = armor_boost
	if(friend_count > 0)
		user.playsound_local(get_turf(user), 'sound/abnormalities/despairknight/gift.ogg', 50, 0)
	calculate_resistances_list()
	. = ..()

/obj/item/ego_weapon/shield/despair_nihil/DisableBlock(mob/living/carbon/human/user)
	. = ..()
	CleanUpProtection(user)

/obj/item/ego_weapon/shield/despair_nihil/proc/Protect(mob/living/carbon/human/user, mob/living/carbon/human/H)
	if(QDELETED(user) || QDELETED(H))
		return
	H.playsound_local(get_turf(H), 'sound/abnormalities/despairknight/gift.ogg', 50, 0)
	H.apply_status_effect(/datum/status_effect/despair_nihil)
	H.physiology.red_mod *= 0.5
	H.physiology.white_mod *= 0.5
	H.physiology.black_mod *= 0.5
	H.physiology.pale_mod *= 0.5
	RegisterSignal(H, COMSIG_MOB_APPLY_DAMGE, PROC_REF(SplitDamage))
	RegisterSignal(H, COMSIG_LIVING_DEATH, PROC_REF(OnProtectedDeath))
	RegisterSignal(H, COMSIG_PARENT_QDELETING, PROC_REF(OnProtectedDeath))
	protection_list += H
	var/datum/beam/new_beam = user.Beam(H, icon_state="despairbeam", time=INFINITY, maxdistance=INFINITY, beam_type=/obj/effect/ebeam/medical)
	current_beams += new_beam

/obj/item/ego_weapon/shield/despair_nihil/proc/CleanUpProtection(mob/living/carbon/human/user)
	user.remove_status_effect(/datum/status_effect/despair_nihil)
	for(var/datum/beam/B in current_beams)
		current_beams -= B
		qdel(B)
	for(var/mob/living/carbon/human/H in protection_list)
		if(QDELETED(H))
			continue
		RemoveFromList(H)
	current_beams.Cut()
	protection_list.Cut()

/obj/item/ego_weapon/shield/despair_nihil/proc/RemoveFromList(mob/living/carbon/human/H)
	if(!H)
		return
	protection_list -= H
	H.remove_status_effect(/datum/status_effect/despair_nihil)
	H.physiology.red_mod /= 0.5
	H.physiology.white_mod /= 0.5
	H.physiology.black_mod /= 0.5
	H.physiology.pale_mod /= 0.5
	UnregisterSignal(H, COMSIG_MOB_APPLY_DAMGE, PROC_REF(SplitDamage))
	UnregisterSignal(H, COMSIG_LIVING_DEATH, PROC_REF(OnProtectedDeath))
	UnregisterSignal(H, COMSIG_PARENT_QDELETING, PROC_REF(OnProtectedDeath))

/obj/item/ego_weapon/shield/despair_nihil/proc/OnProtectedDeath(mob/living/carbon/human/H)
	if(!H)
		return
	if(!(H in protection_list))
		return

	for(var/datum/beam/B in current_beams)
		if(B.target == H)
			current_beams -= B
			qdel(B)
	RemoveFromList(H)

/obj/item/ego_weapon/shield/despair_nihil/proc/SplitDamage(mob/living/carbon/human/source, damage, damagetype, def_zone, mob/attacker, damage_flags, attack_type)
	if(!current_holder)
		return
	if(damage <= 0)
		return
	if(!(damagetype in list(RED_DAMAGE, WHITE_DAMAGE, BLACK_DAMAGE, PALE_DAMAGE)))
		return
	var/damage_done = damage
	switch(damagetype)
		if(RED_DAMAGE)
			damage_done *= source.physiology.red_mod
		if(WHITE_DAMAGE)
			damage_done *= source.physiology.white_mod
		if(BLACK_DAMAGE)
			damage_done *= source.physiology.black_mod
		if(PALE_DAMAGE)
			damage_done *= source.physiology.pale_mod
	//Since COMSIG_MOB_APPLY_DAMGE doesn't carry over the block var, there will be some jank with Puss in Boot's finisher but ehh who cares
	current_holder.deal_damage(damage_done, damagetype, attacker, damage_flags, attack_type, null, def_zone = def_zone)

//We don't want any infinite loop nonsense if 2 people try to protect each other
/datum/status_effect/despair_nihil
	id = "despair_nihil"
	status_type = STATUS_EFFECT_UNIQUE
	duration = -1
	alert_type = null

/obj/item/ego_weapon/wrath_nihil
	name = "senseless wrath"
	desc = "The Servant of Wrath valued justice and balance more than anyone, but she began sharing knowledge with the \
	Hermit - an enemy of her realm, becoming friends with her in secret."
	lefthand_file = 'icons/mob/inhands/64x64_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/64x64_righthand.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	icon_state = "wrath"
	force = 30
	attack_speed = 1.2
	special = "This weapon possesses a devastating Red AND Black damage AoE that causes a crippling speed lowering Black DOT debuff. Be careful!"
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 120,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 80
							)
	var/aoe_damage = 15
	var/aoe_damage_type = BLACK_DAMAGE
	var/aoe_range = 2
	var/combo = 1
	var/combo_wait = 12
	var/combo_time

/obj/item/ego_weapon/wrath_nihil/get_clamped_volume()
	return 30

/obj/item/ego_weapon/wrath_nihil/attack(mob/living/M, mob/living/carbon/human/user)
	var/turf/target_turf = get_turf(M)
	if(combo_time < world.time)
		combo = 1
	combo_time = world.time + combo_wait
	switch(combo)
		if(1)
			hitsound = 'sound/abnormalities/wrath_servant/big_smash1.ogg'
		if(2)
			hitsound = 'sound/abnormalities/wrath_servant/big_smash2.ogg'
		if(3)
			hitsound = 'sound/abnormalities/wrath_servant/big_smash3.ogg'
	var/damage = aoe_damage * get_attack_multiplier(user)
	damage *= force_multiplier
	if(combo >= 3)
		combo = 1
		damage *= 1.5
		force *= 1.5
	. = ..()
	force = initial(force)
	if(!.)
		return FALSE
	combo ++
	var/armor_check = FALSE
	var/obj/item/clothing/suit/armor/ego_gear/wrath_nihil/Z = user.get_item_by_slot(ITEM_SLOT_OCLOTHING)
	if(istype(Z))
		armor_check = TRUE
	for(var/turf/open/T in RANGE_TURFS(aoe_range, target_turf))
		var/obj/effect/temp_visual/small_smoke/halfsecond/smonk = new(T)
		smonk.color = COLOR_BLACK
		var/list/been_hit = QDELETED(M) ? list() : list(M)
		user.HurtInTurf(T, been_hit, damage, damtype, hurt_mechs = TRUE, check_faction = armor_check, hurt_structure = TRUE, break_not_destroy = TRUE, attack_type = (ATTACK_TYPE_MELEE | ATTACK_TYPE_SPECIAL))
		for(var/mob/living/L in user.HurtInTurf(T, list(), damage, aoe_damage_type, check_faction = armor_check, hurt_mechs = TRUE, hurt_structure = TRUE, break_not_destroy = TRUE, attack_type = (ATTACK_TYPE_MELEE | ATTACK_TYPE_SPECIAL)))
			if(L.stat == DEAD)
				continue
			if(QDELETED(L))
				continue
			var/datum/status_effect/display/nihil_erosion/NE = L.has_status_effect(/datum/status_effect/display/nihil_erosion)
			if(NE)
				NE.empowered = armor_check
			L.apply_status_effect(/datum/status_effect/display/nihil_erosion, armor_check)
	aoe_range = 2

/datum/status_effect/display/nihil_erosion
	id = "nihil_erosion"
	status_type = STATUS_EFFECT_REFRESH
	duration = 5 SECONDS
	tick_interval = 5 //Two tick every second
	on_remove_on_mob_delete = TRUE
	display_name = "wrath"
	alert_type = null
	var/damage_amount = 10
	var/already_empowered = FALSE
	var/empowered = FALSE

/datum/status_effect/display/nihil_erosion/on_creation(mob/living/new_owner, buff_empowered)
	empowered = buff_empowered
	return ..()

/datum/status_effect/display/nihil_erosion/on_apply()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/nihil_erosion)
	playsound(owner, 'sound/effects/wounds/sizzle2.ogg', 25, TRUE)
	if(empowered && !already_empowered)
		already_empowered = TRUE
		if(ishuman(owner))
			var/mob/living/carbon/human/H = owner
			H.physiology.red_mod *= 1.2
			H.physiology.white_mod *= 1.2
			H.physiology.black_mod *= 1.2
			H.physiology.pale_mod *= 1.2
			return ..()
		var/mob/living/simple_animal/M = owner
		M.AddModifier(/datum/dc_change/nihil_erosion)
	return ..()

/datum/status_effect/display/nihil_erosion/refresh()
	. = ..()
	if(empowered && !already_empowered)
		already_empowered = TRUE
		if(ishuman(owner))
			var/mob/living/carbon/human/H = owner
			H.physiology.red_mod *= 1.2
			H.physiology.white_mod *= 1.2
			H.physiology.black_mod *= 1.2
			H.physiology.pale_mod *= 1.2
			return
		var/mob/living/simple_animal/M = owner
		M.AddModifier(/datum/dc_change/nihil_erosion)

/datum/status_effect/display/nihil_erosion/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/nihil_erosion)
	if(already_empowered)
		if(ishuman(owner))
			var/mob/living/carbon/human/H = owner
			H.physiology.red_mod /= 1.2
			H.physiology.white_mod /= 1.2
			H.physiology.black_mod /= 1.2
			H.physiology.pale_mod /= 1.2
			return ..()
		var/mob/living/simple_animal/M = owner
		M.RemoveModifier(/datum/dc_change/nihil_erosion)
	return ..()

/datum/status_effect/display/nihil_erosion/tick()
	if(QDELETED(owner) || owner.stat == DEAD)
		qdel(src)
		return
	var/damage = damage_amount
	if(ishuman(owner))
		damage /= 2
	owner.deal_damage(damage_amount, BLACK_DAMAGE, attack_type = (ATTACK_TYPE_STATUS))
	playsound(owner, 'sound/effects/wounds/sizzle2.ogg', 25, TRUE)

/datum/movespeed_modifier/nihil_erosion
	variable = TRUE
	multiplicative_slowdown = 1.5
	flags = IS_ACTUALLY_MULTIPLICATIVE

//Tutorial
/obj/item/ego_weapon/tutorial
	name = "rookie dagger"
	desc = "E.G.O intended for Agent Education"
	icon_state = "rookie"
	force = 3
	damtype = RED_DAMAGE
	attack_verb_continuous = list("cuts", "stabs", "slashes")
	attack_verb_simple = list("cuts", "stabs", "slashes")

/obj/item/ego_weapon/tutorial/white
	name = "fledgling dagger"
	icon_state = "fledgling"
	damtype = WHITE_DAMAGE

/obj/item/ego_weapon/tutorial/black
	name = "apprentice dagger"
	icon_state = "apprentice"
	damtype = BLACK_DAMAGE

/obj/item/ego_weapon/tutorial/pale
	name = "freshman dagger"
	icon_state = "freshman"
	damtype = PALE_DAMAGE

/obj/item/ego_weapon/home //From my sweet home.
	name = "my home"
	desc = "Because I'm a home, a happy little home."
	special = "This weapon has a ranged attack."
	icon_state = "home"
	lefthand_file = 'icons/mob/inhands/64x64_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/64x64_righthand.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	force = 18
	attack_speed = 1.2
	damtype = BLACK_DAMAGE
	attack_verb_continuous = list("swipes", "slashes")
	attack_verb_simple = list("swipe", "slash")
	hitsound = 'sound/weapons/fixer/generic/sword3.ogg'
	attribute_requirements = list(
							TEMPERANCE_ATTRIBUTE = 40
							)

	charge = TRUE
	ability_type = ABILITY_UNIQUE
	charge_effect = "Fires a laser"
	charge_cost = 4
	charge_cap = 20
	var/icon_timer
	var/gun_cooldown
	var/gun_cooldown_time = 0.8 SECONDS

/obj/item/ego_weapon/home/Initialize()
	. = ..()
	AddElement(/datum/element/update_icon_updates_onmob)

/obj/item/ego_weapon/home/proc/IconOff()
	icon_state = "home"
	update_icon_state()

/obj/item/ego_weapon/home/afterattack(atom/target, mob/living/user, proximity_flag, clickparams)
	..()

	if(!currently_charging)
		return

	if(!proximity_flag && gun_cooldown <= world.time)
		var/turf/proj_turf = user.loc
		if(!isturf(proj_turf))
			return

		currently_charging = FALSE
		charge_amount -= charge_cost

		icon_state = "home_glow"
		update_icon_state()
		if(icon_timer)
			deltimer(icon_timer)
		icon_timer = addtimer(CALLBACK(src, PROC_REF(IconOff)), 20)
		var/obj/projectile/ego_bullet/home/G = new /obj/projectile/ego_bullet/home(proj_turf)
		G.fired_from = src
		playsound(user, 'sound/abnormalities/steam/exhale.ogg', 100, TRUE)
		G.firer = user
		G.preparePixelProjectile(target, user, clickparams)
		G.fire()
		gun_cooldown = world.time + gun_cooldown_time

/obj/projectile/ego_bullet/home
	name = "laser"
	damage = 30
	damage_type = BLACK_DAMAGE
	hitscan = TRUE
	muzzle_type = /obj/effect/projectile/muzzle/laser/snapshot
	tracer_type = /obj/effect/projectile/tracer/laser/snapshot
	impact_type = /obj/effect/projectile/impact/laser/snapshot
	color = "#FF9C39"
	wound_bonus = -100
	bare_wound_bonus = -100
