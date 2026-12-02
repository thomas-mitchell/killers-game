function calculate_tiles_los(x, y)
    local los_range = 15
    local visible = {}

	for i=player.x - los_range, player.x + los_range do
		if is_valid_map_pos(i, player.y) then
			for j=player.y - los_range, player.y + los_range do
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

function bresenham_has_los(x1,y1,x2,y2)
    local dx=abs(x2-x1)
    local dy=-abs(y2-y1)
    local sx=x1<x2 and 1 or -1
    local sy=y1<y2 and 1 or -1
    local err=dx+dy

    while true do
        if x1==x2 and y1==y2 then
            return true
        end

        local e2=2*err

        if e2>=dy then
            err+=dy
            x1+=sx
        end

        if e2<=dx then
            err+=dx
            y1+=sy
        end

        if x1==x2 and y1==y2 then
            return true
        end

        if blocks_los(x1,y1) then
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