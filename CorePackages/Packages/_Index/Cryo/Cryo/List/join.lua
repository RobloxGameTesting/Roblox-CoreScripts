-- 2 of 2 functions are the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and take their names from there

local None = require(script.Parent.Parent.None)

local function join(...)
	local new = {}

	for listKey = 1, select("#", ...) do
		local list = select(listKey, ...)
		local len = #new

		for itemKey = 1, #list do
			if list[itemKey] == None then
				len -= 1
			else
				new[len + itemKey] = list[itemKey]
			end
		end
	end

	return new
end

return join