-- 2 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent.Parent.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local FilterInPlace = {}

function FilterInPlace.filterInPlace(array, test, context)
	local target = 1
	Array.forEach(array, function(elem, i)
		if test(elem, i, array) then
			array[target] = elem
			target += 1
		end
	end, context)

	array[target] = nil
	return array
end

return FilterInPlace