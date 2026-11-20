// Meltdown types
#define MELTDOWN_NORMAL 1
#define MELTDOWN_GRAY 2
#define MELTDOWN_GOLD 3
#define MELTDOWN_PURPLE 4
#define MELTDOWN_CYAN 5
#define MELTDOWN_BLACK 6

// TODO: Do something about it, idk
SUBSYSTEM_DEF(lobotomy_corp)
	name = "Lobotomy Corporation"
	flags = SS_KEEP_TIMING | SS_BACKGROUND | SS_NO_FIRE
	wait = 5 MINUTES

	var/list/all_abnormality_datums = list()

	// How many qliphoth_events were called so far
	var/qliphoth_state = 0
	// Current level of the qliphoth meter
	var/qliphoth_meter = 0
	// State at which it will cause qliphoth meltdowns/ordeal
	var/qliphoth_max = 4
	// How many abnormalities will be affected. Cannot be more than current amount of abnos
	var/qliphoth_meltdown_amount = 1
	// What abnormality threat levels are affected by meltdowns
	var/list/qliphoth_meltdown_affected = list(
		ZAYIN_LEVEL,
		TETH_LEVEL,
		HE_LEVEL,
		WAW_LEVEL,
		ALEPH_LEVEL
		)

	// Assoc list of ordeals by level
	var/list/all_ordeals = alist(
							1 = list(),
							2 = list(),
							3 = list(),
							4 = list(),
							5 = list(),
							6 = list(),
							7 = list(),
							8 = list(),
							9 = list()
							)
	// At what qliphoth_state next ordeal will happen
	var/next_ordeal_time = 1
	// What ordeal level is being rolled for
	var/next_ordeal_level = 1
	// Minimum time for each ordeal level to occur. If requirement is not met - normal meltdown will occur
	var/list/ordeal_timelock = list(10 MINUTES, 25 MINUTES, 45 MINUTES, 60 MINUTES, 0, 0, 0, 0, 0)
	// Datum of the chosen ordeal. It's stored so manager can know what's about to happen
	var/datum/ordeal/next_ordeal = null
	/// List of currently running ordeals
	var/list/current_ordeals = list()
	// Currently running core suppression
	var/datum/suppression/core_suppression = null
	// List of active core suppressions; Different from above, as there can only be one "main" core
	var/list/active_core_suppressions = list()
	// List of available core suppressions for manager to choose
	var/list/available_core_suppressions = list()
	// State of the core suppression
	var/core_suppression_state = 0
	// Work logs from all abnormalities
	var/list/work_logs = list()
	// Work logs, but from agent perspective. Used mainly for round-end report
	var/list/work_stats = list()
	// List of facility upgrade datums
	var/list/upgrades = list()

	// PE available to be spent
	var/available_box = 0
	// PE specifically for PE Quota
	var/goal_boxes = 0
	// Total PE generated
	var/total_generated = 0
	// Total PE spent
	var/total_spent = 0
	// The number we must reach
	var/box_goal = 0 // Initialized later
	// The number that determines how many PE boxes lead to a payout
	var/box_goal_pay_interval = 0
	// Boxes that lead to a payout
	var/box_payout = 0
	// Statistics that players can read
	var/last_filth_penalty
	var/last_pe_bonus
	var/last_payout
	// Where we reached our goal
	var/goal_reached = FALSE
	/// Multiplier to PE earned from working on abnormalities
	var/box_work_multiplier = 1
	/// Multiplier towards attribute points earned for working on melting abnormalities
	var/melt_work_multiplier = 1
	/// The multiplier to the amount of manager bullets
	var/bullet_multiplier = 1
	/// When TRUE - abnormalities can be possessed by ghosts
	var/enable_possession = FALSE
	/// Amount of abnormalities that agents achieved full understanding on
	var/understood_abnos = 0
	/// The amount of core suppression options that will be available
	var/max_core_options = 3
	/// Points used for facility upgrades
	var/lob_points = 2
	//Officers that exist
	var/list/active_officers = list()
	/// Stats for Officers after an ordeal is done
	var/ordeal_stats = 0

	/// If TRUE - will not count deaths for auto restart
	var/auto_restart_in_progress = FALSE
	/// The timer that goes down for when shits fucked
	var/restart_timer = null
	/// If the shuttle is coming or not
	var/shuttle = FALSE

/datum/controller/subsystem/lobotomy_corp/Initialize(timeofday)
	if(SSmaptype.maptype in SSmaptype.combatmaps) // sleep
		flags |= SS_NO_FIRE
		SSlobotomy_emergency.score_min = 0
		return ..()

	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(CheckForRestart))
	RegisterSignal(SSdcs, COMSIG_GLOB_MOVABLE_Z_CHANGED, PROC_REF(CheckForRestart))
	RegisterSignal(SSdcs, COMSIG_GLOB_HUMAN_INSANE, PROC_REF(CheckForRestart))
	RegisterSignal(SSdcs, COMSIG_GLOB_HUMAN_RESANE, PROC_REF(CheckForRestart))
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(CheckForRestart))
	RegisterSignal(SSdcs, COMSIG_GLOB_ORDEAL_START, PROC_REF(OrdealStartOrFinish))
	RegisterSignal(SSdcs, COMSIG_GLOB_ORDEAL_END, PROC_REF(OrdealStartOrFinish))
	addtimer(CALLBACK(src, PROC_REF(SetGoal)), 5 MINUTES)
	addtimer(CALLBACK(src, PROC_REF(InitializeOrdeals)), 60 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(PickPotentialSuppressions)), 60 SECONDS)
	for(var/F in subtypesof(/datum/facility_upgrade))
		upgrades += new F

	return ..()

/datum/controller/subsystem/lobotomy_corp/proc/SetGoal()
	var/player_mod = length(GLOB.player_list) * 0.2
	box_goal = clamp(floor(5000 * player_mod), 3000, 36000)
	box_goal_pay_interval = box_goal * 0.15
	box_payout = box_goal_pay_interval


/datum/controller/subsystem/lobotomy_corp/proc/InitializeOrdeals()
	// Build ordeals global list
	for(var/type in subtypesof(/datum/ordeal))
		var/datum/ordeal/O = new type()
		if(O.level < 1)
			qdel(O)
			continue
		all_ordeals[O.level] += O

	RollOrdeal()
	return TRUE

// Called when any normal midnight ends
/datum/controller/subsystem/lobotomy_corp/proc/PickPotentialSuppressions(announce = FALSE, extra_core = FALSE)
	if(istype(core_suppression))
		return
	var/obj/machinery/computer/abnormality_auxiliary/manager/aux_cons = locate() in GLOB.lobotomy_devices
	if(!aux_cons) // There's no consoles, for some reason
		message_admins("Tried to pick potential core suppressions, but there was no auxiliary consoles! Fix it!")
		return
	var/list/cores = subtypesof(/datum/suppression)
	// Remove cores that don't fit requirements
	for(var/core_type in cores)
		var/datum/suppression/C = core_type
		if(!extra_core && initial(C.after_midnight))
			cores -= core_type
			continue
		if(extra_core && !initial(C.after_midnight))
			cores -= core_type
			continue
		// Create to see if it meets requirements and becomes available
		C = new core_type()
		if(!C.available)
			cores -= core_type
		qdel(C)
	for(var/i = 1 to max_core_options)
		if(!LAZYLEN(cores))
			break
		var/core_type = pick(cores)
		available_core_suppressions += core_type
		cores -= core_type
	if(!LAZYLEN(available_core_suppressions))
		return
	// This solution is hacky and extra dirty I hate it
	if(extra_core)
		addtimer(CALLBACK(src, PROC_REF(WarnBeforeReset)), (4 MINUTES))
	if(announce)
		var/announce_text = "[extra_core ? "Extra" : "Sephirah"] Core Suppressions have been made available via auxiliary managerial consoles."
		var/announce_title = "[extra_core ? "Extra" : "Sephirah"] Core Suppression"
		priority_announce(announce_text, \
						announce_title, sound = 'sound/machines/dun_don_alert.ogg')
	for(var/obj/machinery/computer/abnormality_auxiliary/manager/A in GLOB.lobotomy_devices)
		A.audible_message("<span class='notice'>[extra_core ? "Extra " : ""]Core Suppressions are now available!</span>")
		playsound(get_turf(A), 'sound/machines/dun_don_alert.ogg', 50, TRUE)
		A.updateUsrDialog()

/datum/controller/subsystem/lobotomy_corp/proc/WarnBeforeReset()
	for(var/obj/machinery/computer/abnormality_auxiliary/manager/A in GLOB.lobotomy_devices)
		A.audible_message("<span class='userdanger'>Core Suppression options will be disabled if you don't pick one in a minute!</span>")
		playsound(get_turf(A), 'sound/machines/dun_don_alert.ogg', 100, TRUE, 14)
	addtimer(CALLBACK(src, PROC_REF(ResetPotentialSuppressions), TRUE), (1 MINUTES))

/datum/controller/subsystem/lobotomy_corp/proc/ResetPotentialSuppressions(announce = FALSE)
	if(istype(core_suppression) || !LAZYLEN(available_core_suppressions))
		return
	for(var/obj/machinery/computer/abnormality_auxiliary/manager/A in GLOB.lobotomy_devices)
		A.audible_message("<span class='userdanger'>Core Suppression options have been disabled for this shift!</span>")
		playsound(get_turf(A), 'sound/machines/dun_don_alert.ogg', 100, TRUE, 14)
		A.selected_core_type = null
		A.updateUsrDialog()
	available_core_suppressions = list()
	if(announce)
		priority_announce("Core Suppression hasn't been chosen in 5 minutes window and have been disabled for this shift.", \
						"Core Suppression", sound = 'sound/machines/dun_don_alert.ogg')

/datum/controller/subsystem/lobotomy_corp/proc/NewAbnormality(datum/abnormality/new_abno)
	if(!istype(new_abno))
		return FALSE
	all_abnormality_datums += new_abno
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_ABNORMALITY_SPAWN, new_abno)
	return TRUE

/datum/controller/subsystem/lobotomy_corp/proc/WorkComplete(amount = 0, qliphoth_change = TRUE)
	if(qliphoth_change)
		QliphothUpdate()
	AdjustAvailableBoxes(amount)

/datum/controller/subsystem/lobotomy_corp/proc/AdjustAvailableBoxes(amount)
	available_box = max((available_box + amount), 0)
	if(amount > 0)
		total_generated += amount
	else
		total_spent -= amount
	CheckGoal()

/datum/controller/subsystem/lobotomy_corp/proc/AdjustGoalBoxes(amount)
	if(goal_reached)
		AdjustAvailableBoxes(amount)
		return
	goal_boxes = max(goal_boxes + amount, 0)
	if(amount > 0)
		total_generated += amount
	else
		total_spent -= amount
	CheckGoal()

/datum/controller/subsystem/lobotomy_corp/proc/CheckGoal()
	if(box_goal == 0)
		return
	if(available_box + goal_boxes >= box_payout)
		var/payment_amt = CalculatePayroll()
		var/list/typecache_bank = typecacheof(list(/datum/bank_account/department, /datum/bank_account/remote))//similar loop to the market report
		for(var/i in SSeconomy.bank_accounts_by_id)
			var/datum/bank_account/current_acc = SSeconomy.bank_accounts_by_id[i]
			if(typecache_bank[current_acc.type])
				continue
			var/datum/bank_account/B = SSeconomy.bank_accounts_by_id["[i]"]
			if(B)
				B.adjust_money(payment_amt)
		for(var/mob/living/carbon/human/H in GLOB.player_list)
			to_chat(H, span_nicegreen("Payroll has been processed. This is an alpha feature. Click <a href='byond://?src=[REF(src)];payroll_details=1'>here</a> for details."))
			to_chat(H, span_notice("[payment_amt] ahn has been deposited into your account."))
			H.playsound_local(H, 'sound/weapons/ego/executive_reload.ogg', 100, FALSE)
		box_goal_pay_interval = floor(box_goal_pay_interval * 1.05) // Gradually gets higher
		box_payout += box_goal_pay_interval
		return
	if(goal_reached)
		return
	if(available_box + goal_boxes >= box_goal)
		AddLobPoints(4, "Quota Reward")
		available_box -= box_goal - goal_boxes // Leftover is drained
		goal_reached = TRUE
		priority_announce("The energy production goal has been reached. Have a bonus.", "Energy Production", sound='sound/weapons/ego/executive_reload.ogg')
		var/payment_amt = floor(goal_boxes * 0.5) //this is awarded to every player
		var/list/typecache_bank = typecacheof(list(/datum/bank_account/department, /datum/bank_account/remote))//similar loop to the market report
		for(var/i in SSeconomy.bank_accounts_by_id)
			var/datum/bank_account/current_acc = SSeconomy.bank_accounts_by_id[i]
			if(typecache_bank[current_acc.type])
				continue
			var/datum/bank_account/B = SSeconomy.bank_accounts_by_id["[i]"]
			if(B)
				B.adjust_money(payment_amt)
		for(var/mob/living/carbon/human/H in GLOB.player_list)
			to_chat(H, span_notice("[payment_amt] ahn has been deposited into your account."))
		// Add score to our agents for reaching the goal.
		for(var/mob/M in GLOB.player_list)
			if(!M.ckey || !M.client)
				continue
			SSpersistence.agent_rep_change[M.ckey] += 3
	return

/datum/controller/subsystem/lobotomy_corp/Topic(href, href_list)
	. = ..()
	if(href_list["payroll_details"])
		var/display_text = "<span class='notice'><b>Payroll has been processed using the following statistics:</b></span>"
		display_text += "\n <span class='nicegreen'>Base Pay: 100</span>" // TODO - maybe a paycheck upgrade or something?
		if(last_filth_penalty > 0)
			display_text += "\n <span class='nicegreen'>Cleanliness bonus: [last_filth_penalty]</span>"
		else
			display_text += "\n <span class='span_red'>Filth penalty: [last_filth_penalty]</span>"
		display_text += "\n <span class='nicegreen'>Progress bonus: [last_pe_bonus]</span>"
		display_text += "\n <span class='nicegreen'>Total: [last_payout]</span>"
		to_chat(usr, display_text)

/datum/controller/subsystem/lobotomy_corp/proc/CalculatePayroll()
	var/net_station_beauty = 0
	for(var/area/F in GLOB.the_station_areas)
		if(F.z != SSmapping.station_start) // The manager's office can be a pigsty, I guess.
			continue
		net_station_beauty = (net_station_beauty + (F.totalbeauty - F.beauty_roundstart))
	var/filth_penalty = clamp(-50, 0, net_station_beauty * 0.01) // Only goes negative
	if(filth_penalty == 0)
		filth_penalty = 50 // cleanliness bonus
	var/pe_bonus = floor(box_payout * 0.01)
	var/payment_amt = 100 + filth_penalty + pe_bonus //this is awarded to every player
	last_filth_penalty = filth_penalty
	last_pe_bonus = pe_bonus
	last_payout = payment_amt
	return payment_amt

/datum/controller/subsystem/lobotomy_corp/proc/QliphothUpdate(amount = 1)
	qliphoth_meter += amount
	if(qliphoth_meter >= qliphoth_max)
		QliphothEvent()

/datum/controller/subsystem/lobotomy_corp/proc/QliphothEvent()
	// Update list of abnormalities that can be affected by meltdown
	if((ZAYIN_LEVEL in qliphoth_meltdown_affected) && ROUNDTIME >= 30 MINUTES)
		qliphoth_meltdown_affected -= ZAYIN_LEVEL
	if((TETH_LEVEL in qliphoth_meltdown_affected) && ROUNDTIME >= 60 MINUTES)
		qliphoth_meltdown_affected -= TETH_LEVEL
	qliphoth_meter = 0
	var/abno_amount = length(all_abnormality_datums)
	var/player_count = AvailableAgentCount()
	qliphoth_max = round((player_count > 1 ? 4 : 3) + floor(player_count * 1.25) + GLOB.Sephirahordealspeed + GetFacilityUpgradeValue(UPGRADE_MELTDOWN_INCREASE)) // Some extra help on non solo rounds
	qliphoth_state += 1
	for(var/datum/abnormality/A in all_abnormality_datums)
		if(istype(A.current))
			A.emergency_breach = TRUE
			A.current.OnQliphothEvent()
	var/ran_ordeal = FALSE
	if(qliphoth_state + 1 >= next_ordeal_time) // If ordeal is supposed to happen on the meltdown after that one
		if(istype(next_ordeal) && ordeal_timelock[next_ordeal.level] > ROUNDTIME) // And it's on timelock
			next_ordeal_time += 1 // So it does not appear on the ordeal monitors until timelock is off
	if(qliphoth_state >= next_ordeal_time)
		if(OrdealEvent())
			ran_ordeal = TRUE
	for(var/obj/structure/sign/ordealmonitor/O in GLOB.lobotomy_devices)
		O.update_icon()
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_MELTDOWN_START, ran_ordeal)
	if(ran_ordeal)
		return
	InitiateMeltdown(qliphoth_meltdown_amount, FALSE)
	// Less agents will decrease meltdown count, but more - increase it
	var/agent_mod = 0.4 + (player_count * 0.1)
	qliphoth_meltdown_amount = clamp(round(abno_amount * CONFIG_GET(number/qliphoth_meltdown_percent) * agent_mod), 1, abno_amount * 0.5)

/datum/controller/subsystem/lobotomy_corp/proc/InitiateMeltdown(meltdown_amount = 1, forced = TRUE, type = MELTDOWN_NORMAL, min_time = 60, max_time = 90, alert_text = "Qliphoth meltdown occured in containment zones of the following abnormalities:", alert_sound = 'sound/effects/meltdownAlert.ogg')
	// Honestly, I wish I could do it another way, but oh well
	var/datum/suppression/command/C = GetCoreSuppression(/datum/suppression/command)
	if(istype(C))
		// All abno levels melt
		forced = TRUE
		meltdown_amount += C.meltdown_count_increase
		min_time = round(min_time * C.meltdown_time_multiplier)
		max_time = round(max_time * C.meltdown_time_multiplier)
	var/list/computer_list = list()
	var/list/meltdown_occured = list()
	for(var/obj/machinery/computer/abnormality/cmp in shuffle(GLOB.lobotomy_devices))
		if(!cmp.can_meltdown)
			continue
		if(cmp.meltdown || cmp.datum_reference.working)
			continue
		if(!cmp.datum_reference || !cmp.datum_reference.current)
			continue
		if(!cmp.datum_reference.current.IsContained()) // Does what the old check did, but allows it to be redefined by abnormalities that do so.
			continue
		if(!(cmp.datum_reference.threat_level in qliphoth_meltdown_affected) && !forced)
			continue
		computer_list += cmp
	for(var/i = 1 to meltdown_amount + GLOB.Sephirahmeltmodifier)
		if(!LAZYLEN(computer_list))
			break
		var/obj/machinery/computer/abnormality/computer = pick(computer_list)
		computer_list -= computer
		computer.start_meltdown(type, min_time, max_time)
		meltdown_occured += computer
	if(LAZYLEN(meltdown_occured))
		var/text_info = ""
		for(var/y = 1 to length(meltdown_occured))
			var/obj/machinery/computer/abnormality/computer = meltdown_occured[y]
			text_info += computer.datum_reference.name
			if(y != length(meltdown_occured))
				text_info += ", "
		text_info += "."
		// Announce next ordeal
		if(next_ordeal && (qliphoth_state + 1 >= next_ordeal_time))
			text_info += "\n\n[next_ordeal.name] will trigger on the next meltdown."
		priority_announce("[alert_text] [text_info]", "Qliphoth Meltdown", sound=alert_sound)
		return meltdown_occured

/datum/controller/subsystem/lobotomy_corp/proc/RollOrdeal()
	if(!islist(all_ordeals[next_ordeal_level]) || !LAZYLEN(all_ordeals[next_ordeal_level]))
		return FALSE
	var/list/available_ordeals = list()
	for(var/datum/ordeal/O in all_ordeals[next_ordeal_level])
		if(O.AbleToRun())
			available_ordeals += O
	if(!LAZYLEN(available_ordeals))
		return FALSE
	next_ordeal = pick(available_ordeals)
	all_ordeals[next_ordeal_level] -= next_ordeal
	next_ordeal_time = max(3, qliphoth_state + next_ordeal.delay)
	next_ordeal_level += 1 // Increase difficulty!
	for(var/obj/structure/sign/ordealmonitor/O in GLOB.lobotomy_devices)
		O.update_icon()
	message_admins("Next ordeal to occur will be [next_ordeal.name].")
	return TRUE

/datum/controller/subsystem/lobotomy_corp/proc/OrdealEvent()
	if(!next_ordeal)
		return FALSE
	if(ordeal_timelock[next_ordeal.level] > ROUNDTIME)
		return FALSE // Time lock
	next_ordeal.Run()
	next_ordeal = null
	RollOrdeal()
	return TRUE // Very sloppy, but will do for now

/// Adds LOB points and notifies players via aux consoles
/datum/controller/subsystem/lobotomy_corp/proc/AddLobPoints(amount = 1, message = "UNKNOWN")
	lob_points += amount
	for(var/obj/machinery/computer/abnormality_auxiliary/manager/A in GLOB.lobotomy_devices)
		A.audible_message("<span class='notice'>[round(amount, 0.001)] LOB point[amount > 1 ? "s" : ""] deposited! Reason: [message].</span>")
		playsound(get_turf(A), 'sound/machines/twobeep_high.ogg', 20, TRUE)
		A.updateUsrDialog()

/// Checks if all agents are dead with ordeals running. Used for procs below.
/datum/controller/subsystem/lobotomy_corp/proc/OrdealDeathCheck()
	if(!LAZYLEN(current_ordeals))
		return FALSE
	if(!DeathCheck())
		return FALSE
	return TRUE

/// Checks only for if every agent/ERT is either dead, absent, or insane
/datum/controller/subsystem/lobotomy_corp/proc/DeathCheck()
	if(SSmaptype.maptype == "skeld")
		return FALSE
	if(CONFIG_GET(number/can_game_over) <= 0)
		return FALSE
	var/agent_count = CheckForFighters()
	if(agent_count > 0)
		return FALSE
	return TRUE

/datum/controller/subsystem/lobotomy_corp/proc/MinCheck()
	if(SSlobotomy_emergency.score_min < SSlobotomy_emergency.trumpet_2/2)
		return FALSE
	return TRUE

/datum/controller/subsystem/lobotomy_corp/proc/MinDeathCheck()
	if(!DeathCheck())
		return FALSE
	if(!MinCheck())
		return FALSE
	return TRUE

/datum/controller/subsystem/lobotomy_corp/proc/CheckForRestart(datum/source, mob/living/L)
	SIGNAL_HANDLER
	if(CONFIG_GET(number/can_game_over) <= 0)
		return FALSE
	if(!(SSmaptype.maptype in list("standard", "skeld", "fishing", "wonderlabs")))
		return FALSE
	if(!ishuman(L))
		return FALSE
	DoRestartCheck()

/datum/controller/subsystem/lobotomy_corp/proc/DoRestartCheck()
	if(shuttle)
		if(auto_restart_in_progress)
			deltimer(restart_timer)
			auto_restart_in_progress = FALSE
			to_chat(world, span_nicegreen("<b>The shuttle has been called, the site burial sequence has been suspended!</b>"))
		return FALSE
	if(auto_restart_in_progress)
		if(!DeathCheck())
			deltimer(restart_timer)
			auto_restart_in_progress = FALSE
			to_chat(world, span_nicegreen("<b>An agent has either joined or had came back to their senses, the site burial sequence has been suspended!</b>"))
			return FALSE
		if(!MinCheck() && !LAZYLEN(current_ordeals))
			deltimer(restart_timer)
			auto_restart_in_progress = FALSE
			to_chat(world, span_nicegreen("<b>Most of the breaching abnormalities have been suppressed, the site burial sequence has been suspended!</b>"))
			return FALSE
		return FALSE
	if((OrdealDeathCheck() || MinDeathCheck()) && !auto_restart_in_progress)
		DeathAutoRestart()
	return TRUE

/datum/controller/subsystem/lobotomy_corp/proc/OrdealStartOrFinish(datum/source, mob/living/L)
	SIGNAL_HANDLER
	if(auto_restart_in_progress)
		if(MinDeathCheck())
			return TRUE
		if(!OrdealDeathCheck())
			deltimer(restart_timer)
			auto_restart_in_progress = FALSE
			to_chat(world, span_nicegreen("<b>The current ordeal has ended, the site burial sequence has been suspended</b>"))
		return FALSE
	if((OrdealDeathCheck()) && !auto_restart_in_progress)
		DeathAutoRestart()
	return TRUE

/// Restarts the round when time reaches 0
/datum/controller/subsystem/lobotomy_corp/proc/DeathAutoRestart(time = 120 SECONDS)
	auto_restart_in_progress = TRUE
	if(time <= 0)
		message_admins("The round is ending because all agents are dead while one or more threats are unresolved!")
		to_chat(world, span_danger("<b>The site burial sequence has been initiated due to one or more threats being unresolved while most if not all agents are dead!</b>"))
		SSticker.force_ending = TRUE
		return TRUE
	var/dialog = "All agents are dead or in a panic! If the ordeal is left unresolved"
	if(MinCheck())
		dialog = "All agents are dead or in a panic! If the current situation is left unresolved"
	to_chat(world, span_danger("<b>[dialog], the site burial sequence will begin in <u>[round(time/10)] seconds!</u></b>"))
	restart_timer = addtimer(CALLBACK(src, PROC_REF(DeathAutoRestart), max(0, time - 30 SECONDS)), 30 SECONDS, TIMER_STOPPABLE)
	return TRUE

/datum/controller/subsystem/lobotomy_corp/proc/CheckRepairState()
	var/repaired_machines = GLOB.lobotomy_repairs
	var/total_machines = GLOB.lobotomy_damages
	var/facility_full_percentage = 100 * (repaired_machines / total_machines)

	if(((next_ordeal_level - 1) * 20) < facility_full_percentage)
		OrdealEvent()

	return facility_full_percentage
