local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")

local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(bundleId, bundleInfo)
	return {
		bundleId = bundleId,
		bundleInfo = bundleInfo,
	}
end)