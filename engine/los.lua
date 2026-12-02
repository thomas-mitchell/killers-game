function calculate_tiles_los(x, y)
    local los_range = 15
    local visible = {}

    local start_x = max(player.x - los_range, max(cam.x - 1, cam.min_x))
    local end_x = min(player.x + los_range, min(cam.x + 16, cam.min_x + map_width - 1))
    local start_y = max(player.y - los_range, max(cam.y - 1, cam.min_y))
    local end_y = min(player.y + los_range, min(cam.y + 16, cam.min_y + map_height - 1))

    for i = start_x, end_x do
        if is_valid_map_pos(i, player.y) then
            for j = start_y, end_y do
                if is_valid_map_pos(i, j) then
                    if bresenham_has_los(player.x, player.y, i, j) then
                        grid[i][j].visible = true
                        add(visible, grid[i][j])
                    else
                        grid[i][j].visible = false
                    end
                end
            end
        end
    end

    return visible
end

function bresenham_has_los(x1, y1, x2, y2)
    local dx = abs(x2 - x1)
    local dy = -abs(y2 - y1)
    local sx = x1 < x2 and 1 or -1
    local sy = y1 < y2 and 1 or -1
    local err = dx + dy

    while true do
        if x1 == x2 and y1 == y2 then
            return true
        end

        local e2 = 2 * err

        if e2 >= dy then
            err += dy
            x1 += sx
        end

        if e2 <= dx then
            err += dx
            y1 += sy
        end

        if x1 == x2 and y1 == y2 then
            return true
        end

        if blocks_los(x1, y1) then
            return false
        end
    end
end

function blocks_los(x, y)
    if fget(grid[x][y].tile, 1) then
        return true
    end

    return false
end