-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local deepEqual = require(script.Parent.deepEqual)
local deepContains = require(script.Parent.deepContains)

return function(tbl, item, looseEquals): boolean
	for _, value in ipairs(tbl) do
		if looseEquals then
			if deepContains(value, item) then
				return true
			end
		elseif deepEqual(value, item) then
			return true
		end
	end

	return false
end