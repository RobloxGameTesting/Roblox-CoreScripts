local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local mutedError = require(parent.Loggers).mutedError
local ASSET_TYPE_NAME_TO_ID_STRING = require(AvatarExperienceCommon.Constants).ASSET_TYPE_NAME_TO_ID_STRING
local ASSET_TYPE_TO_ACCESSORY_TYPE = require(AvatarExperienceCommon.Constants).ASSET_TYPE_TO_ACCESSORY_TYPE

local ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP = require(AvatarExperienceCommon.Constants).ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP
local HUMANOID_DESCRIPTION_SCALE_TO_NAME = require(AvatarExperienceCommon.Constants).HUMANOID_DESCRIPTION_SCALE_TO_NAME
local setHumanoidDescriptionColorsFromBodyColor3s = require(script.Parent.setHumanoidDescriptionColorsFromBodyColor3s)
local createHumanoidDescriptionAccessoryInfo = require(script.Parent.createHumanoidDescriptionAccessoryInfo)
local setMakeupDescriptions = require(script.Parent.setMakeupDescriptions)
local isMakeupAssetType = require(AvatarExperienceCommon.Utils.isMakeupAssetType)
local isSpawnEffectAssetType = require(AvatarExperienceCommon.Utils.isSpawnEffectAssetType)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXOutfitPageRevamp = AvatarExperienceFlags.FFlagAXOutfitPageRevamp
local FFlagAXSpawnEffectSaveRoundTrip = AvatarExperienceFlags.FFlagAXSpawnEffectSaveRoundTrip

local getHumanoidDescriptionFromStateForOutfitType = require(AvatarExperienceCommon.Utils.Humanoid.getHumanoidDescriptionFromStateForOutfitType)

local function getHumanoidDescriptionFromState(humanoid)
	local humanoidDescription

	if FFlagAXOutfitPageRevamp then
		humanoidDescription = getHumanoidDescriptionFromStateForOutfitType(humanoid, nil)
	else
		humanoidDescription = Instance.new("HumanoidDescription")
		local equippedAssets = humanoid.AvatarEditor.Character.EquippedAssets
		local avatarScales = humanoid.AvatarEditor.Character.AvatarScales

		if equippedAssets then
			local humanoidDescriptionAccessoryInfos = {}
			for k, equippedAsset in equippedAssets do
				local keys = {}
				local entry = ASSET_TYPE_TO_ACCESSORY_TYPE[k]
				for key, v in equippedAsset do
					if entry then
						table.insert(
							humanoidDescriptionAccessoryInfos,
							createHumanoidDescriptionAccessoryInfo(k, key, v)
						)
					else
						table.insert(keys, key)
					end
				end
				if entry == nil and #keys > 0 then
					local key = ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP[k]
					local text = table.concat(keys, ",")
					if key then
						humanoidDescription[key] = text
					elseif
						k ~= ASSET_TYPE_NAME_TO_ID_STRING.Gear
						and not isMakeupAssetType(k)
						and (not FFlagAXSpawnEffectSaveRoundTrip or not isSpawnEffectAssetType(k))
					then
						mutedError(
							string.format(
								"assetTypeId: %s not recognized as member of humanoidDescription",
								tostring(k)
							)
						)
					end
				end
			end
			humanoidDescription:SetAccessories(humanoidDescriptionAccessoryInfos, true)
			setMakeupDescriptions(humanoidDescription, equippedAssets)
		end

		if avatarScales then
			for k, avatarScale in avatarScales do
				local key = HUMANOID_DESCRIPTION_SCALE_TO_NAME[k]
				humanoidDescription[key] = avatarScale
			end
		end

		setHumanoidDescriptionColorsFromBodyColor3s(humanoidDescription, humanoid.AvatarEditor.Character.BodyColor3s)
	end

	local emotes = {}
	local equippedEmotes = {}
	for _, v in humanoid.AvatarEditor.EquippedEmotes.slotInfo do
		emotes[tostring(v.assetId)] = { tonumber(v.assetId) }
		table.insert(equippedEmotes, { Slot = v.position, Name = tostring(v.assetId) })
	end
	humanoidDescription:SetEmotes(emotes)
	humanoidDescription:SetEquippedEmotes(equippedEmotes)

	return humanoidDescription
end

return getHumanoidDescriptionFromState