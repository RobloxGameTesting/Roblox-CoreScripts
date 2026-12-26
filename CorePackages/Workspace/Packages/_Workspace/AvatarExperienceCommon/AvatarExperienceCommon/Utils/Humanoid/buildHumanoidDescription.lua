local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Loggers = require(parent.Loggers)
local mutedError = Loggers.mutedError

local Constants = require(AvatarExperienceCommon.Constants)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSpawnEffectSaveRoundTrip = AvatarExperienceFlags.FFlagAXSpawnEffectSaveRoundTrip

local createHumanoidDescriptionAccessoryInfo = require(AvatarExperienceCommon.Utils.Humanoid.createHumanoidDescriptionAccessoryInfo)
local setAvatarEffectDescriptions = require(AvatarExperienceCommon.Utils.Humanoid.setAvatarEffectDescriptions)
local setMakeupDescriptions = require(AvatarExperienceCommon.Utils.Humanoid.setMakeupDescriptions)
local isMakeupAssetType = require(AvatarExperienceCommon.Utils.isMakeupAssetType)
local isSpawnEffectAssetType = require(AvatarExperienceCommon.Utils.isSpawnEffectAssetType)

local function applyCurrentAssets(humanoidDescription, currentAssets)
	if currentAssets then
		local humanoidDescriptionAccessoryInfos = {}
		for k, currentAsset in currentAssets do
			local keys = {}
			local entry = Constants.ASSET_TYPE_TO_ACCESSORY_TYPE[k]
			for key, v in currentAsset do
				if entry then
					table.insert(humanoidDescriptionAccessoryInfos, createHumanoidDescriptionAccessoryInfo(k, key, v))
				else
					table.insert(keys, key)
				end
			end
			if entry == nil and #keys > 0 then
				local key = Constants.ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP[k]
				local text = table.concat(keys, ",")
				if key then
					humanoidDescription[key] = text
				elseif
					k ~= Constants.ASSET_TYPE_NAME_TO_ID_STRING.Gear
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
		setMakeupDescriptions(humanoidDescription, currentAssets)
		if FFlagAXSpawnEffectSaveRoundTrip then
			setAvatarEffectDescriptions(humanoidDescription, currentAssets)
		end
	end
end

local function applyAvatarScales(humanoidDescription, avatarScales) -- 1 equivalent call inferred from this helper
	if avatarScales then
		for k, avatarScale in avatarScales do
			local key = Constants.HUMANOID_DESCRIPTION_SCALE_TO_NAME[k]
			humanoidDescription[key] = avatarScale
		end
	end
end

local function applyBodyColor3s(humanoidDescription, bodyColor3s) -- 1 equivalent call inferred from this helper
	if bodyColor3s then
		for k, bodyColor3 in bodyColor3s do
			local key = Constants.BODY_PART_FOR_SKIN_COLORING_ID_TO_HUMANOID_DESCRIPTION[k]
			humanoidDescription[key] = bodyColor3
		end
	end
end

local function applyEmotes(humanoidDescription, emotesSlotInfo)
	if emotesSlotInfo then
		local emotes = {}
		local equippedEmotes = {}

		for _, item in emotesSlotInfo do
			emotes[tostring(item.assetId)] = { tonumber(item.assetId) }
			table.insert(equippedEmotes, { Slot = item.position, Name = tostring(item.assetId) })
		end
		humanoidDescription:SetEmotes(emotes)
		humanoidDescription:SetEquippedEmotes(equippedEmotes)
	end
end

local function buildHumanoidDescription(data)
	local humanoidDescription = Instance.new("HumanoidDescription")

	applyCurrentAssets(humanoidDescription, data.currentAssets)
	applyAvatarScales(humanoidDescription, data.avatarScales) -- inferred equivalent call
	applyBodyColor3s(humanoidDescription, data.bodyColor3s) -- inferred equivalent call
	applyEmotes(humanoidDescription, data.emotesSlotInfo)

	return humanoidDescription
end

return buildHumanoidDescription