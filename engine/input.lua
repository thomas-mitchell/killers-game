function update_button_buffer()
    if button_buffer == -1 then
        for i = 0, 5 do
            if btnp(i) then
                button_buffer = i
                break
            end
        end
    end
end

function get_input()
    for i = 0, 5 do
        if btn(i) then
            return i
        end
    end
    return -1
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