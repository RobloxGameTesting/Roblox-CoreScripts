local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local Constants = require(AvatarExperienceCommon.Constants)

local function getEquippedLayeredMakeupAssets(dict)
	if dict == nil then
		return {}
	end

	local result = {}
	for k, _ in Constants.ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE do
		if dict[k] then
			for _, v in dict[k] do
				table.insert(result, v)
			end
		end
	end
	return result
end

return getEquippedLayeredMakeupAssets