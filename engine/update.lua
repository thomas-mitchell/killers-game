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

function process_input(_i)
	if _i < 4 then
		local _delta_x = dirx[_i + 1]
		local _delta_y = diry[_i + 1]

		local _new_x = player.x + _delta_x
		local _new_y = player.y + _delta_y
		local _player_moved = false

		if is_valid_map_pos(_new_x, _new_y) then
			local _tile = mget(_new_x, _new_y)
			if fget(_tile, 0) then
				--blocked
				bump_actor(player, _delta_x, _delta_y, _tile)
				_upd = update_player
			else
				--not blocked
				move_actor(player, _delta_x, _delta_y)
				_player_moved = true

				update_ai()

				_upd = update_player
			end
		end

		_new_x = cam.x + _delta_x
		_new_y = cam.y + _delta_y

		if _player_moved
				and is_valid_camera_pos(_new_x, _new_y)
				and is_camera_move_triggered(_delta_x, _delta_y) then
			move_camera(_delta_x, _delta_y)
			_upd = update_player
		end
	end
end

function update_player()
	update_button_buffer()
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