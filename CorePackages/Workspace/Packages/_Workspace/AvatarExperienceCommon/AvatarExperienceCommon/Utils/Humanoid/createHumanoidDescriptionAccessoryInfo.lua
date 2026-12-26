local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local Constants = require(AvatarExperienceCommon.Constants)
local CategoryTypes = require(AvatarExperienceCommon.Types.CategoryTypes.CategoryTypes)
local CommonTypes = require(AvatarExperienceCommon.Types.CommonTypes)

local function createHumanoidDescriptionAccessoryInfo(key, p, options)
	local assetId = tonumber(p)
	assert(assetId ~= nil, "assetIdAsNumber is not nil. Silence type checker.")
	options = options or {}
	return {
		AssetId = assetId,
		Order = options.order,
		AccessoryType = options.type or Constants.ASSET_TYPE_TO_ACCESSORY_TYPE[key],
		IsLayered = options.isLayered,
		Position = options.position,
		Rotation = options.rotation,
		Scale = options.scale,
	}
end

return createHumanoidDescriptionAccessoryInfo