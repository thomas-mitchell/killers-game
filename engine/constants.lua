animation_frames = 12

-- map placeholder sprites
player_sprite = 1
killer_sprite = 9
victim_sprite = 17
waypoint_sprite = 18

player_walk_sound = 0
player_attack_sound = 2
killer_attack_sound = 1

character_props = {
    {
        name = "The Athlete",
        health = 6,
        move_cost = 10,
        attack_cost = 10,
        sprite = 1
    }
}

killer_props = {
    {
        name = "The Stalker",
        health = 10,
        move_cost = 8,
        attack_cost = 8,
        sprite = 9,
        get_next_action = ai_advance_and_attack
    }
}

map_props = {
    {
        coords = {0,0},
        fill_tile = 65
    },
    {
        coords = {32,0},
        fill_tile = 0
    }
}