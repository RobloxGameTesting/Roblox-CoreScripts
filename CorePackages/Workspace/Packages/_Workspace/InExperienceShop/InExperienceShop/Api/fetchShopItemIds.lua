local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Http = require(parent.Http)
local Url = Http.Url
local requestInternalWrapper = Http.NetworkLayers.requestInternalWrapper
local Types = require(InExperienceShop.Types)
local Errors = require(script.Parent.Errors)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)
local FFlagUseShopRequestImpl = require(InExperienceShop.Flags.FFlagUseShopRequestImpl)
local FIntExperienceShopWidgetRequestPriority = require(InExperienceShop.Flags.FIntExperienceShopWidgetRequestPriority)
local RunService = game:GetService("RunService")

local text = Url.APIS_URL .. "marketplace-widgets/v1/widgets/shop-widgets"

local function buildShopWidgetsUrl(requestId: string): string -- 2 equivalent calls inferred from this helper
	local queryString = Url:makeQueryString({
		requestId = requestId,
		universeId = game.GameId,
	})
	return `{text}?{queryString}`
end

local function logSuccess(p) -- 1 equivalent call inferred from this helper
	ShopDebugLogger.logLazy(function()
		local len = typeof(p.categories) == "table" and #p.categories or 0
		return "fetchShopItemIds: success categories=" .. len
	end)
end

local function validateAndResolve(p, resolve, reject): boolean
	if typeof(p) ~= "table" or p.categories == nil then
		ShopDebugLogger.log("fetchShopItemIds: schema error, missing categories field")
		reject(
			(Errors.schemaError("fetchShopItemIds: malformed response, expected { categories = ... }", p))
		)
		return false
	end
	logSuccess(p) -- inferred equivalent call

	resolve(p)
	return true
end

local function fetchShopItemIdsViaGetAsyncFullUrl(requestId: string)
	return Promise.new(function(resolve, reject)
		task.spawn(function()
			local shopWidgetsUrl = buildShopWidgetsUrl(requestId) -- inferred equivalent call

			ShopDebugLogger.logLazy(function()
				return "fetchShopItemIds: GET " .. shopWidgetsUrl
			end)
			local result = ShopDebugLogger.startTimer()

			local success, result2 = pcall(function()
				return HttpRbxApiService:GetAsyncFullUrl(shopWidgetsUrl)
			end)
			if not success then
				ShopDebugLogger.logElapsed("fetchShopItemIds: HTTP error", result)
				ShopDebugLogger.logLazy(function()
					return "fetchShopItemIds: HTTP error detail=" .. tostring(result2)
				end)
				reject((Errors.networkError("fetchShopItemIds: HTTP request failed", result2)))
				return
			end

			ShopDebugLogger.logElapsed("fetchShopItemIds: HTTP response received", result)

			local success2, result3 = pcall(function()
				return HttpService:JSONDecode(result2)
			end)
			if not success2 then
				ShopDebugLogger.logLazy(function()
					return "fetchShopItemIds: JSON parse error=" .. tostring(result3)
				end)
				reject((Errors.parseError("fetchShopItemIds: response body is not valid JSON", result3)))
				return
			end

			validateAndResolve(result3, resolve, reject)
		end)
	end)
end

local function fetchShopItemIdsViaRequestImpl(requestId: string)
	local shopWidgetsUrl = buildShopWidgetsUrl(requestId) -- inferred equivalent call
	ShopDebugLogger.logLazy(function()
		return "fetchShopItemIds: GET " .. shopWidgetsUrl
	end)
	local result = ShopDebugLogger.startTimer()

	local internalWrapper = requestInternalWrapper(HttpService)

	local v
	if FIntExperienceShopWidgetRequestPriority ~= 0 then
		v = { priority = FIntExperienceShopWidgetRequestPriority }
	end

	return internalWrapper(shopWidgetsUrl, "GET", v)
		:andThen(function(p)
			ShopDebugLogger.logElapsed("fetchShopItemIds: HTTP response received", result)
			return Promise.new(function(resolve, reject)
				validateAndResolve(p.responseBody, resolve, reject)
			end)
		end)
		:catch(function(err)
			if typeof(err) == "table" and err.kind ~= nil then
				return Promise.reject(err)
			end

			if typeof(err) == "table" and err.isJSONValid == false then
				ShopDebugLogger.logLazy(function()
					return "fetchShopItemIds: JSON parse error=" .. tostring(err)
				end)
				return Promise.reject(
					(Errors.parseError("fetchShopItemIds: response body is not valid JSON", err))
				)
			end

			ShopDebugLogger.logElapsed("fetchShopItemIds: HTTP error", result)
			ShopDebugLogger.logLazy(function()
				return "fetchShopItemIds: HTTP error detail=" .. tostring(err)
			end)
			return Promise.reject((Errors.networkError("fetchShopItemIds: HTTP request failed", err)))
		end)
end

local function fetchShopItemIds(requestId: string)
	if RunService:IsStudio() and game.GameId == 0 then
		ShopDebugLogger.logLazy(function()
			return "fetchShopItemIds: skipped unpublished Studio experience requestId=" .. requestId
		end)
		return Promise.resolve({ categories = {} })
	end

	if FFlagUseShopRequestImpl then
		ShopDebugLogger.logLazy(function(): string
			local text
			if FIntExperienceShopWidgetRequestPriority ~= 0 then
				text = ` priority={FIntExperienceShopWidgetRequestPriority}`
			else
				text = ""
			end

			return `fetchShopItemIds: transport=requestInternalWrapper requestId={requestId}{text}`
		end)
		return fetchShopItemIdsViaRequestImpl(requestId)
	end

	ShopDebugLogger.logLazy(function()
		return `fetchShopItemIds: transport=GetAsyncFullUrl requestId={requestId}`
	end)
	return fetchShopItemIdsViaGetAsyncFullUrl(requestId)
end

return fetchShopItemIds