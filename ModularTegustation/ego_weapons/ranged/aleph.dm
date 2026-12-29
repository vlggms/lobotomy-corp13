/obj/item/ego_weapon/ranged/star
	name = "sound of a star"
	desc = "The star shines brighter as our despair gathers. The weapon's small, evocative sphere fires a warm ray."
	icon_state = "star"
	inhand_icon_state = "star"
	special = "This weapon does an additional number of follow-up shots based on the wielder's SP.\nThis weapon also has IFF capabilities and pierces all hostile targets."

	force = 18
	damtype = WHITE_DAMAGE
	attack_speed = 0.5

	projectile_path = /obj/projectile/ego_bullet/star
	weapon_weight = WEAPON_MEDIUM
	spread = 0
	burst_size = 3
	burst_delay = 1.5
	fire_delay = 15
	max_shots = 60
	ammo_on_reload = 1
	reloadtime = 0.1 SECONDS
	passive_reload = 3 SECONDS
	reload_start_sound = 'sound/weapons/pulse.ogg'
	reload_text = "The weapon starts to recharge."

	fire_sound = 'sound/weapons/ego/star.ogg'
	vary_fire_sound = TRUE
	fire_sound_volume = 25
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 100,
							TEMPERANCE_ATTRIBUTE = 100,
							JUSTICE_ATTRIBUTE = 80
							)

/obj/item/ego_weapon/ranged/star/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, temporary_damage_multiplier = 1)
	if(!CanUseEgo(user))
		return
	burst_size = 1
	if(user.sanityhealth >= (user.maxSanity * 0.3))
		burst_size = 2
	if(user.sanityhealth >= (user.maxSanity * 0.6))
		burst_size = 3
	return ..()

/obj/item/ego_weapon/ranged/star/suicide_act(mob/living/carbon/user)
	. = ..()
	user.visible_message(span_suicide("[user]'s legs distort and face opposite directions, as [user.p_their()] torso seems to pulsate! It looks like [user.p_theyre()] trying to commit suicide!"))
	playsound(src, 'sound/abnormalities/bluestar/pulse.ogg', 50, FALSE, 40, falloff_distance = 10)
	user.unequip_everything()
	QDEL_IN(user, 1)
	return MANUAL_SUICIDE

/obj/item/ego_weapon/ranged/adoration
	name = "adoration"
	desc = "A big mug filled with mysterious slime that never runs out. \
	It’s the byproduct of some horrid experiment in a certain laboratory that eventually failed."
	icon_state = "adoration"
	inhand_icon_state = "adoration"

	force = 40
	damtype = BLACK_DAMAGE

	projectile_path = /obj/projectile/ego_bullet/adoration
	weapon_weight = WEAPON_MEDIUM
	fire_delay = 15
	pellets = 3
	variance = 15
	randomspread = FALSE
	max_shots = 16
	ammo_on_reload = 1
	passive_reload = 3 SECONDS
	reloadtime = 0.3 SECONDS
	reload_start_sound = 'sound/abnormalities/meltinglove/ranged_hit.ogg'
	reload_text = "The slime within the weapon starts to regenerate."

	fire_sound = 'sound/effects/attackblob.ogg'
	fire_sound_volume = 50
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 100,
							JUSTICE_ATTRIBUTE = 80
							)
	alternate_reload_time = 5
	alternate_fire_name = "Infectious Love"
	alternate_projectile_path = /obj/projectile/ego_bullet/adoration/super
	alternate_info = "This weapon fires a large, slow moving glob of goo that costs twice as much ammo to fire and reqires the weapon to be charged up to fire. \
	The glob of goo deals damage in an area while applying a DOT effect."
	alternate_reload_type = RELOADTYPE_SHARED_MAGAZINE
	alternate_fire_sound = 'sound/abnormalities/meltinglove/ranged.ogg'
	alternate_pellets = 1
	alternate_variance  = 0
	alternate_toggle_sound = 'sound/effects/attackblob.ogg'
	alternate_toggle_sound_volume = 50
	alternate_toggle_enabled_message = span_notice("You focus, changing for a charge up shot.")
	alternate_toggle_disabled_message = span_notice("You focus, changing for a spread shot.")

/obj/item/ego_weapon/ranged/adoration/EnableAltfire(mob/user, silent = TRUE)
	. = ..()
	variance = 0
	ammo_per_shot = 2
	chargetime = 5

/obj/item/ego_weapon/ranged/adoration/DisableAltfire(mob/user, silent = TRUE)
	. = ..()
	variance = initial(variance)
	ammo_per_shot = 1
	chargetime = 0

/obj/item/ego_weapon/ranged/nihil
	name = "nihil"
	desc = "Having decided to trust its own intuition, the jester spake the names of everyone it had met on that path with each step it took."
	special = "This weapon does damage in an area after a delay that inflicts a stacking damage down debuff.<br>\
	This weapon can become stronger by consuming 4 special items."
	icon_state = "nihil"
	inhand_icon_state = "nihil"
	force = 18
	attack_speed = 0.5
	damtype = BLACK_DAMAGE
	projectile_path = /obj/projectile/ego_bullet/nihil
	weapon_weight = WEAPON_HEAVY
	fire_sound = 'sound/weapons/fixer/generic/energy1.ogg'
	fire_sound_volume = 50
	max_shots = 4
	fire_delay = 20
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 100,
							JUSTICE_ATTRIBUTE = 80
							)
	passive_reload = 4.4 SECONDS
	reloadtime = 0.5 SECONDS
	ammo_on_reload = 1
	reload_start_sound = 'sound/abnormalities/nihil/filter.ogg'
	reload_text = "The weapon starts to recharge its mana."
	var/aoe_range = 1
	var/ranged_damage = 120
	var/ranged_damage_increase = 20
	var/force_increase = 3

	var/list/ranged_damage_type = list(BLACK_DAMAGE)
	var/debuff_stacks = 1
	var/list/powers = list("hatred", "despair", "greed", "wrath")

/obj/item/ego_weapon/ranged/nihil/examine(mob/user)
	special = initial(special)
	if(powers[1] == "hearts")
		special += "<br>Hearts grant friendly fire immunity to its ranged attack."
	if(powers[2] == "spades")
		special += "<br>Spades grant increased area to its ranged attack."
	if(powers[3] == "diamonds")
		special += "<br>Diamonds grant a defense crippling debuff to its ranged attack."
	if(powers[4] == "clubs")
		special += "<br>Clubs grant a slowing debuff to its ranged attack."
	. = ..()

/obj/item/ego_weapon/ranged/nihil/GunAttackInfo()
	var/base_damage = ranged_damage
	var/damage = round(base_damage * force_multiplier * projectile_damage_multiplier, 0.1)
	var/damage_string = ""
	if(LAZYLEN(ranged_damage_type))
		switch(ranged_damage_type.len)
			if(1)
				damage_string = "[ranged_damage_type[1]] damage"
			if(2)
				damage_string = "[ranged_damage_type[1]] and [ranged_damage_type[2]] damage combined"
			if(3)
				damage_string = "[ranged_damage_type[1]], [ranged_damage_type[2]] and [ranged_damage_type[3]] damage combined"
			else
				damage_string = "[ranged_damage_type[1]], [ranged_damage_type[2]], [ranged_damage_type[3]] and [ranged_damage_type[4]] damage combined"

	return span_notice("Its magic deals [damage] [damage_string].[force_multiplier != 1 ? " (+ [(force_multiplier - 1) * 100]%)" : ""]")

/obj/item/ego_weapon/ranged/nihil/attackby(obj/item/I, mob/living/user, params)
	. = ..()
	if(!istype(I, /obj/item/nihil))
		return

	if(powers[1] == "hatred" && istype(I, /obj/item/nihil/heart))
		powers[1] = "hearts"
		IncreaseAttributes(user, powers[1])
		qdel(I)
	else if(powers[2] == "despair" && istype(I, /obj/item/nihil/spade))
		powers[2] = "spades"
		IncreaseAttributes(user, powers[2])
		qdel(I)
	else if(powers[3] == "greed" && istype(I, /obj/item/nihil/diamond))
		powers[3] = "diamonds"
		IncreaseAttributes(user, powers[3])
		qdel(I)
	else if(powers[4] == "wrath" && istype(I, /obj/item/nihil/club))
		powers[4]= "clubs"
		IncreaseAttributes(user, powers[4])
		qdel(I)
	else
		to_chat(user,"<span class='warning'>You have already used this upgrade!</span>")

/obj/item/ego_weapon/ranged/nihil/proc/IncreaseAttributes(user, current_suit)
	for(var/atr in attribute_requirements)
		if(atr == TEMPERANCE_ATTRIBUTE)
			attribute_requirements[atr] += 5
		else
			attribute_requirements[atr] += 10
	to_chat(user,"<span class='warning'>The requirements to use [src] have increased!</span>")

	switch(current_suit)
		if("hearts")
			to_chat(user,"<span class='nicegreen'>The ace of [current_suit] granted [src] the capability of no longer hitting allies!</span>")

		if("spades")
			to_chat(user,"<span class='nicegreen'>The ace of [current_suit] granted [src] the capability of dealing pale damage and has extra range!</span>")
			aoe_range += 1

		if("diamonds")
			to_chat(user,"<span class='nicegreen'>The ace of [current_suit] granted [src] the capability of dealing red damage and weakening defense!</span>")
		if("clubs")
			to_chat(user,"<span class='nicegreen'>The ace of [current_suit] granted [src] the capability of dealing white damage and slowing targets!</span>")
	BuildDamageList()
	ranged_damage += ranged_damage_increase
	force += force_increase
	to_chat(user,"<span class='nicegreen'>The ace of [current_suit] fades away as it makes [src] become even more powerful!</span>")
	return

/obj/item/ego_weapon/ranged/nihil/proc/BuildDamageList()
	ranged_damage_type = list()
	if(powers[3] == "diamonds")
		ranged_damage_type += RED_DAMAGE
	if(powers[4] == "clubs")
		ranged_damage_type += WHITE_DAMAGE
	ranged_damage_type += BLACK_DAMAGE
	if(powers[2] == "spades")
		ranged_damage_type += PALE_DAMAGE

/obj/item/ego_weapon/ranged/nihil/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, temporary_damage_multiplier = 1)
	if(!CanUseEgo(user))
		return

	//Shooting through walls wouldn't be a good idea
	if(!(target in view(10, user)))
		return

	if(HAS_TRAIT(user, TRAIT_PACIFISM) && lethal) // If the user has the pacifist trait, then they won't be able to fire [src] if the [lethal] var is TRUE.
		to_chat(user, span_warning("[src] is lethal! You don't want to risk harming anyone..."))
		return

	if(user)
		SEND_SIGNAL(user, COMSIG_MOB_FIRED_GUN, src, target, params, zone_override)

	SEND_SIGNAL(src, COMSIG_GUN_FIRED, user, target, params, zone_override)

	add_fingerprint(user)

	if(semicd)
		return
	DoAOE(user, target)
	process_chamber(user)
	semicd = TRUE
	addtimer(CALLBACK(src, PROC_REF(reset_semicd)), fire_delay)

	if(user)
		user.update_inv_hands()
	SSblackbox.record_feedback("tally", "gun_fired", 1, type)

	if(click_cooldown_override)
		user.changeNext_move(click_cooldown_override)
	else
		user.changeNext_move(CLICK_CD_RANGE)
	user.newtonian_move(get_dir(target, user))

	return TRUE

/obj/item/ego_weapon/ranged/nihil/proc/DoAOE(mob/living/user, mob/living/target)
	set waitfor = FALSE
	var/turf/target_turf = get_turf(target)
	var/damage_dealt = ranged_damage * force_multiplier * get_attack_multiplier(user)
	playsound(target_turf, 'sound/abnormalities/nihil/attack.ogg', 35, FALSE)
	new /obj/effect/temp_visual/guardian/phase(target_turf)
	sleep(4)
	new /obj/effect/temp_visual/guardian/phase/out(target_turf)
	sleep(4)
	var/obj/effect/temp_visual/VO = new /obj/effect/temp_visual/voidout(target_turf)
	var/matrix/new_matrix = matrix()
	new_matrix.Scale(0.25 + (0.75 * aoe_range))
	VO.transform = new_matrix
	for(var/mob/living/L in range(aoe_range, target_turf))
		var/mult = 1
		if(L == user)
			continue
		if(user.faction_check_mob(L))
			if(powers[1] == "hearts")
				continue
			mult = 0.2
		if(L.stat == DEAD)
			continue
		L.deal_split_damage(damage_dealt * mult, ranged_damage_type, user, attack_type = (ATTACK_TYPE_RANGED), flags = (DAMAGE_WHITE_HEALABLE))
		new /obj/effect/temp_visual/eldritch_smoke(get_turf(L))
		if(user.faction_check_mob(L))
			continue
		if(powers[3] == "diamonds")
			L.apply_status_effect(/datum/status_effect/display/nihil_disarm)
		if(powers[4] == "clubs")
			L.apply_status_effect(/datum/status_effect/display/nihil_bind)
		var/datum/status_effect/stacking/fake_void/V = L.has_status_effect(/datum/status_effect/stacking/fake_void)
		if(!V)
			L.apply_status_effect(/datum/status_effect/stacking/fake_void, debuff_stacks)
			L.OtherDamageEffect(debuff_stacks, "void")
		else
			var/stack_cap = (debuff_stacks * 5) + 3
			if(V.stacks < stack_cap)
				V.add_stacks(debuff_stacks)
				L.OtherDamageEffect(debuff_stacks, "void")

/obj/item/ego_weapon/ranged/nihil/PassiveReload(mob/user)
	if(show_passive_message)
		show_passive_message = FALSE
		playsound(src, reload_start_sound, 25, TRUE)

	deltimer(passive_reload_timer)
	OnReload(user)
	if(ammo_on_reload)
		shotsleft = min(shotsleft + ammo_on_reload, max_shots)
	else
		shotsleft = max_shots
	UpdateAmmoCounter()
	if(shotsleft < max_shots)
		passive_reload_timer = addtimer(CALLBACK(src, PROC_REF(PassiveReload), user), reloadtime, TIMER_STOPPABLE)
	else
		passive_reload_timer = null

//A fake version of Void Status
//Decrease damage
/datum/status_effect/stacking/fake_void
	id = "stacking_fake_void"
	status_type = STATUS_EFFECT_REFRESH
	duration = -1
	stacks = 0
	stack_decay = 1
	max_stacks = 25 // Caps out at around 33% less damage
	tick_interval = 0.5 SECONDS
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/void
	consumed_on_threshold = FALSE
	var/damage_mod = 1

/datum/status_effect/stacking/fake_void/on_apply()
	. = ..()
	if(!owner)
		return
	//Basically it scales inversely so that way lower amount of stacks can still decrease meaningful amounts of damage without high stacks gutting damage to non existance.
	damage_mod = 1 - ((stacks**0.8) / 40)
	owner.damage_mult *= damage_mod

/datum/status_effect/stacking/fake_void/add_stacks(stacks_added)//update your weaknesses
	. = ..()
	if(!owner)
		return
	if(stacks_added > 0)
		var/stack_power = max(1, stacks-stacks_added)
		//A very fucked up formula thats meant to prevent the debuff from being too easy to stack with the non fully powered up weapon
		var/decay_time = 10 * (70 * (stacks_added ** 1.35)) / (0.9 * (stack_power ** 1.52))
		decay_time = clamp(decay_time, 12 SECONDS, 0.5 SECONDS)
		tick_interval = world.time + decay_time
	owner.damage_mult /= damage_mod
	damage_mod =  1 - ((stacks**0.8) / 40)
	owner.damage_mult *= damage_mod

/datum/status_effect/stacking/fake_void/on_remove()
	. = ..()
	if(!owner)
		return
	owner.damage_mult /= damage_mod

/datum/status_effect/display/nihil_disarm
	id = "nihil_disarm"
	status_type = STATUS_EFFECT_REFRESH
	duration = 5 SECONDS
	on_remove_on_mob_delete = TRUE
	display_name = "nihil_disarm"
	alert_type = null

/datum/status_effect/display/nihil_erosion/on_creation(mob/living/new_owner, buff_empowered)
	empowered = buff_empowered
	return ..()

/datum/status_effect/display/nihil_disarm/on_apply()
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

/datum/status_effect/display/nihil_disarm/on_remove()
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

/datum/status_effect/display/nihil_bind
	id = "nihil_bind"
	status_type = STATUS_EFFECT_REFRESH
	duration = 5 SECONDS
	on_remove_on_mob_delete = TRUE
	display_name = "nihil_bind"
	alert_type = null

/datum/status_effect/display/nihil_bind/on_apply()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/nihil_bind)
	return ..()

/datum/status_effect/display/nihil_bind/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/nihil_bind)
	return ..()

/datum/movespeed_modifier/nihil_bind
	variable = TRUE
	multiplicative_slowdown = 1.6
	flags = IS_ACTUALLY_MULTIPLICATIVE

/obj/item/ego_weapon/ranged/pink
	name = "pink"
	desc = "Pink is considered to be the color of warmth and love, but is that true? \
			Can guns really bring peace and love?"
	icon_state = "pink"
	inhand_icon_state = "pink"
	special = "This weapon has a scope, and fires projectiles with zero travel time and IFF detection. Damage dealt is increased when hitting targets further away. Middle mouse button click/alt click to zoom in that direction."
	force = 40
	damtype = WHITE_DAMAGE
	projectile_path = /obj/projectile/ego_bullet/pink
	weapon_weight = WEAPON_HEAVY
	fire_sound = 'sound/abnormalities/armyinblack/pink.ogg'
	fire_delay = 20
	zoomable = TRUE
	zoom_amt = 10
	zoom_out_amt = 13
	max_shots = 5
	reloadtime = 2.1 SECONDS
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 100,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 80
							)
	var/mob/current_holder

/obj/item/ego_weapon/ranged/pink/before_firing(atom/target, mob/user)
	projectile_damage_multiplier = 1
	var/mob/living/carbon/human/myman = user
	var/obj/item/clothing/suit/armor/ego_gear/aleph/pink/Z = myman.get_item_by_slot(ITEM_SLOT_OCLOTHING)
	var/mult = 1
	if (istype(Z))
		mult += 0.1
	if(istype(myman.ego_gift_list[HELMET], /datum/ego_gifts/pink))
		mult += 0.1
	projectile_damage_multiplier *= mult
	..()

/obj/item/ego_weapon/ranged/pink/melee_attack_chain(mob/user, atom/target, params)
	if (!istype(user,/mob/living/carbon/human))
		return
	force = 40
	var/mob/living/carbon/human/myman = user
	var/obj/item/clothing/suit/armor/ego_gear/aleph/pink/Z = myman.get_item_by_slot(ITEM_SLOT_OCLOTHING)
	var/mult = 1
	if (istype(Z))
		mult += 0.1
	if(istype(myman.ego_gift_list[HELMET], /datum/ego_gifts/pink))
		mult += 0.1
	force *= mult
	. = ..()

/obj/item/ego_weapon/ranged/pink/MiddleClickAction(atom/target, mob/living/user)
	. = ..()
	if(.)
		return
	zoom(user, get_cardinal_dir(user, target))

/obj/item/ego_weapon/ranged/pink/zoom(mob/living/user, direc, forced_zoom)
	if(!CanUseEgo(user))
		return
	if(!user || !user.client)
		return
	if(isnull(forced_zoom))
		zoomed = !zoomed
	else
		zoomed = forced_zoom
	if(src != user.get_active_held_item())
		if(!zoomed)
			UnregisterSignal(user, COMSIG_MOVABLE_MOVED)
			UnregisterSignal(user, COMSIG_ATOM_DIR_CHANGE)
			user.client.view_size.zoomIn()
		return
	if(!zoomed)
		UnregisterSignal(user, COMSIG_MOVABLE_MOVED)
		UnregisterSignal(user, COMSIG_ATOM_DIR_CHANGE)
		user.client.view_size.zoomIn()
	else
		RegisterSignal(user, COMSIG_ATOM_DIR_CHANGE, PROC_REF(rotate))
		RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(UserMoved))
		user.client.view_size.zoomOut(zoom_out_amt, zoom_amt, direc)
	return zoomed

/obj/item/ego_weapon/ranged/pink/proc/UserMoved(mob/living/user, direc)
	SIGNAL_HANDLER
	zoom(user)//disengage

/obj/item/ego_weapon/ranged/pink/Destroy(mob/user)//FIXME: causes component runtimes
	if(!user)
		return ..()
	if(zoomed)
		UnregisterSignal(current_holder, COMSIG_MOVABLE_MOVED)
		UnregisterSignal(current_holder, COMSIG_ATOM_DIR_CHANGE)
		current_holder = null
		return ..()

/obj/item/ego_weapon/ranged/pink/dropped(mob/user)
	. = ..()
	if(!user)
		return
	if(zoomed)
		UnregisterSignal(current_holder, COMSIG_MOVABLE_MOVED)
		UnregisterSignal(current_holder, COMSIG_ATOM_DIR_CHANGE)
		current_holder = null

/obj/item/ego_weapon/ranged/arcadia
	name = "Et in Arcadia Ego"
	desc = "With the waxing of the sun, humanity wanes."
	icon_state = "arcadia"
	inhand_icon_state = "arcadia"
	force = 40
	projectile_path = /obj/projectile/ego_bullet/arcadia
	weapon_weight = WEAPON_HEAVY
	spread = 5
	recoil = 1.5
	fire_sound = 'sound/weapons/gun/rifle/shot_atelier.ogg'
	vary_fire_sound = TRUE
	fire_sound_volume = 30
	fire_delay = 7

	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 100
							)


	max_shots = 16	//Based off a henry .44
	reloadtime = 0.5 SECONDS
	ammo_on_reload = 1

/obj/item/ego_weapon/ranged/arcadia/judge
	name = "Judge"
	desc = "You will be judged; as I have."
	icon_state = "judge"
	inhand_icon_state = "judge"
	force = 40
	damtype = WHITE_DAMAGE
	projectile_path = /obj/projectile/ego_bullet/judge
	weapon_weight = WEAPON_MEDIUM	//Cannot be dual wielded
	recoil = 1
	fire_sound_volume = 30
	fire_delay = 3	//FAN THE HAMMER
	click_cooldown_override = 3

	max_shots = 6	//Based off a colt Single Action Navy
	reloadtime = 1 SECONDS


/obj/item/ego_weapon/ranged/havana
	name = "havana"
	desc = "Within it's simple design lies a lot of struggle"
	special = "This weapon fires short ranged flames that pierces through targets but loses damage the more targets it hits."
	icon_state = "havana"
	inhand_icon_state = "havana"
	force = 30
	damtype = PALE_DAMAGE
	projectile_path = /obj/projectile/ego_bullet/ego_hookah
	weapon_weight = WEAPON_HEAVY
	spread = 20
	fire_sound = 'sound/effects/burn.ogg'
	autofire = 0.04 SECONDS
	fire_sound_volume = 5
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 100
	)
	reloadtime = 3 SECONDS
	max_shots = 150

//Just a funny gold soda pistol. It was originally meant to just be a golden meme weapon, now it is the only pale gun, lol
/obj/item/ego_weapon/ranged/pistol/executive
	name = "executive"
	desc = "A pistol painted in black with a gold finish. Whenever this EGO is used, a faint scent of fillet mignon wafts through the air."
	icon_state = "executive"
	inhand_icon_state = "executive"
	special = "This weapon has pinpoint accuracy. \nThe final bullet of the clip does heavy damage. When the final bullet kills something, this weapon will automatically reload."
	force = 15
	damtype = PALE_DAMAGE
	burst_size = 1
	fire_delay = 5
	max_shots = 12
	reloadtime = 1.2 SECONDS
	fire_sound = 'sound/weapons/gun/pistol/shot.ogg'
	vary_fire_sound = FALSE
	fire_sound_volume = 70
	spread = 0
	variance = 0
	dual_wield_spread = 0
	projectile_path = /obj/projectile/ego_bullet/ego_executive
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 100,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 100
	)

/obj/item/ego_weapon/ranged/pistol/executive/proc/AutoReload(mob/user)
	if(shotsleft == max_shots)
		return
	playsound(src, 'sound/weapons/ego/executive_reload.ogg', 70, FALSE)
	shotsleft = max_shots
	UpdateAmmoCounter()
	to_chat(user, span_nicegreen("A new magazine materialized within [src]!"))
	// Might as well reload the other gun
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		for(var/obj/item/ego_weapon/ranged/pistol/executive/G in H.held_items)
			if(G == src || G.shotsleft == G.max_shots)
				continue
			G.shotsleft = G.max_shots
			G.UpdateAmmoCounter()
			playsound(G, 'sound/weapons/ego/executive_reload.ogg', 70, FALSE)
			to_chat(user, span_nicegreen("A new magazine materialized within the other [G]!"))

/obj/item/ego_weapon/ranged/pistol/executive/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, temporary_damage_multiplier = 1)
	if(!CanUseEgo(user))
		return
	if(shotsleft == 1)
		projectile_path = /obj/projectile/ego_bullet/ego_executive/kill_shot
		fire_sound = 'sound/weapons/ego/executive_shot.ogg'
	. = ..()
	if(!shotsleft)
		projectile_path = initial(projectile_path)
		fire_sound = initial(fire_sound)
		update_projectile_examine()

//Realized version
/obj/item/ego_weapon/ranged/lovejustice
	name = "love and justice"
	desc = "They told me I was special, that I was Chosen to do great things.\
	\nI was to be the Hero that everyone looked up to and defeat all that was Evil.\
	\nBut one day, a Jester asked me, 'when all the Villains of this world are slain, what then will the World need of you?'\
	\nShe who vowed to love the World, soon began to hate it with all her heart..."
	icon_state = "lovejustice"
	inhand_icon_state = "lovejustice"
	lefthand_file = 'icons/mob/inhands/64x64_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/64x64_righthand.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	special = "This weapon heals humans in a small area on hit. Successfully healing a human slightly lowers Arcana Slave's cooldown."
	force = 32
	attack_speed = 1
	damtype = BLACK_DAMAGE
	projectile_path = /obj/projectile/ego_bullet/ego_lovejustice
	weapon_weight = WEAPON_MEDIUM
	fire_delay = 15
	max_shots = 15
	ammo_on_reload = 1
	passive_reload = 2.5 SECONDS
	reloadtime = 0.2 SECONDS
	reload_start_sound = 'sound/abnormalities/hatredqueen/gun.ogg'
	reload_text = "The weapon starts to recharge its mana."
	fire_sound = 'sound/abnormalities/hatredqueen/attack.ogg'

	charge = TRUE
	charge_cost = 10
	attack_charge_gain = FALSE // we have a unique way of getting charge
	ability_type = ABILITY_UNIQUE
	custom_charge_gain = "This weapon gains a charge upon healing a human with its projectile."
	charge_effect = "Clicking on a target grants them a 'Mark of Villainy'. The mark increases the damage the target takes from this weapon and Arcana Slave."
	successfull_activation = "You will now mark an enemy!"
	cancel_activation = "You will no longer mark an enemy."
	failed_activation = "You don't have enough charge to cast a mark."
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 100,
							JUSTICE_ATTRIBUTE = 100
							)
	var/mark_cooldown
	var/mark_cooldown_time = 5 SECONDS

/obj/item/ego_weapon/ranged/lovejustice/GunAttackInfo(mob/user)
	return span_notice("Its magic deal [last_projectile_damage] randomly chosen damage.[force_multiplier != 1 ? " (+ [(force_multiplier - 1) * 100]%)" : ""]")

/obj/item/ego_weapon/ranged/lovejustice/afterattack(atom/target, mob/living/user, proximity_flag, clickparams)
	if(!CanUseEgo(user))
		return

	if(!currently_charging)
		return ..()
	if(mark_cooldown <= world.time)
		if(isliving(target))
			var/mob/living/L = target
			if(user.faction_check_mob(L))
				to_chat(user,span_warning("[src] is on your side!"))
				return
			if(L.stat == DEAD)
				to_chat(user,span_warning("[src] is dead!"))
				return
			currently_charging = FALSE
			charge_amount -= charge_cost
			L.apply_status_effect(/datum/status_effect/display/villan_mark)
			mark_cooldown = world.time + mark_cooldown_time
			playsound(src, 'sound/abnormalities/hatredqueen/casting.ogg', 65, FALSE, 4)
			to_chat(user,span_nicegreen("You mark [L] as a villan!"))
		return
	to_chat(user,span_warning("You marked someone too recently."))

/obj/item/ego_weapon/ranged/lovejustice/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, temporary_damage_multiplier = 1)
	if(!CanUseEgo(user))
		return
	. = ..()
	if(!.)
		return
	user.do_attack_animation(target, no_effect = TRUE)

/obj/item/ego_weapon/ranged/lovejustice/attack(mob/living/target, mob/living/carbon/human/user)
	if(target.has_status_effect(/datum/status_effect/display/villan_mark))
		force *= 1.3
	. = ..()
	force = initial(force)

/datum/status_effect/display/villan_mark
	id = "villan_mark"
	status_type = STATUS_EFFECT_REFRESH
	display_name = "villan"
	duration = 300 //30 seconds
	alert_type = null
