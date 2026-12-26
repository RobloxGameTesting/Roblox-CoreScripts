local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local HumanoidDescriptionAssets = require(script.Parent.HumanoidDescriptionAssets)

local assetTypeToAccessoryType = AvatarAssetTypeMappings.assetTypeToAccessoryType
local assetTypeToMakeupType = AvatarAssetTypeMappings.assetTypeToMakeupType
local getPropertyAsset = HumanoidDescriptionAssets.getPropertyAsset

local function getEquippedEmoteIds(humanoidDescription)
	local emotes = humanoidDescription:GetEmotes()
	local equippedEmotes = humanoidDescription:GetEquippedEmotes()
	table.sort(equippedEmotes, function(a, b)
		return a.Slot < b.Slot
	end)

	local equippedEmoteIds = {}
	for _, equippedEmote in equippedEmotes do
		local emote = emotes[equippedEmote.Name]
		if emote then
			for _, equippedEmoteId in emote do
				table.insert(equippedEmoteIds, equippedEmoteId)
			end
		end
	end
	return equippedEmoteIds
end

local function getEquippedMakeupIds(humanoidDescription, set, equippedAssetIdsOfTypes)
	local makeupDescriptions = {}
	for _, makeupDescription in humanoidDescription:GetChildren() do
		if makeupDescription:IsA("MakeupDescription") and set[makeupDescription.MakeupType] then
			table.insert(makeupDescriptions, makeupDescription)
		end
	end
	table.sort(makeupDescriptions, function(a, b): boolean
		if a.Order ~= b.Order then
			return a.Order < b.Order
		end
		return a.AssetId < b.AssetId
	end)

	for _, makeupDescription in makeupDescriptions do
		table.insert(equippedAssetIdsOfTypes, tostring(makeupDescription.AssetId))
	end
	return equippedAssetIdsOfTypes
end

local function getEquippedAssetIdsOfTypes(p, items)
	local humanoidDescription = p.humanoidDescription
	local equippedAssetIdsOfTypes = {}

	local set = {}
	local set2 = {}
	for _, item in items do
		local key = assetTypeToAccessoryType[item]
		if key then
			set[key] = true
		end
		local key2 = assetTypeToMakeupType[item]
		if key2 then
			set2[key2] = true
		end
	end
	if next(set) ~= nil then
		for _, accessory in humanoidDescription:GetAccessories(true) do
			if set[accessory.AccessoryType] then
				table.insert(equippedAssetIdsOfTypes, tostring(accessory.AssetId))
			end
		end
	end

	if next(set2) ~= nil then
		equippedAssetIdsOfTypes = getEquippedMakeupIds(humanoidDescription, set2, equippedAssetIdsOfTypes)
	end

	for _, avatarAssetType in items do
		if avatarAssetType == Enum.AvatarAssetType.Gear then
			if p.gearId then
				table.insert(equippedAssetIdsOfTypes, tostring(p.gearId))
			end
		elseif avatarAssetType == Enum.AvatarAssetType.EmoteAnimation then
			for _, equippedEmoteId in getEquippedEmoteIds(humanoidDescription) do
				table.insert(equippedAssetIdsOfTypes, tostring(equippedEmoteId))
			end
		else
			local propertyAsset = getPropertyAsset(humanoidDescription, avatarAssetType)
			if
				propertyAsset
				and propertyAsset ~= 0
				and not table.find(equippedAssetIdsOfTypes, tostring(propertyAsset))
			then
				table.insert(equippedAssetIdsOfTypes, tostring(propertyAsset))
			end
		end
	end

	return equippedAssetIdsOfTypes
end

return getEquippedAssetIdsOfTypes