local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Constants = require(InExperienceShop.Constants)
local Types = require(InExperienceShop.Types)
local buildShopDataFromWidgets = require(InExperienceShop.Api.buildShopDataFromWidgets)
local fetchRobuxWidgetsAfterPurchase = require(InExperienceShop.Api.fetchRobuxWidgetsAfterPurchase)
local multiGetProductInfo = require(InExperienceShop.Api.multiGetProductInfo)
local MockShopItemIds = require(InExperienceShop.Mocks.MockShopItemIds)
local MockMultiGetProductInfo = require(InExperienceShop.Mocks.MockMultiGetProductInfo)
local FFlagShopUseMockMultiGetProductInfo = require(InExperienceShop.Flags.FFlagShopUseMockMultiGetProductInfo)

local MockFetchAllShopData = {}

function MockFetchAllShopData.fetchAllShopData(p: number?)
	local v = if p ~= nil then p else 0.5
	return MockShopItemIds.getShopItemIds(v):andThen(function(p)
		return buildShopDataFromWidgets(p, function(p)
			if FFlagShopUseMockMultiGetProductInfo then
				return MockMultiGetProductInfo.multiGetProductInfo(p, v)
			end
			return multiGetProductInfo(p)
		end)
	end)
end

function MockFetchAllShopData.fetchShopWidgetsOnly(p: number?)
	local v = if p ~= nil then p else 0.5
	return MockShopItemIds.getShopItemIds(v):andThen(function(p)
		return buildShopDataFromWidgets(p, nil)
	end)
end

function MockFetchAllShopData.fetchRobuxWidgetsAfterPurchase(p: number?)
	local v = if p ~= nil then p else 0.5
	return MockShopItemIds.getShopItemIds(v):andThen(function(p)
		local category
		for _, category2 in ipairs(p.categories) do
			if category2.name == Constants.ROBUX_CATEGORY_NAME then
				category = category2
				break
			end
		end
		return fetchRobuxWidgetsAfterPurchase.buildFromWidgetResponse({ category = category }, function(p)
			if FFlagShopUseMockMultiGetProductInfo then
				return MockMultiGetProductInfo.multiGetProductInfo(p, v)
			end
			return multiGetProductInfo(p)
		end)
	end)
end

return MockFetchAllShopData