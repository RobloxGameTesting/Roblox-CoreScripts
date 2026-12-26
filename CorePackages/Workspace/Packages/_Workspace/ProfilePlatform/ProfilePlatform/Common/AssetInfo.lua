local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Enums = require(ProfilePlatform.Common.Enums)
local FFlagSocialEnableProfileInspectAndBuy = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuy
local FFlagProfileStoreShowLimitedResalePrice = require(ProfilePlatform.Flags.FFlagProfileStoreShowLimitedResalePrice)

local count = 0

local function fn(): string -- 1 equivalent call inferred from this helper
	count += 1
	return tostring(count)
end

local AssetInfo = {}

function AssetInfo.mock(p, itemType: string?)
	local v = {}

	v.id = tostring(p) or fn() -- inferred equivalent call
	v.assetType = "0"
	v.itemType = itemType or Enums.ItemTypes.Asset
	v.name = ""

	return v
end

function AssetInfo.fromAsset(data)
	local v = {}

	v.id = tostring(data.id)
	v.assetType = tostring(data.assetType or data.bundleType)
	v.itemType = data.itemType
	v.name = data.name
	v.price = data.price
	v.lowestResalePrice = data.lowestResalePrice
	v.isOffSale = data.isOffSale
	v.favoriteCount = data.favoriteCount
	if FFlagSocialEnableProfileInspectAndBuy then
		v.creatorName = data.creatorName
		v.creatorHasVerifiedBadge = data.creatorHasVerifiedBadge
		v.collectibleItemId = data.collectibleItemId
		v.owned = data.owned
		v.bundledItems = data.bundledItems
		v.taxonomyName = if data.taxonomy and #data.taxonomy > 0 then data.taxonomy[1].taxonomyName else nil
	end
	if FFlagProfileStoreShowLimitedResalePrice then
		v.hasResellers = data.hasResellers
		v.unitsAvailableForConsumption = data.unitsAvailableForConsumption
		v.itemRestrictions = data.itemRestrictions
	end

	return v
end

return AssetInfo