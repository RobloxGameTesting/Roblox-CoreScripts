-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)

local function joinArrays(...)
	local arrays = { ... }
	local joinedArray = {}
	for _, array in arrays do
		if array then
			table.move(array, 1, #array, #joinedArray + 1, joinedArray)
		end
	end
	return joinedArray
end

return joinArrays