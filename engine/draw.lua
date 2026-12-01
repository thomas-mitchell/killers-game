function _draw()
	_drw()
end

function draw_game()
	cls()
	draw_map()

	--debug killer paths
	for i = 1, #killers do
		debug_draw_killer_path(killers[i])
	end

	for i = 1, #killers do
		draw_actor(killers[i])
	end

	draw_actor(player)

	--debug_show_occupied()

	--cpu use
	print("cpu: " .. stat(1) * 100 .. "%", 0, 8, 7)

	print(debug_message, 0, 0, 8)
end

function draw_map()
	local map_x = cam.x
	local map_y = cam.y
	local offset_x = -cam.pixel_offset_x
	local offset_y = -cam.pixel_offset_y

	if offset_x > 0 then
		map_x -= 1
		offset_x -= 8
	end

	if offset_y > 0 then
		map_y -= 1
		offset_y -= 8
	end

	map(map_x, map_y, offset_x, offset_y, 18, 18)
end

function draw_actor(actor)
	pos = get_tile_pixel_position(actor.x, actor.y)
	local p_x = pos[1] + actor.pixel_offset_x
	local p_y = pos[2] + actor.pixel_offset_y
	spr(actor.sprite, p_x, p_y, 1, 1, false)
end
