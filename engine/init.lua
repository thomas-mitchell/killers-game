function _init()
	_upd=update_game
	_drw=draw_game
	
	debug_message=""
	
	t=0
	animation_frame=0
	player={
		sprite=1,
		animation=nil
	}
	--killers={}
	--victims={}
	--actors={}
	cam={}
	grid={}
	--waypoints={}
	dirx={-1,1,0,0,1,1,-1,-1}
    diry={0,0,-1,1,-1,1,1,-1}
 
	map_width=32 --simplify to map_size?
	map_height=32

	los_range=15
	build_los_table(los_range)

	load_map(1)
	init_player(1)
	init_killer(1)

	visible_tiles = calculate_tiles_los(player.x, player.y)

	button_buffer=-1
end

function init_player(_i)
	local _char = character_props[_i]
	player.name = _char.name
	player.health = _char.health
	player.move_cost = _char.move_cost
	player.attack_cost = _char.attack_cost
	player.sprite = _char.sprite
	player.type = "player"
end

function init_killer(_i)
	local _k = killer_props[_i]
	for i=1,#actors do
		local a = actors[i]
		if a.type == "killer" then
			a.name = _k.name
			a.health = _k.health
			a.move_cost = _k.move_cost
			a.attack_cost = _k.attack_cost
			a.sprite = _k.sprite
			a.available_time = 0
			a.queued_actions = {}
			a.action_index = 0
			a.get_next_action = _k.get_next_action
            a.state = "init"
		end
	end
end

function load_map(_m)
    -- restore maps to default state
    reload(0x1000, 0x1000, 0x2000)

    local current_map = map_props[_m]
    local map_x, map_y = current_map.coords[1], current_map.coords[2]

    -- reset camera
    cam.min_x = map_x
    cam.min_y = map_y
    cam.max_x = cam.min_x + map_width - 16
    cam.max_y = cam.min_y + map_height - 16

    -- reset actors/waypoints
    actors = {}
    waypoints = {}

    -- populate grid
    player.x, player.y = 0, 0
    grid = {}
    for i = map_x, map_x + map_width - 1 do
        grid[i] = {}
        for j = map_y, map_y + map_height - 1 do
            grid[i][j] = {
                x = i,
                y = j
            }

            if mget(i, j) == player_sprite then
                -- found player
                player.x, player.y = i, j
                grid[i][j].occupant = player
                mset(i, j, current_map.fill_tile) -- remove from map
            elseif mget(i, j) == killer_sprite then
                -- found killer
                local killer = {
                    x = i,
                    y = j,
                    type = "killer"
                }
                actors[#actors + 1] = killer
                grid[i][j].occupant = killer
                mset(i, j, current_map.fill_tile) -- remove from map
            elseif mget(i, j) == victim_sprite then
                -- found victim
                local victim = {
                    x = i,
                    y = j,
                    type = "victim",
                    sprite = victim_sprite,
                    get_next_action = ai_do_nothing,
                    available_time = 0,
                    queued_actions = {}
                }
                actors[#actors + 1] = victim
                grid[i][j].occupant = victim
                mset(i, j, current_map.fill_tile) -- remove from map
			elseif mget(i, j) == waypoint_sprite then
				-- found waypoint
				local waypoint = {
					x = i,
					y = j
				}
				waypoints[#waypoints + 1] = waypoint
				mset(i, j, current_map.fill_tile) -- remove from map
            end

            grid[i][j].tile = mget(i, j)
            grid[i][j].opaque = fget(grid[i][j].tile, 1)    -- opaque == blocks los
        end
    end

    -- position camera
    cam.x = clamp(player.x - 8, cam.min_x, cam.max_x)
    cam.y = clamp(player.y - 8, cam.min_y, cam.max_y)

    -- populate neighbour cells
    for i = map_x, map_x + map_width - 1 do
        for j = map_y, map_y + map_height - 1 do
            grid[i][j].neighbours = get_cell_neighbours(grid[i][j])
        end
    end

    animation_frame = 0
    reset_offsets()
    _upd = update_game
end