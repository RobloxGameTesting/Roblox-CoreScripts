local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local calculatePotentialAudibility = require(SceneUnderstanding.audio.calculatePotentialAudibility)

local function isAudible(p): boolean
	local potentialAudibility = calculatePotentialAudibility(p)
	return potentialAudibility > 0.01
end

return isAudible