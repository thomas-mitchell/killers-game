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
		local _action_cost = 0

		if is_valid_map_pos(_new_x, _new_y) then
			local _tile = mget(_new_x, _new_y)
			local _occupant = grid[_new_x][_new_y].occupant
			if _occupant then
				if _occupant.type == "killer" then
					--handle killer collision
					bump_actor(player, _delta_x, _delta_y, _tile)
					_action_cost = player.attack_cost
					sfx(player_attack_sound)
					_upd = update_world
				end
			elseif fget(_tile, 0) then
				--blocked
				bump_actor(player, _delta_x, _delta_y, _tile)
				_upd = update_world
			else
				--not blocked
				move_actor(player, _delta_x, _delta_y)
				_action_cost = player.move_cost
				sfx(player_walk_sound)
				_player_moved = true

				_upd = update_world
			end
		end

		if _action_cost > 0 then
			update_ai(_action_cost)
		end

		local _new_cam_x = cam.x + _delta_x
		local _new_cam_y = cam.y + _delta_y

		if _player_moved then
			los_dirty = true

			if is_valid_camera_pos(_new_cam_x, _new_cam_y)
					and is_camera_move_triggered(_delta_x, _delta_y) then
				move_camera(_delta_x, _delta_y)
				_upd = update_world
			end
		end
	end
end

function update_world()
	update_button_buffer()

	--update los one frame after pathfinding calculations
	if los_dirty then
		visible_tiles = calculate_tiles_los(player.x, player.y)
		los_dirty = false
	end

	-- animation_timer = min(animation_timer + 0.125, 1)
	animation_frame += 1
	animation_timer = animation_frame / animation_frames
	animation_timer = min(animation_timer, 1)

	if cam.animation then
		cam.animation(cam, animation_timer)
	end

	if player.animation then
		player.animation(player, animation_timer)
	end

	for i = 1, #actors do
		animate_actor(actors[i], animation_timer)
	end

	if animation_frame == animation_frames then
		animation_frame = 0
		for i = 1, #actors do
			actors[i].queued_actions = {}
			actors[i].action_index = 0
		end
		reset_offsets()
		_upd = update_game
		update_game()
	end
end

function update_ai(_time)
	--killers
	for i = 1, #actors do
		local _k = actors[i]
		_k.available_time += _time

		while true do
			local _act = _k.get_next_action(_k)

			if _act.cost == 0 then
				--waiting: don't bank time
				--while blocked/adjacent
				_k.available_time = 0
				break
			end

			if _act.cost > _k.available_time then
				--keep remainder for next turn
				break
			end

			commit_action(_k, _act)
			add(_k.queued_actions, _act)
			_k.available_time -= _act.cost
		end

		--set starting offset now so
		--there's no pop before the
		--first update_world frame
		animate_actor(_k, 0)
	end

	-- remove killed victims
	for i = #actors, 1, -1 do
		if actors[i].dead then deli(actors, i) end
	end
end

--replay queued actions, each
--getting an equal slice of the
--animation window. logical pos
--is already the final cell.
function animate_actor(_k, _timer)
	local _q = _k.queued_actions
	local _n = #_q
	if _n == 0 then
		return
	end

	local _progress = _timer * _n
	local _idx = min(_n, flr(_progress) + 1)
	local _p = _progress - (_idx - 1)

	--offset from actions still
	--to come after this one
	local _ox, _oy = 0, 0
	--(only real displacement counts)
	for j = _idx + 1, _n do
		_ox -= (_q[j].move_x or 0) * 8
		_oy -= (_q[j].move_y or 0) * 8
	end

	local _a = _q[_idx]

	--play sound once as each
	--action's slice begins
	if _idx != _k.action_index then
		_k.action_index = _idx
		if _a.sound then
			sfx(_a.sound)
		end
	end

	_k.initial_pixel_offset_x = _a.offset_x or 0
	_k.initial_pixel_offset_y = _a.offset_y or 0

	if _a.animation then
		_a.animation(_k, _p)
	else
		_k.pixel_offset_x = 0
		_k.pixel_offset_y = 0
	end

	_k.pixel_offset_x += _ox
	_k.pixel_offset_y += _oy
end
