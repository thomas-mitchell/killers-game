function _draw()
	_drw()
end

function draw_game()
	cls()
	--draw_map()
	draw_map_los()

	--debug actor paths
	for i = 1, #actors do
		debug_draw_actor_path(actors[i])
		debug_draw_actor_state(actors[i])
	end

	for i = 1, #actors do
		-- todo sight distance check
		if has_los(player.x, player.y, actors[i].x, actors[i].y) then
			draw_actor(actors[i])
		end
	end

	draw_actor(player)

	--debug_show_occupied()

	debug_draw_cpu()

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

function draw_map_los()
	-- local los_range = 15

	-- for i=player.x - los_range, player.x + los_range do
	-- 	if is_valid_map_pos(i, player.y) then
	-- 		for j=player.y - los_range, player.y + los_range do
	-- 			if is_valid_map_pos(i, j) and grid[i][j].visible then
	-- 				local position = get_tile_pixel_position(i, j)
	-- 				spr(grid[i][j].tile, position[1], position[2], 1, 1)
	-- 			end
	-- 		end
	-- 	end
	-- end

	local cam_pos = get_camera_pixel_position()

	for i=1, #visible_tiles do
		local tile = visible_tiles[i]
		local _cam_x = cam_pos[1]
		local _cam_y = cam_pos[2]

		local _px = tile.x * 8 - _cam_x
		local _py = tile.y * 8 - _cam_y

		spr(tile.tile, _px, _py, 1, 1)
	end
end

function draw_actor(actor)
	local pos = get_tile_pixel_position(actor.x, actor.y)
	local p_x = pos[1] + actor.pixel_offset_x
	local p_y = pos[2] + actor.pixel_offset_y
	spr(actor.sprite, p_x, p_y, 1, 1, false)
end
