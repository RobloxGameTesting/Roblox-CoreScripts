local parent = script.Parent
local parent2 = parent.Parent

local Properties = require(parent2.Properties)

local function processThumbstickInput(vector2: Vector2): Vector2
	local x = 0
	local v = 0

	if vector2.Magnitude >= Properties.ThumbstickDeadzone then
		local angle = math.atan2(vector2.Y, vector2.X)
		local v2 = math.abs(math.cos(angle) * Properties.ThumbstickDeadzone)
		local v3 = math.abs(math.sin(angle) * Properties.ThumbstickDeadzone)

		x = math.max(math.abs(vector2.X) - v2, 0) / (1 - v2) * math.sign(vector2.X)
		v = math.max(math.abs(vector2.Y) - v3, 0) / (1 - v3) * math.sign(vector2.Y)
	end

	return Vector2.new(x, -v)
end

return processThumbstickInput