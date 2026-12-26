local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local SPAWN_EFFECT_ASSET_TYPE_ID_STRING = require(AvatarExperienceCommon.Constants).SPAWN_EFFECT_ASSET_TYPE_ID_STRING

local function setAvatarEffectDescriptions(parent, avatarEffectDescriptions)
	for _, avatarEffectDescription in parent:GetChildren() do
		if avatarEffectDescription:IsA("AvatarEffectDescription") then
			avatarEffectDescription:Destroy()
		end
	end

	local avatarEffectDescription = avatarEffectDescriptions[SPAWN_EFFECT_ASSET_TYPE_ID_STRING] or {}

	for assetId in avatarEffectDescription do
		local avatarEffectDescription2 = Instance.new("AvatarEffectDescription")
		avatarEffectDescription2.AssetId = tonumber(assetId)

		avatarEffectDescription2.EffectType = Enum.AvatarEffectType.Spawn
		avatarEffectDescription2.Parent = parent
	end
end

return setAvatarEffectDescriptions