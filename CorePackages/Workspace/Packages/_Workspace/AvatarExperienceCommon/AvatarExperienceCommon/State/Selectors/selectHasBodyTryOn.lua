local selectTryOnBodyIds = require(script.Parent.selectTryOnBodyIds)

local function selectHasBodyTryOn(p): boolean
	return #selectTryOnBodyIds(p) > 0
		or p.AvatarExperience.AvatarScene.OutfitTryOn ~= nil
			and p.AvatarExperience.AvatarScene.OutfitTryOn.LookId ~= nil
end

return selectHasBodyTryOn