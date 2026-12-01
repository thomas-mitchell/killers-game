function update_button_buffer()
    if button_buffer == -1 then
        for i = 0, 5 do
            if btnp(i) then
                button_buffer = i
                break
            end
        end
    end
end

function get_input()
    for i = 0, 5 do
        if btn(i) then
            return i
        end
    end
    return -1
end