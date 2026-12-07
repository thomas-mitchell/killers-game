animation_frames = 12
player_walk_sound = 0
killer_attack_sound = 1

character_props = {
    {
        name = "The Athlete",
        move_cost = 10,
        attack_cost = 10,
        sprite = 1,
    }
}

killer_props = {
    {
        name = "The Stalker",
        move_cost = 8,
        attack_cost = 8,
        sprite = 9,
        get_next_action = ai_advance_and_attack
    }
}