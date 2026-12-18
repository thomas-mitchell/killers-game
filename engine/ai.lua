function ai_advance_and_attack(_actor)
    _actor.path = find_path(_actor.x, _actor.y, player.x, player.y)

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