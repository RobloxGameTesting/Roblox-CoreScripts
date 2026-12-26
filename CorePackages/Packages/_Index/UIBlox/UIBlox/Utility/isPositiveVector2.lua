local parent = script.Parent
local parent2 = parent.Parent

local t = require(parent2.Parent.t)

local intersection = t.intersection(t.Vector2, function(vector)
	if vector.X < 0 or vector.Y < 0 then
		return
			false,
			("each component of the Vector2 must be >= 0; component values are: %d, %d"):format(vector.X, vector.Y)
	end

	return true
end)

return intersection