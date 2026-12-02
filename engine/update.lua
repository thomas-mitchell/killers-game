function _update60()
	t+=1
	_upd()
end

function update_game()
	local input = button_buffer
	button_buffer = -1

	if input == -1 then
		input = get_input()
	end

	if input != -1 then
		process_input(input)
	end
end

function update_player()
	update_button_buffer()

	--update los one frame after pathfinding calculations
	if los_dirty then
		visible_tiles = calculate_tiles_los(player.x, player.y)
		los_dirty = false
	end

	animation_timer = min(animation_timer + 0.125, 1)

	if cam.animation then
		cam.animation(cam, animation_timer)
	end

	if player.animation then
		player.animation(player, animation_timer)
	end

	for i = 1, #killers do
		local _k = killers[i]
		if _k.animation then
			_k.animation(_k, animation_timer)
		end
	end

	if animation_timer == 1 then
		animation_timer = 0
		reset_offsets()
		_upd = update_game
		update_game()
	end
end

function update_ai()
	--killers
	for i = 1, #killers do
		local _k = killers[i]
		_k.path = find_path(_k.x, _k.y, player.x, player.y)

		if _k.path and #_k.path > 2 then
			local _dest = _k.path[2]
			local _deltas = get_deltas(_k.x, _k.y, _dest.x, _dest.y)
			move_actor(_k, _deltas[1], _deltas[2])

			--remove previous cell from
			--path (for pathing debug vis)
			del(_k.path, _k.path[1])
		end
	end
end
