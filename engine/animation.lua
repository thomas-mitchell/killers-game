function animation_walk(actor, animation_timer)
	actor.pixel_offset_x = lerp(actor.initial_pixel_offset_x, 0, animation_timer)
	actor.pixel_offset_y = lerp(actor.initial_pixel_offset_y, 0, animation_timer)
end

function animation_bump(actor, animation_timer)
	local _time = animation_timer

	if animation_timer > 0.5 then
		_time = 1 - animation_timer
	end

	actor.pixel_offset_x = actor.initial_pixel_offset_x * _time
	actor.pixel_offset_y = actor.initial_pixel_offset_y * _time
end