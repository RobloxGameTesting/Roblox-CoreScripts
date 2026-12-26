local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local TelemetryService = game:GetService("TelemetryService")

local DiscoveryUtils = script:FindFirstAncestor("DiscoveryUtils")
local DiscoveryEventErrorLogger = require(DiscoveryUtils.Telemetry.DiscoveryEventErrorLogger)
local parent = DiscoveryUtils.Parent
local localStorageKey = require(parent.LocalStorage).Enums.LocalStorageKey

local defineFastInt = game:DefineFastInt("LuaAppDiscoveryClientAppStorageCacheTtlDays", 30)

local defineFastFlag = game:DefineFastFlag("LuaAppDiscoveryClientAppStorageEmptyCacheTelemetry", false)

local throttlingPercentage = game:DefineFastInt("DiscoveryClientAppStorageGetItemErrorThrottleHundredthsPercent", 10000)

local cacheKey = { HomeOmniFeedCache = localStorageKey.DiscoveryClientFallbackCache }

local v = defineFastFlag and {
	eventName = "discoveryClientAppStorageEmptyCache",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 11, 19 },
	description = "Cached data not found after omni recommendations fetch fails",
} or nil

function getJsonStorageData(cacheKey, version: number)
	if not game:GetEngineFeature("UniversalAppDiscoveryClientFallbackCacheStorageKey") then
		return nil
	end

	local item = AppStorageService:GetItem(cacheKey)

	if item == nil or item == "" then
		if defineFastFlag then
			TelemetryService:LogEvent(v, {
				standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },
				customFields = { cacheKey = cacheKey },
			})
		end
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(item)
	end)

	if not success then
		DiscoveryEventErrorLogger.reportError("DiscoveryClientAppStorageDataError", result)
		error(`Failed to decode cache data for key: {cacheKey}`)
	end

	if not result.version then
		DiscoveryEventErrorLogger.reportError(
			"DiscoveryClientAppStorageDataError",
			`Cached data version not found for key: {cacheKey}`
		)
		error(`Cached data version not found for key: {cacheKey}`)
	end

	if not result.lastUpdatedTime then
		DiscoveryEventErrorLogger.reportError(
			"DiscoveryClientAppStorageDataError",
			`Cached data time not found for key: {cacheKey}`
		)
		error(`Cached data time not found for key: {cacheKey}`)
	end

	if
		result.version ~= version
		or result.lastUpdatedTime and result.lastUpdatedTime < os.time() - 86400 * defineFastInt
	then
		return nil
	end

	return result.data
end

function setJsonStorageData(value, data, version: number)
	if not game:GetEngineFeature("UniversalAppDiscoveryClientFallbackCacheStorageKey") then
		return
	end

	local value2 = {
		data = data,
		lastUpdatedTime = os.time(),
		version = version,
	}

	local json = HttpService:JSONEncode(value2)
	AppStorageService:SetItem(value, json)
end

return {
	CacheKey = cacheKey,
	getJsonStorageData = getJsonStorageData,
	setJsonStorageData = setJsonStorageData,
}