local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Http = require(parent.Http)
local Url = Http.Url
local requestInternalWrapper = Http.NetworkLayers.requestInternalWrapper
local Constants = require(InExperienceShop.Constants)
local Types = require(InExperienceShop.Types)
local Errors = require(script.Parent.Errors)
local multiGetProductInfo = require(script.Parent.multiGetProductInfo)
local buildShopDataFromWidgets = require(script.Parent.buildShopDataFromWidgets)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)
local FFlagUseShopRequestImpl = require(InExperienceShop.Flags.FFlagUseShopRequestImpl)
local FIntExperienceShopWidgetRequestPriority = require(InExperienceShop.Flags.FIntExperienceShopWidgetRequestPriority)

local ROBUX_CATEGORY_NAME = Constants.ROBUX_CATEGORY_NAME
local text = Url.APIS_URL .. "marketplace-widgets/v1/widgets/robux-widget"

local v = {
	categories = {},
	sections = {},
	failedItems = {},
}

local function buildRobuxWidgetUrl(requestId: string): string -- 2 equivalent calls inferred from this helper
	local queryString = Url:makeQueryString({
		requestId = requestId,
		universeId = game.GameId,
	})
	return `{text}?{queryString}`
end

local function validateAndResolve(p, resolve, reject): boolean
	if typeof(p) ~= "table" then
		reject(
			(Errors.schemaError(
				"fetchRobuxWidgetsAfterPurchase: malformed response, expected { category = ... }",
				p
			))
		)
		return false
	end
	if p.category ~= nil and typeof(p.category) ~= "table" then
		reject(
			(Errors.schemaError(
				"fetchRobuxWidgetsAfterPurchase: malformed response, category must be a table",
				p
			))
		)
		return false
	end
	resolve(p)
	return true
end

local function buildFromWidgetResponse(p, multiGetProductInfo)
	local category = p.category
	if category == nil then
		return Promise.resolve(v)
	end

	local items = {}
	for _, item in ipairs(category.items) do
		if item.type == "Robux" then
			table.insert(items, item)
		end
	end

	local v2 = {
		id = category.id,
		name = ROBUX_CATEGORY_NAME,
		items = items,
		metadata = category.metadata,
	}
	local v3 = {
		categories = { v2 },
	}
	return buildShopDataFromWidgets(v3, multiGetProductInfo)
end

local function fetchViaGetAsyncFullUrl(guid: string)
	return Promise.new(function(resolve, reject)
		task.spawn(function()
			local robuxWidgetUrl = buildRobuxWidgetUrl(guid) -- inferred equivalent call
			ShopDebugLogger.logLazy(function()
				return "fetchRobuxWidgetsAfterPurchase: GET " .. robuxWidgetUrl
			end)
			local result = ShopDebugLogger.startTimer()
			local success, result2 = pcall(function()
				return HttpRbxApiService:GetAsyncFullUrl(robuxWidgetUrl)
			end)
			if not success then
				ShopDebugLogger.logElapsed("fetchRobuxWidgetsAfterPurchase: HTTP error", result)
				reject(
					(Errors.networkError("fetchRobuxWidgetsAfterPurchase: HTTP request failed", result2))
				)
				return
			end

			ShopDebugLogger.logElapsed("fetchRobuxWidgetsAfterPurchase: HTTP response received", result)
			local success2, result3 = pcall(function()
				return HttpService:JSONDecode(result2)
			end)
			if not success2 then
				reject(
					(Errors.parseError("fetchRobuxWidgetsAfterPurchase: response body is not valid JSON", result3))
				)
				return
			end
			validateAndResolve(result3, resolve, reject)
		end)
	end)
end

local function fetchViaRequestImpl(guid: string)
	local robuxWidgetUrl = buildRobuxWidgetUrl(guid) -- inferred equivalent call
	ShopDebugLogger.logLazy(function()
		return "fetchRobuxWidgetsAfterPurchase: GET " .. robuxWidgetUrl
	end)
	local result = ShopDebugLogger.startTimer()
	local internalWrapper = requestInternalWrapper(HttpService)
	local v
	if FIntExperienceShopWidgetRequestPriority ~= 0 then
		v = { priority = FIntExperienceShopWidgetRequestPriority }
	end

	return internalWrapper(robuxWidgetUrl, "GET", v)
		:andThen(function(p)
			ShopDebugLogger.logElapsed("fetchRobuxWidgetsAfterPurchase: HTTP response received", result)
			return Promise.new(function(resolve, reject)
				validateAndResolve(p.responseBody, resolve, reject)
			end)
		end)
		:catch(function(err)
			if typeof(err) == "table" and err.kind ~= nil then
				return Promise.reject(err)
			end
			if typeof(err) == "table" and err.isJSONValid == false then
				return Promise.reject(
					(Errors.parseError("fetchRobuxWidgetsAfterPurchase: response body is not valid JSON", err))
				)
			end
			ShopDebugLogger.logElapsed("fetchRobuxWidgetsAfterPurchase: HTTP error", result)
			return Promise.reject(
				(Errors.networkError("fetchRobuxWidgetsAfterPurchase: HTTP request failed", err))
			)
		end)
end

local function fetchRobuxWidget(guid: string)
	if RunService:IsStudio() and game.GameId == 0 then
		ShopDebugLogger.logLazy(function()
			return "fetchRobuxWidgetsAfterPurchase: skipped unpublished Studio requestId=" .. guid
		end)
		return Promise.resolve({})
	end
	if FFlagUseShopRequestImpl then
		return fetchViaRequestImpl(guid)
	end
	return fetchViaGetAsyncFullUrl(guid)
end

local function fetchRobuxWidgetsAfterPurchase()
	local guid = HttpService:GenerateGUID(false)
	ShopDebugLogger.logLazy(function()
		return "fetchRobuxWidgetsAfterPurchase: start requestId=" .. guid
	end)
	return fetchRobuxWidget(guid):andThen(function(p)
		return buildFromWidgetResponse(p, multiGetProductInfo)
	end)
end

return {
	fetchRobuxWidgetsAfterPurchase = fetchRobuxWidgetsAfterPurchase,
	buildFromWidgetResponse = buildFromWidgetResponse,
	EMPTY_SHOP_DATA = v,
}