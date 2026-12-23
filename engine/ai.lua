function ai_enemy_brute(_actor)
    if _actor.state == "init" then
        local closest_victim = ai_get_closest_visible_victim(_actor)
        if closest_victim then
            _actor.state = "chase"
            _actor.target = closest_victim
            return ai_advance_and_attack(_actor, _actor.target)
        end
    elseif _actor.state == "killed_victim" then
        local closest_victim = ai_get_closest_visible_victim(_actor)
        if closest_victim then
            _actor.state = "chase"
            _actor.target = closest_victim
            return ai_advance_and_attack(_actor, _actor.target)
        end
        return ai_do_nothing(_actor)
    elseif _actor.state == "chase" then
        return ai_advance_and_attack(_actor, _actor.target)
    end
end


function ai_advance_and_attack(_actor, _target)
    _actor.path = find_path(_actor.x, _actor.y, _target.x, _target.y)

    if _actor.path and #_actor.path == 2 then
        local _attack = make_bump_action("attack", _actor, _actor.path[2], _actor.attack_cost)
        _attack.sound = killer_attack_sound

        return _attack
    end

    if _actor.path and #_actor.path > 2 then
        local _dest = _actor.path[2]

        --remove previous cell from
        --path (for pathing debug vis)
        del(_actor.path, _actor.path[1])

        return make_move_action(_actor, _dest, _actor.move_cost)
    end

    return {
        name = "wait",
        cost = 0
    }
end

function ai_do_nothing(_actor)
    return {
        name = "wait",
        cost = 0
    }
end

function ai_get_visible_victims(_actor)
    local vis_victims = {}

    for i=1, #actors do
        local _act = actors[i]
        if _act.type == "victim" and not _act.dead and has_los(_actor.x, _actor.y, _act.x, _act.y) then
            add(vis_victims, _act)
        end
    end

    return vis_victims
end

function ai_get_closest_visible_victim(_actor)
    local _vics = ai_get_visible_victims(_actor)

    if #_vics == 0 then
        return nil
    elseif #_vics == 1 then
        return _vics[1]
    else
        local closest = _vics[1]
        local dist = get_tile_manhattan_dist(_actor.x, _actor.y, _vics[1].x, _vics[1].y)
        for i=2, #_vics do
            local temp_dist = get_tile_manhattan_dist(_actor.x, _actor.y, _vics[i].x, _vics[i].y)
            if temp_dist < dist then
                closest = _vics[i]
                dist = temp_dist
            end
        end
        return closest
    end
end