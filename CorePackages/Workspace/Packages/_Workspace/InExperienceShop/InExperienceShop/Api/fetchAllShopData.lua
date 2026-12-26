local HttpService = game:GetService("HttpService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Types = require(InExperienceShop.Types)
local fetchShopItemIds = require(script.Parent.fetchShopItemIds)
local multiGetProductInfo = require(script.Parent.multiGetProductInfo)
local buildShopDataFromWidgets = require(script.Parent.buildShopDataFromWidgets)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)

local function fetchAllShopData()
	local guid = HttpService:GenerateGUID(false)
	local result = ShopDebugLogger.startTimer()
	ShopDebugLogger.logLazy(function()
		return "fetchAllShopData: start requestId=" .. guid
	end)
	local promise = fetchShopItemIds(guid):andThen(function(p)
		return buildShopDataFromWidgets(p, multiGetProductInfo)
	end)
	return ShopDebugLogger.tracePromise(promise, {
		onSuccess = function(data)
			ShopDebugLogger.logElapsedLazy(function()
				return "fetchAllShopData: success requestId=" .. guid
			end, result)
			ShopDebugLogger.logLazy(function()
				return "fetchAllShopData: result categories=" .. #data.categories .. " sections=" .. #data.sections
					.. " failedItems=" .. #(data.failedItems or {})
			end)
		end,
		onError = function(err)
			ShopDebugLogger.logElapsedLazy(function()
				return "fetchAllShopData: error requestId=" .. guid
			end, result)
			ShopDebugLogger.logLazy(function()
				return "fetchAllShopData: error kind=" .. tostring(err and err.kind) .. " msg="
					.. tostring(err and err.message)
			end)
		end,
	})
end

return fetchAllShopData