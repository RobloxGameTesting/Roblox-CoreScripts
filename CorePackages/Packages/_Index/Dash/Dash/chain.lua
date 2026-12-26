-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local function chain(...)
	local iterators = { ... }
	local iterators_count = #iterators
	local current_iterator_index = 1
	return function()
		while current_iterator_index <= iterators_count do
			local iterator_function = iterators[current_iterator_index]
			local result = { iterator_function() }
			if result[1] ~= nil then
				return table.unpack(result)
			end
			current_iterator_index += 1
		end

		return nil
	end
end

return chain