-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local function zip(array1, array2)
	local key1, key2, item1, item2
	return function()
		key1, item1 = next(array1, key1)
		key2, item2 = next(array2, key2)
		if not item1 or not item2 then
			return nil
		end
		return item1, item2
	end
end

return zip