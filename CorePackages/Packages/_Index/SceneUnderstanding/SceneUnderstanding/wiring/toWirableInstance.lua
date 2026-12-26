local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local isWirable = require(SceneUnderstanding.wiring.isWirable)
local types = require(SceneUnderstanding.wiring.types)

local function toWirableInstance(value)
	if value and isWirable(value) then
		return value
	end
	return nil
end

return toWirableInstance