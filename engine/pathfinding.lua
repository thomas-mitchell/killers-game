function find_path(start_x,start_y,end_x,end_y)
	goal_x=end_x
	goal_y=end_y
	
	--a-star implementation
	local _open={}
	local _open_lookup={}
	local _closed={}
	
	local _start=grid[start_x][start_y]
	_start.g_score=0
	_start.h_score=h_cost(start_x,start_y,end_x,end_y)
	_start.f_score=_start.g_score+_start.h_score
	--_start.came_from=nil
	
	add(_open,_start)
	_open_lookup[_start]=true
	
	while #_open>0 do
		--find lowest f score cell
		local _q=_open[1]
		for i=2,#_open do
			local _n=_open[i]
			if _n.f_score<_q.f_score 
				or (_n.f_score==_q.f_score and _n.h_score<_q.h_score)
				then
				_q=_open[i]
			end
		end
		
		-- remove q from open list
		del(_open,_q)
		_open_lookup[_q]=nil
		
		--check if q is goal
		if _q.x==end_x and _q.y==end_y then
			local _path={_q}
			local _cell=_q
			while _cell.came_from do
				_cell=_cell.came_from
				add(_path,_cell)
			end
			reset_grid_path()
			return get_reversed(_path)
		end
		
		_closed[_q]=true
		
		--find neighbours
		local _neighbours=_q.neighbours
		
		--might want difficult terrain later
		local move_cost=1
		
		for i=1,#_neighbours do
			local _n=_neighbours[i]

			if not _closed[_n] then
				if not is_blocked(_q,_n) then
					local _g=_q.g_score+move_cost
					local _in_open=_open_lookup[_n]
				
					if not _in_open or _g<_n.g_score then
						--update neighbour
						_n.came_from=_q
						_n.g_score=_g
						_n.h_score=h_cost(_n.x,_n.y,end_x,end_y)
						_n.f_score=_n.g_score+_n.h_score
						
						if not _in_open then
						 add(_open,_n)
						 _open_lookup[_n]=true
						end
					end --process neighbour
				end --not blocked
			end --not closed
		end --neighbours loop
	end --while #open>0
	
	reset_grid_path()
	return nil
end

function is_blocked(_start,_end)
	--check end tile is blocked
 if is_cell_blocked(_end.x,_end.y) then
 	return true
 end
 
 local _delta_x=_end.x-_start.x
 local _delta_y=_end.y-_start.y
 
 --check diagonal blocks
 if _delta_x != 0 and _delta_y != 0 then
 	if is_cell_blocked(_start.x+_delta_x,_start.y) then
 		return true
 	end
 	
 	if is_cell_blocked(_start.x,_start.y+_delta_y) then
 		return true
 	end
 end 

	return false
end

function is_cell_blocked(_x,_y)
	local _tile=mget(_x,_y)
	if _x==goal_x and _y==goal_y then
	 return false
	end
 if fget(_tile,0) or grid[_x][_y].occupant then
 	return true
 end
 
 return false
end

function h_cost(x1,y1,x2,y2)
	local x_dist=abs(x1-x2)
	local y_dist=abs(y1-y2)
	
	return max(x_dist,y_dist)
end

function reset_grid_path()
    for i=cam.min_x,cam.min_x+map_width-1 do
        for j=cam.min_y,cam.min_y+map_height-1 do
        grid[i][j].f_score=nil
        grid[i][j].g_score=nil
        grid[i][j].h_score=nil
        grid[i][j].came_from=nil
        end
    end
end