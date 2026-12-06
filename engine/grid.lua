function load_map(_m)
    local map_x, map_y = map_coords[_m][1], map_coords[_m][2]

    -- reset camera
    cam.min_x = map_x
    cam.min_y = map_y

    cam.max_x = cam.min_x + map_width - 16
    cam.max_y = cam.min_y + map_height - 16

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

            if mget(i, j) == player.sprite then
                -- found player
                player.x, player.y = i, j
                grid[i][j].occupant = player
                mset(i, j, 0) -- remove from map
            elseif mget(i, j) == 9 then
                -- found killer
                local killer = {
                    x = i,
                    y = j,
                    sprite = 9
                }
                killers[#killers + 1] = killer
                grid[i][j].occupant = killer
                mset(i, j, 0) -- remove from map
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

    animation_timer = 0
    reset_offsets()
    _upd = update_game
end

function get_cell_neighbours(cell)
    local _neighbours = {}
    for i = 1, 8 do
        local _x = cell.x + dirx[i]
        local _y = cell.y + diry[i]

        if is_valid_map_pos(_x, _y) then
            add(_neighbours, grid[_x][_y])
        end
    end

    return _neighbours
end

function is_valid_map_pos(_x, _y)
    if _x < cam.min_x or _x > cam.min_x + map_width - 1 then
        return false
    end
    if _y < cam.min_y or _y > cam.min_y + map_height - 1 then
        return false
    end

    return true
end

function reset_offsets()
    reset_actor_offsets(player)
    reset_actor_offsets(cam)

    for i = 1, #killers do
        reset_actor_offsets(killers[i])
    end
end

function reset_actor_offsets(actor)
    actor.pixel_offset_x = 0
    actor.pixel_offset_y = 0
    actor.initial_pixel_offset_x = 0
    actor.initial_pixel_offset_y = 0
    actor.animation = nil
end

function get_tile_pixel_position(_x, _y)
    local cam_pos = get_camera_pixel_position()
    local _px = _x * 8 - cam_pos[1]
    local _py = _y * 8 - cam_pos[2]

    return { _px, _py }
end
