function lerp(initial, final, progress)
    return initial + (final - initial) * progress
end

function get_reversed(arr)
    local reversed = {}
    for i = #arr, 1, -1 do
        reversed[#reversed + 1] = arr[i]
    end
    return reversed
end

function has_item(list, target)
    for item in all(list) do
        if (item == target) then
            return true
        end
    end
    return false
end