local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local AvatarExperienceModel = require(AvatarExperienceCommon.Parent.AvatarExperienceModel)

local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

return function(p, key, p2)
	if p2 == ItemTypeEnum.Asset then
		return p.AssetInfos[key]
	elseif p2 == ItemTypeEnum.Bundle then
		return p.BundleInfos[key]
	end

	return nil
end