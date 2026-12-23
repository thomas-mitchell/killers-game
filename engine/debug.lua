
debug_max_cpu = 0
function debug_draw_cpu()
	local cpu = stat(1) * 100
	
	if t > 10 then
		debug_max_cpu = max(debug_max_cpu, cpu)
	end
	print("cpu: " .. cpu .. "%", 0, 8, 7)
	print("max: " .. debug_max_cpu .. "%", 0, 16, 7)
end

function debug_show_occupied()
	for i = cam.min_x, cam.min_x + map_width - 1 do
		for j = cam.min_y, cam.min_y + map_height - 1 do
			if grid[i][j].occupant then
				local coords = get_tile_pixel_position(i, j)
				circfill(coords[1] + 2, coords[2] + 2, 1, 12)
			end
		end
	end
end

function debug_draw_cell_line(x1, y1, x2, y2)
	local t1 = get_tile_pixel_position(x1, y1)
	local t2 = get_tile_pixel_position(x2, y2)

	line(t1[1] + 4, t1[2] + 4, t2[1] + 4, t2[2] + 4, 8)
end

function debug_draw_path(path)
	for i = 1, #path - 1 do
		local _cell1 = path[i]
		local _cell2 = path[i + 1]
		debug_draw_cell_line(_cell1.x, _cell1.y, _cell2.x, _cell2.y)
	end
end

function debug_draw_actor_path(_k)
	if _k.path then
		debug_draw_path(_k.path)
	end
end

function debug_draw_actor_state(_k)
	if _k.state then
		print(_k.state, 0, 24, 8)
	end
end