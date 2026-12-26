local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local Cryo = require(ReactSceneUnderstanding.Parent.Cryo)
local SceneUnderstanding = require(ReactSceneUnderstanding.Parent.SceneUnderstanding)

local function sortByAudibleVolume(p)
	local filtered = Cryo.List.filter(p, SceneUnderstanding.isAudible)

	return Cryo.List.sort(filtered, function(a, b)
		return SceneUnderstanding.calculatePotentialAudibility(a) > SceneUnderstanding.calculatePotentialAudibility(b)
	end)
end

return sortByAudibleVolume