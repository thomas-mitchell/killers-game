function _init()
	_upd=update_game
	_drw=draw_game
	
	debug_message=""
	
	t=0
	animation_timer=0
	player={
		sprite=1,
		animation=nil
	}
	killers={}
	cam={}
	grid={}
	dirx={-1,1,0,0,1,1,-1,-1}
    diry={0,0,-1,1,-1,1,1,-1}
 
	map_width=32 --simplify to map_size?
	map_height=32
	map_coords={{0,0},{32,0}}

	los_range=15
	build_los_table(los_range)

	load_map(1)

	visible_tiles = calculate_tiles_los(player.x, player.y)

	button_buffer=-1
end