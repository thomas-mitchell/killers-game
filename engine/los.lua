-- line of sight, using a table precomputed once at init.
--
-- a tile is visible if every cell strictly between the
-- viewer and the tile (on its bresenham line) is clear.
-- many lines share a prefix with a shorter line, so for
-- each offset we store an "anchor": the furthest cell on
-- its line whose own line is an exact prefix of it. at
-- runtime the anchor's result is reused and only the
-- remaining cells are checked. results are identical to
-- tracing every line in full.
--
-- los_order[k] = { dx, dy, anchor index, rest }
--   rest: flat list {x1,y1,x2,y2,...} of cells still to
--   check after the anchor. offsets are stored ring by
--   ring, so an anchor is always processed before the
--   offsets that use it. index 0 is the viewer's cell.
--
-- los_ring_end[d] = index of the last offset in ring d,
-- so a search can stop at the furthest ring it needs.
function build_los_table(r)
    los_order = {}
    los_ring_end = { [0] = 0 }
    local index = { [0] = 0 }
    local lines = { [0] = {} }

    for d = 1, r do
        for dx = -d, d do
            for dy = -d, d do
                if max(abs(dx), abs(dy)) == d then
                    local ln = los_line(dx, dy)
                    local anchor, first = 0, 1

                    -- find the furthest cell whose line is a
                    -- prefix of this one
                    for i = #ln - 1, 1, -2 do
                        local key = ln[i] * 64 + ln[i + 1]
                        if is_los_prefix(lines[key], ln) then
                            anchor, first = index[key], i + 2
                            break
                        end
                    end

                    local rest = {}
                    for i = first, #ln do
                        rest[#rest + 1] = ln[i]
                    end

                    los_order[#los_order + 1] = { dx, dy, anchor, rest }

                    local key = dx * 64 + dy
                    index[key] = #los_order
                    lines[key] = ln
                end
            end
        end

        los_ring_end[d] = #los_order
    end

    -- los_pass[k]: offset k is visible and does not
    -- block sight
    los_pass = { [0] = true }
end

-- cells strictly between 0,0 and dx,dy on the bresenham
-- line, as a flat list {x1,y1,x2,y2,...}
function los_line(dx, dy)
    local cells = {}
    local x, y = 0, 0
    local adx, ady = abs(dx), -abs(dy)
    local sx = dx > 0 and 1 or -1
    local sy = dy > 0 and 1 or -1
    local err = adx + ady

    while true do
        local e2 = 2 * err
        if e2 >= ady then
            err += ady
            x += sx
        end
        if e2 <= adx then
            err += adx
            y += sy
        end
        if x == dx and y == dy then
            return cells
        end
        cells[#cells + 1] = x
        cells[#cells + 1] = y
    end
end

-- true if line a is the start of line b
function is_los_prefix(a, b)
    for i = 1, #a do
        if a[i] != b[i] then
            return false
        end
    end
    return true
end

function calculate_tiles_los(x, y)
    local start_x = max(x - los_range, max(cam.x - 1, cam.min_x))
    local end_x = min(x + los_range, min(cam.x + 16, cam.min_x + map_width - 1))
    local start_y = max(y - los_range, max(cam.y - 1, cam.min_y))
    local end_y = min(y + los_range, min(cam.y + 16, cam.min_y + map_height - 1))

    local pass, order = los_pass, los_order
    local visible = { grid[x][y] }

    -- furthest ring that still reaches into the box
    -- (never more than los_range, as the box is clamped)
    local rings = max(max(x - start_x, end_x - x), max(y - start_y, end_y - y))

    for k = 1, los_ring_end[rings] do
        local o = order[k]
        local tx, ty = x + o[1], y + o[2]
        local lit = false

        if tx >= start_x and tx <= end_x
                and ty >= start_y and ty <= end_y
                and pass[o[3]] then
            lit = true
            local rest = o[4]
            for i = 1, #rest, 2 do
                if grid[x + rest[i]][y + rest[i + 1]].opaque then
                    lit = false
                    break
                end
            end
        end

        if lit then
            local cell = grid[tx][ty]
            visible[#visible + 1] = cell
            pass[k] = not cell.opaque
        else
            pass[k] = false
        end
    end

    return visible
end
