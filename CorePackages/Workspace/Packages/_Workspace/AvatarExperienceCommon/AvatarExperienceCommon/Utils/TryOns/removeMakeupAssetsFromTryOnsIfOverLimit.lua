local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local AvatarExperienceModel = require(AvatarExperienceCommon.Parent.AvatarExperienceModel)

local Constants = require(AvatarExperienceCommon.Constants)

function removeMakeupAssetsFromTryOnsIfOverLimit(items)
	local count = 0
	local minItemRecency = math.huge
	for _, item in items do
		if Constants.ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE[item.itemSubType] then
			count += 1
			minItemRecency = math.min(item.itemRecency, minItemRecency)
		end
	end

	if count > Constants.MAX_MAKEUP_LAYERS then
		for k, item in items do
			if item.itemRecency == minItemRecency then
				items[k] = nil
			end
		end
	end

	return items
end

return removeMakeupAssetsFromTryOnsIfOverLimit