local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local AssetPickerTile = require(AvatarExperienceProfilePictureEditor.Components.AssetPicker.AssetPickerTile)

local UserLib = require(parent.UserLib)
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local Constants = UserLib.Utils.Constants
local useOwnedEmotes = require(AvatarExperienceProfilePictureEditor.Hooks.useOwnedEmotes)
local useRecommendedEmotes = require(AvatarExperienceProfilePictureEditor.Hooks.useRecommendedEmotes)
local mapWidgetContentToFrameItems = require(AvatarExperienceProfilePictureEditor.Utils.mapWidgetContentToFrameItems)

local getRecommendationPriceLineContent = require(AvatarExperienceProfilePictureEditor.Utils.getRecommendationPriceLineContent)

local function buildOwnedEmoteItems(ownedEmotes)
	local ownedEmoteItems = {}
	for _, ownedEmote in ownedEmotes do
		table.insert(ownedEmoteItems, {
			id = ownedEmote.id,
			label = ownedEmote.label,
			image = getRbxthumbWithTypeSizeAndOptions(ownedEmote.id, Constants.RbxthumbTypes.Asset, 150),
		})
	end

	return ownedEmoteItems
end

local function buildRecommendedEmoteItems(ownedEmotes, recommendedEmotes, freeLabel: string)
	local recommendedEmoteItems = {}
	local idSet = {}
	for _, ownedEmote in ownedEmotes do
		idSet[ownedEmote.id] = true
	end
	for _, recommendedEmote in recommendedEmotes do
		if not idSet[recommendedEmote.id] then
			table.insert(recommendedEmoteItems, {
				id = recommendedEmote.id,
				label = recommendedEmote.label,
				image = getRbxthumbWithTypeSizeAndOptions(recommendedEmote.id, Constants.RbxthumbTypes.Asset, 150),
				priceLineContent = getRecommendationPriceLineContent({
					priceInRobux = recommendedEmote.priceInRobux,
					lowestPrice = recommendedEmote.lowestPrice,
					priceStatus = recommendedEmote.priceStatus,
					freeLabel = freeLabel,
				}),
			})
		end
	end

	return recommendedEmoteItems
end

local function buildCombinedEmoteItems(ownedEmoteItems, recommendedEmoteItems) -- 1 equivalent call inferred from this helper
	local clone = table.clone(ownedEmoteItems)
	for _, recommendedEmoteItem in recommendedEmoteItems do
		table.insert(clone, recommendedEmoteItem)
	end
	return clone
end

local function buildFrameAssetItems(frameItems)
	local frameAssetItems = {}
	for _, frameItem in frameItems do
		table.insert(frameAssetItems, {
			id = frameItem.id,
			label = frameItem.label,
			image = frameItem.image,
		})
	end

	return frameAssetItems
end

local function buildEditProfileImageAssetItems(data)
	local ownedEmoteItems = buildOwnedEmoteItems(data.ownedEmotes)

	local recommendedEmoteItems = buildRecommendedEmoteItems(data.ownedEmotes, data.recommendedEmotes, data.freeLabel)

	return {
		ownedEmoteItems = ownedEmoteItems,
		recommendedEmoteItems = recommendedEmoteItems,
		combinedEmoteItems = buildCombinedEmoteItems(ownedEmoteItems, recommendedEmoteItems), -- inferred equivalent call
		frameAssetItems = buildFrameAssetItems(data.frameItems),
	}
end

return buildEditProfileImageAssetItems