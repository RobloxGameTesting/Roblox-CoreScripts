local parent = script.Parent.Parent

local floatEquals = require(parent.util.floatEquals)

local function canBeNormalized(vector: Vector3): boolean
	return not floatEquals(vector.X, 0) or not floatEquals(vector.Y, 0) or not floatEquals(vector.Z, 0)
end

return canBeNormalized