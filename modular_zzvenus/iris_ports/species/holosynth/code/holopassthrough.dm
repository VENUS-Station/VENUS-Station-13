/datum/component/glass_passer/holosynth/phase_through_glass(mob/living/owner, atom/bumpee)
	var/mob/living/carbon/ascarbon = owner
	var/obj/structure/window/wumpee = bumpee
	var/modified_pass_time = pass_time

	//I want it to take longer if it's a fulltile
	if(wumpee.fulltile)
		modified_pass_time = 3 * pass_time
	else
		modified_pass_time = pass_time

	if(!do_after(owner, modified_pass_time, bumpee))
		return

	if(ascarbon.handcuffed || ascarbon.legcuffed)
		ascarbon.balloon_alert(ascarbon, "restrained!")
		return

	ADD_TRAIT(owner, TRAIT_PASSWINDOW, type)

	//Need this to happen post timer but pre move. Otherwise touching glass will instantly strip ppl
	owner.unequip_everything()

	//We need to do this twice if it's a full window bc otherwise they could reach behind them for their items
	var/dirToMove = get_dir(owner, bumpee)
	//VENUS ADDITION START - Fix directional windows movement when on the same tile as them
	if(!dirToMove && !wumpee.fulltile)
		dirToMove = wumpee.dir
	//VENUS ADDITION END
	try_move_adjacent(owner, dirToMove)
	if(wumpee.fulltile)
		try_move_adjacent(owner, dirToMove)

	REMOVE_TRAIT(owner, TRAIT_PASSWINDOW, type)

/// Make the window get wibbly filters without parent proc making them passable
/datum/component/glass_passer/holosynth/blomperize(obj/structure/structure)
	//VENUS REMOVAL START - Make sure everything gets distortion visual effect
	/*
	var/obj/structure/window/wumpee = structure
	if(!istype(wumpee) || !wumpee.fulltile) //need to check for this otherwise we runtime when passing over grills or not full tile windows
		return
	*/
	//VENUS REMOVAL END
	apply_wibbly_filters(structure)
	addtimer(CALLBACK(src, PROC_REF(unblomperize), structure), deform_glass)

/// Reset the window's wibbly
/datum/component/glass_passer/holosynth/unblomperize(obj/structure/structure)
	remove_wibbly_filters(structure, 0.5 SECONDS)
