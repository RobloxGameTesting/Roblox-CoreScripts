local parent = script.Parent.Parent
local parent2 = parent.Parent

local Responsive = require(parent2.Responsive)

return function(p: string, vector: Vector2): boolean
	if p ~= Responsive.Input.Touch then
		return false
	end

	local min = math.min(vector.X, vector.Y)

	return min > 0 and min < 600
end