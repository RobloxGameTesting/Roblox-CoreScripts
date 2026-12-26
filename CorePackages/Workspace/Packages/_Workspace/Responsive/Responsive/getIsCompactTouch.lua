local parent = script.Parent
local StandardBreakpoints = require(parent.CommonConfigs.StandardBreakpoints)
local InputMode = require(parent.InputMode)

return function(vector: Vector2, p: string?): boolean
	local maxWidth = StandardBreakpoints.sizes[StandardBreakpoints.Enum.Small].maxWidth
	local flag = vector.X < vector.Y
	return maxWidth >= vector.X and flag and p == InputMode.Enum.Touch
end