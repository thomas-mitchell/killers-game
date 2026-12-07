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
	for i=1,#killers do
		killers[i].name = _k.name
		killers[i].health = _k.health
		killers[i].move_cost = _k.move_cost
		killers[i].attack_cost = _k.attack_cost
		killers[i].sprite = _k.sprite
		killers[i].available_time = 0
		killers[i].queued_actions = {}
		killers[i].action_index = 0
		killers[i].get_next_action = _k.get_next_action
		killers[i].type = "killer"
	end
end