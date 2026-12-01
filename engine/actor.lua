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

function bump_actor(actor, _x, _y, _tile)
	actor.initial_pixel_offset_x = 8 * _x
	actor.initial_pixel_offset_y = 8 * _y

	actor.animation = animation_bump
end