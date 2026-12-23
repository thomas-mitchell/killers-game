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

    for i = 1, #actors do
        reset_actor_offsets(actors[i])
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

function get_tile_manhattan_dist(_x1, _y1, _x2, _y2)
    return abs(_x1 - _x2) + abs(_y1 - _y2)
end
