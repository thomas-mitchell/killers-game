move_buffer_size=6

function move_camera(_delta_x, _delta_y)
    cam.x += _delta_x
    cam.initial_pixel_offset_x = 8 * -_delta_x
    cam.pixel_offset_x = cam.initial_pixel_offset_x

    cam.y += _delta_y
    cam.initial_pixel_offset_y = 8 * -_delta_y
    cam.pixel_offset_y = cam.initial_pixel_offset_y

    cam.animation = animation_walk
end

function is_valid_camera_pos(_x, _y)
    if _x < cam.min_x or _x > cam.max_x then
        return false
    end
    if _y < cam.min_y or _y > cam.max_y then
        return false
    end

    return true
end

function is_camera_move_triggered(_delta_x, _delta_y)
    local _min_x = cam.x + move_buffer_size
    local _max_x = cam.x + 15 - move_buffer_size
    local _min_y = cam.y + move_buffer_size
    local _max_y = cam.y + 15 - move_buffer_size

    if player.x < _min_x and _delta_x < 0 then
        return true
    elseif player.x > _max_x and _delta_x > 0 then
        return true
    elseif player.y < _min_y and _delta_y < 0 then
        return true
    elseif player.y > _max_y and _delta_y > 0 then
        return true
    end

    return false
end

function get_camera_pixel_position()
    local _x = cam.x * 8 + cam.pixel_offset_x
    local _y = cam.y * 8 + cam.pixel_offset_y

    return { _x, _y }
end

function get_deltas(start_x, start_y, end_x, end_y)
    return { end_x - start_x, end_y - start_y }
end