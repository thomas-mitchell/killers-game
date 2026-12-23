function move_actor(actor, _delta_x, _delta_y)
	--safeguard, might want to
	--bump in this circumstance
	--if grid[actor.x+_delta_x][actor.y+_delta_y].occupant then
	--	return false
	--end

	grid[actor.x][actor.y].occupant = nil

	actor.x += _delta_x
	actor.initial_pixel_offset_x = 8 * -_delta_x
	actor.pixel_offset_x = actor.initial_pixel_offset_x

	actor.y += _delta_y
	actor.initial_pixel_offset_y = 8 * -_delta_y
	actor.pixel_offset_y = actor.initial_pixel_offset_y

	grid[actor.x][actor.y].occupant = actor
	actor.animation = animation_walk
end

--apply an action's logical
--result immediately (no pixel
--offsets, animate_killer
--replays it visually)
function commit_action(actor, _act)
	local _mx = _act.move_x or 0
	local _my = _act.move_y or 0

	if _mx != 0 or _my != 0 then
		grid[actor.x][actor.y].occupant = nil
		actor.x += _mx
		actor.y += _my
		grid[actor.x][actor.y].occupant = actor
	end

	if _act.name == "attack" and actor.target and actor.target.type == "victim" then
		local _v = actor.target
		_v.dead = true
		grid[_v.x][_v.y].occupant = nil
		actor.target = nil
		actor.state = "killed_victim"
	end

	-- TODO handle attacking player

	--non-movement effects (damage
	--etc) can go here, keyed on
	--_act.name
end

--action builders. each action
--carries:
-- move_x/y: logical displacement
--   applied by commit_action
-- offset_x/y: initial pixel
--   offset passed to animation

--walk into _cell (like move_actor)
function make_move_action(actor, _cell, _cost)
	local _dx = _cell.x - actor.x
	local _dy = _cell.y - actor.y
	return {
		name = "move",
		cost = _cost,
		cell = _cell,
		move_x = _dx,
		move_y = _dy,
		offset_x = -8 * _dx,
		offset_y = -8 * _dy,
		animation = animation_walk
	}
end

--bump toward _cell without
--moving (like bump_actor)
function make_bump_action(_name, actor, _cell, _cost)
	return {
		name = _name,
		cost = _cost,
		cell = _cell,
		move_x = 0,
		move_y = 0,
		offset_x = 8 * (_cell.x - actor.x),
		offset_y = 8 * (_cell.y - actor.y),
		animation = animation_bump
	}
end

function bump_actor(actor, _x, _y, _tile)
	actor.initial_pixel_offset_x = 8 * _x
	actor.initial_pixel_offset_y = 8 * _y

	actor.animation = animation_bump
end

function get_actors_by_type(type)
	local matches = {}
	for i=1, #actors do
		local actor = actors[i]
		if actor.type == type then
			add(matches, actor)
		end
	end

	return matches
end