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
	actors={}
	cam={}
	grid={}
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
		end
	end
end