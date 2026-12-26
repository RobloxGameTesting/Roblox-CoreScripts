local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local SduiDataBinderTransformUtils = require(SduiCoreSystem.ClientBinding.SduiDataBinderTransformUtils)

local snakeToCamel = SduiDataBinderTransformUtils.snakeToCamel
local protobufTimestampToLocalTimeString = SduiDataBinderTransformUtils.protobufTimestampToLocalTimeString

local v = {
	DataStatus = {
		Ready = "Ready",
		NotReady = "NotReady",
		Failed = "Failed",
	},
}

local function createDataHydrationMock(data)
	local extraFields = {
		Badges = data and data.Badges or {
			getBadgeInfoStore = function()
				return {
					getBadgeInfo = function()
						return {
							data = function()
								return nil
							end,
							status = function(): string
								return "NotReady"
							end,
						}
					end,
					getBadgeInfos = function()
						return {}
					end,
					clear = function() end,
					dispose = function() end,
				}
			end,
		},
		Game = data and data.Game or nil,
		SocialLink = data and data.SocialLink or nil,
		MarketplaceCatalogCategory = data and data.MarketplaceCatalogCategory or {
			getMarketplaceCatalogCategoryStore = function()
				return {
					getMarketplaceCatalogCategory = function()
						return {
							data = function()
								return nil
							end,
							status = function(): string
								return "NotReady"
							end,
						}
					end,
					getMarketplaceCatalogCategories = function()
						return {}
					end,
					updateMarketplaceCatalogCategories = function() end,
					updateMarketplaceCatalogCategory = function() end,
					clear = function() end,
					dispose = function() end,
				}
			end,
		},
		MarketplaceCatalogSort = data and data.MarketplaceCatalogSort or {
			getMarketplaceCatalogSortStore = function()
				return {
					getMarketplaceCatalogSort = function()
						return {
							data = function()
								return nil
							end,
							status = function(): string
								return "NotReady"
							end,
						}
					end,
					getMarketplaceCatalogSorts = function()
						return {}
					end,
					updateMarketplaceCatalogSorts = function() end,
					updateMarketplaceCatalogSort = function() end,
					clear = function() end,
					dispose = function() end,
				}
			end,
		},
		Song = data and data.Song or nil,
		MarketplaceAsset = data and data.MarketplaceAsset or nil,
		MarketplaceBundle = data and data.MarketplaceBundle or nil,
		MarketplaceLook = data and data.MarketplaceLook or nil,
		MarketplaceItemFavorite = data and data.MarketplaceItemFavorite or nil,
		CollectibleItem = data and data.CollectibleItem or nil,
		MediaAsset = data and data.MediaAsset or nil,
		UserProfile = data and data.UserProfile or nil,
		NotificationBadge = data and data.NotificationBadge or nil,
		LeaderboardStats = data and data.LeaderboardStats or nil,
		BuyRobux = data and data.BuyRobux or nil,
		DataHydrationTypes = v,
	}

	if data and data.extraFields then
		for k, extraField in data.extraFields do
			extraFields[k] = extraField
		end
	end

	return extraFields
end

local function createSduiDataBinderTransformUtilsMock()
	return {
		snakeToCamel = snakeToCamel,
		protobufTimestampToLocalTimeString = protobufTimestampToLocalTimeString,
	}
end

return {
	createDataHydrationMock = createDataHydrationMock,
	createSduiDataBinderTransformUtilsMock = createSduiDataBinderTransformUtilsMock,
	snakeToCamel = snakeToCamel,
	protobufTimestampToLocalTimeString = protobufTimestampToLocalTimeString,
	DataHydrationTypesMock = v,
}