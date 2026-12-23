function has_los(x1, y1, x2, y2)
    local line = los_line(x1, y1, x2, y2)
    for i = 1, #line do
        local cell = line[i]
        if grid[cell.x][cell.y].opaque then
            return false
        end
    end
    return true
end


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
                    local ln = los_line(0, 0, dx, dy)
                    local anchor, first = 0, 1

                    -- find the furthest cell whose line is a
                    -- prefix of this one
                    for i = #ln, 1, -1 do
                        local key = ln[i].x * 64 + ln[i].y
                        if is_los_prefix(lines[key], ln) then
                            anchor, first = index[key], i + 1
                            break
                        end
                    end

                    -- kept flat for speed in calculate_tiles_los
                    local rest = {}
                    for i = first, #ln do
                        rest[#rest + 1] = ln[i].x
                        rest[#rest + 1] = ln[i].y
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

    -- o[5]: indices of the neighbours of each offset that
    -- face the viewer (horizontal, vertical, diagonal).
    -- they are never in a further ring, so their pass
    -- values are always set before the wall pass reads
    -- them. done after the loop, as a neighbour can be in
    -- the same ring but come later in it.
    for o in all(los_order) do
        local dx, dy, near = o[1], o[2], {}
        local sx, sy = sgn(dx), sgn(dy)
        if (dx == 0) sx = 0
        if (dy == 0) sy = 0
        for n in all({ { dx - sx, dy }, { dx, dy - sy }, { dx - sx, dy - sy } }) do
            local i = index[n[1] * 64 + n[2]]
            if i != index[dx * 64 + dy] and count(near, i) == 0 then
                add(near, i)
            end
        end
        o[5] = near
    end

    -- los_pass[k]: offset k is visible and does not
    -- block sight
    los_pass = { [0] = true }
end

-- cells strictly between x1,y1 and x2,y2 on the
-- bresenham line, as a list of points:
-- { {x=..,y=..}, {x=..,y=..}, ... }
-- each point is a new table, so avoid calling this in
-- tight per-frame loops.
function los_line(x1, y1, x2, y2)
    if x1 == x2 and y1 == y2 then return {} end

    local cells = {}
    local x, y = x1, y1
    local adx, ady = abs(x2 - x1), -abs(y2 - y1)
    local sx = x2 > x1 and 1 or -1
    local sy = y2 > y1 and 1 or -1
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
        if x == x2 and y == y2 then
            return cells
        end
        cells[#cells + 1] = { x = x, y = y }
    end
end

-- true if line a is the start of line b
function is_los_prefix(a, b)
    for i = 1, #a do
        if a[i].x != b[i].x or a[i].y != b[i].y then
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

    -- opaque cells in the box that the lines could not
    -- reach, for the wall pass below
    local dark = {}

    for k = 1, los_ring_end[rings] do
        local o = order[k]
        local tx, ty = x + o[1], y + o[2]
        local inbox = tx >= start_x and tx <= end_x
                and ty >= start_y and ty <= end_y
        local lit = false

        if inbox and pass[o[3]] then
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
            if inbox and grid[tx][ty].opaque then
                dark[#dark + 1] = k
            end
        end
    end

    -- wall pass: an opaque cell is visible if a neighbour
    -- facing the viewer is visible floor. this shows whole
    -- walls the player stands beside, while a bump in the
    -- wall still hides the floor (and so the wall) behind
    -- it. pass[] is left false, as walls block sight.
    for k in all(dark) do
        local o = order[k]
        for n in all(o[5]) do
            if pass[n] then
                visible[#visible + 1] = grid[x + o[1]][y + o[2]]
                break
            end
        end
    end

    return visible
end
