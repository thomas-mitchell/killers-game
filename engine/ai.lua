function ai_advance_and_attack(_k)
    _k.path = find_path(_k.x, _k.y, player.x, player.y)

    if _k.path and #_k.path == 2 then
        local _attack = make_bump_action("attack", _k, _k.path[2], _k.attack_cost)
        _attack.sound = killer_attack_sound
        return _attack
    end

    if _k.path and #_k.path > 2 then
        local _dest = _k.path[2]

        --remove previous cell from
        --path (for pathing debug vis)
        del(_k.path, _k.path[1])

        return make_move_action(_k, _dest, _k.move_cost)
    end

    return {
        name = "wait",
        cost = 0
    }
end