/// depending on the species, it will run the corresponding apply_damage code there
/mob/living/carbon/human/deal_damage(damage_amount, damage_type, source = null, flags = null, attack_type = null, blocked = null, def_zone = null, wound_bonus = 0, bare_wound_bonus = 0, sharpness = SHARP_NONE)
	if(GLOB.damage_type_shuffler?.is_enabled && IsColorDamageType(damage_type)) // Yes I have to do yet another shuffler check here because god damn it we're handling human damage in the species datum
		var/datum/damage_type_shuffler/shuffler = GLOB.damage_type_shuffler
		damage_type = shuffler.mapping_offense[damage_type]

	if(!PreDamageReaction(damage_amount, damage_type, source)) // If our forced argument isn't TRUE, then we expect to receive a TRUE from PreDamageReaction to continue the proc
		return FALSE

	. = dna.species.apply_damage(src, damage_amount, damage_type, source, flags, attack_type, blocked, def_zone, wound_bonus, bare_wound_bonus, sharpness)

	PostDamageReaction(., damage_type, flags & DAMAGE_UNTRACKABLE ? null : source)
	return TRUE



/mob/living/carbon/human/proc/adjustHealthLoss(amount, updating_health = TRUE, forced = FALSE, required_status)
	if(!forced && (status_flags & GODMODE))
		return FALSE
	if(amount > 0)
		take_overall_damage(amount, 0, 0, updating_health, required_status)
	else if(forced || !HAS_TRAIT(src, TRAIT_PHYSICAL_HEALING_BLOCKED))
		if(stat != DEAD)
			HealingEffect("healing")
		heal_overall_damage(abs(amount), 0, 0, required_status ? required_status : null, updating_health)
	return amount

//// Damage Effects
/mob/living/carbon/human/adjustBruteLoss(amount, updating_health = TRUE, forced = FALSE)
	if(stat != DEAD)
		DamageEffect(amount, BRUTE)
	return ..()

/mob/living/carbon/human/adjustRedLoss(amount, updating_health = TRUE, forced = FALSE)
	if(stat != DEAD)
		DamageEffect(amount, RED_DAMAGE)
	return adjustHealthLoss(amount, forced = forced)

/mob/living/carbon/human/adjustWhiteLoss(amount, updating_health = TRUE, forced = FALSE, white_healable = FALSE)
	var/damage_amt = amount
	if(sanity_lost && white_healable) // Heal sanity instead.
		damage_amt *= -1
	if(stat != DEAD)
		DamageEffect(amount, WHITE_DAMAGE)
	if(HAS_TRAIT(src, TRAIT_BRUTESANITY))
		adjustHealthLoss(amount, forced = forced)
	else
		adjustSanityLoss(damage_amt, forced)
	if(updating_health)
		updatehealth()
	return damage_amt

/mob/living/carbon/human/adjustBlackLoss(amount, updating_health = TRUE, forced = FALSE, white_healable = FALSE)
	var/damage_amt = amount
	if(sanity_lost && white_healable) // Heal sanity instead.
		damage_amt *= -1
	if(stat != DEAD)
		DamageEffect(amount, BLACK_DAMAGE)
	adjustHealthLoss(amount, forced = forced)
	if(!HAS_TRAIT(src, TRAIT_BRUTESANITY))
		adjustSanityLoss(damage_amt, forced = forced)
	return damage_amt

/mob/living/carbon/human/adjustPaleLoss(amount, updating_health = TRUE, forced = FALSE)
	if(stat != DEAD)
		DamageEffect(amount, PALE_DAMAGE)
	if(HAS_TRAIT(src, TRAIT_BRUTEPALE))
		return adjustHealthLoss(amount, forced = forced)
	var/damage_amt = maxHealth * (amount/100)
	return adjustHealthLoss(damage_amt, forced = forced)

/mob/living/carbon/human/adjustToxLoss(amount, updating_health = TRUE, forced = FALSE)
	if(stat != DEAD)
		DamageEffect(amount, TOX)
	if(amount < 0)
		if(physiology)
			amount = min(0, amount * physiology.healing_mod)
	. = ..()

/mob/living/carbon/human/adjustFireLoss(amount, updating_health = TRUE, forced = FALSE, required_status)
	if(stat != DEAD)
		DamageEffect(amount, FIRE)
	. = ..()

/mob/living/carbon/human/adjustOxyLoss(amount, updating_health = TRUE, forced = FALSE, required_status)
	if(stat != DEAD)
		DamageEffect(amount, OXY)
	. = ..()

/mob/living/carbon/human/heal_overall_damage(brute = 0, burn = 0, stamina = 0, required_status, updating_health = TRUE)
	if(physiology)
		brute  *= physiology.healing_mod
		burn *= physiology.healing_mod
	. = ..()

/mob/living/carbon/human/proc/adjustSanityLoss(amount, forced = FALSE)
	if((status_flags & GODMODE) || !attributes || stat == DEAD)
		return FALSE
	if(!forced && amount < 0 && HAS_TRAIT(src, TRAIT_SANITY_HEALING_BLOCKED))
		return FALSE
	if(amount > 0)
		playsound(loc, 'sound/effects/sanity_damage.ogg', min(amount, 50), TRUE, -1)
	else if(amount < 0)
		HealingEffect("sanity")
		if(physiology)
			amount = min(0, amount * physiology.healing_mod)
	sanityloss = clamp(sanityloss + amount, 0, maxSanity)
	if(HAS_TRAIT(src, TRAIT_SANITYIMMUNE))
		sanityloss = 0
	if(sanityhealth > maxSanity)
		sanityhealth = maxSanity
	sanityhealth = clamp((maxSanity - sanityloss), 0, maxSanity)
	if(sanity_lost && sanityhealth >= maxSanity)
		QDEL_NULL(ai_controller)
		sanity_lost = FALSE
		grab_ghost(force = TRUE)
		remove_status_effect(/datum/status_effect/panicked_type)
		visible_message(span_boldnotice("[src] comes back to [p_their(TRUE)] senses!"), \
						span_boldnotice("You are back to normal!"))
		SEND_GLOBAL_SIGNAL(COMSIG_GLOB_HUMAN_RESANE, src)
	else if(!sanity_lost && sanityhealth <= 0)
		sanity_lost = TRUE
		apply_status_effect(/datum/status_effect/panicked)
		var/highest_atr = PRUDENCE_ATTRIBUTE
		if(LAZYLEN(attributes))
			var/highest_level = -1
			for(var/i in shuffle(attributes))
				var/datum/attribute/atr = attributes[i]
				if(atr.get_level() > highest_level)
					highest_level = atr.get_level()
					highest_atr = atr.name
		SanityLossEffect(highest_atr)
	update_sanity_hud()
	med_hud_set_sanity()
	return amount

/mob/living/carbon/human/proc/restoreSanity(message = TRUE)
	sanityloss = 0
	sanityhealth = maxSanity
	QDEL_NULL(ai_controller)
	if(sanity_lost && message)
		visible_message(span_boldnotice("[src] comes back to [p_their(TRUE)] senses!"), \
						span_boldnotice("You are back to normal!"))
	sanity_lost = FALSE
	grab_ghost(force = TRUE)
	remove_status_effect(/datum/status_effect/panicked_type)


/mob/living/carbon/human/proc/SanityLossEffect(attribute)
	if((status_flags & GODMODE) || HAS_TRAIT(src, TRAIT_SANITYIMMUNE) || stat >= HARD_CRIT)
		return
	QDEL_NULL(ai_controller) // In case there was one already
	SEND_SIGNAL(src, COMSIG_HUMAN_INSANE, attribute)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_HUMAN_INSANE, src, attribute)
	playsound(loc, 'sound/effects/sanity_lost.ogg', 75, TRUE, -1)
	var/warning_text = "[src] shakes for a moment..."
	var/datum/status_effect/panicked_type/status_effect_type
	if(SSmaptype.maptype in SSmaptype.citymaps && attribute == JUSTICE_ATTRIBUTE)
		attribute = TEMPERANCE_ATTRIBUTE // Justice panics default to temerance panics on city, no containment cells.
	switch(attribute)
		if(FORTITUDE_ATTRIBUTE)
			ai_controller = /datum/ai_controller/insane/murder
			warning_text = "[src] screams for a moment, murderous intent shining in [p_their()] eyes."
			status_effect_type = /datum/status_effect/panicked_type/murder
		if(PRUDENCE_ATTRIBUTE)
			ai_controller = /datum/ai_controller/insane/suicide
			warning_text = "[src] stops moving entirely, [p_they()] lost all hope..."
			status_effect_type = /datum/status_effect/panicked_type/suicide
		if(TEMPERANCE_ATTRIBUTE)
			ai_controller = /datum/ai_controller/insane/wander
			warning_text = "[src] twitches for a moment, [p_their()] eyes looking for [SSmaptype.maptype in SSmaptype.citymaps ? "a way out" : "an exit"]."
			status_effect_type = /datum/status_effect/panicked_type/wander
		if(JUSTICE_ATTRIBUTE)
			ai_controller = /datum/ai_controller/insane/release
			warning_text = "[src] laughs for a moment, as [p_they()] start[p_s()] approaching nearby containment zones."
			status_effect_type = /datum/status_effect/panicked_type/release
	if(HAS_TRAIT(src, TRAIT_CLERK_PANIC))
		if(prob(50))
			ai_controller = /datum/ai_controller/insane/suicide
			warning_text = "[src] stops moving entirely, [p_they()] lost all hope..."
			status_effect_type = /datum/status_effect/panicked_type/suicide
		else
			ai_controller = /datum/ai_controller/insane/wander
			warning_text = "[src] twitches for a moment, [p_their()] eyes looking for [SSmaptype.maptype in SSmaptype.citymaps ? "a way out" : "an exit"]."
			status_effect_type = /datum/status_effect/panicked_type/wander
	apply_status_effect(status_effect_type)
	visible_message(span_bolddanger("[warning_text]"), \
					span_userdanger("You've been overwhelmed by what is going on in this place... There's no hope!"))
	var/turf/T = get_turf(src)
	if(mind)
		if(mind.name && mind.active && !istype(T.loc, /area/ctf))
			deadchat_broadcast(" has went insane(<i>[initial(status_effect_type.icon)]</i>) at <b>[get_area_name(T)]</b>.", "<b>[mind.name]</b>", follow_target = src, turf_target = T, message_type=DEADCHAT_DEATHRATTLE)
		mind.respawn_cooldown = world.time + CONFIG_GET(number/respawn_delay)
	ghostize(1)
	InitializeAIController()
	if(!HAS_TRAIT(src, TRAIT_CLERK_PANIC))
		SpreadPanic(FALSE)
	return TRUE
