local AppStorageService = game:GetService("AppStorageService")
local IXPService = game:GetService("IXPService")
local HttpService = game:GetService("HttpService")
local EventIngestService = game:GetService("EventIngestService")

local parent = script:FindFirstAncestor("ExperimentCacheManager").Parent
local eventIngest = require(parent.Analytics).AnalyticsReporters.EventIngest
local memoize = require(parent.AppCommonLib).memoize
local Utils = require(parent.AppCommonLib).Utils
local AppStorageJsonCacheUtils = Utils.AppStorageJsonCacheUtils
local mutedError = require(parent.Loggers).mutedError
local localStorageKey = require(parent.LocalStorage).Enums.LocalStorageKey

local GetExperimentCacheLayers = require(script.Parent.GetExperimentCacheLayers)
local defineFastFlag = game:DefineFastFlag("EnableAppStorageJsonDecodeCache", false)

local ExperimentCacheManager = ({})
ExperimentCacheManager.__index = ExperimentCacheManager

function ExperimentCacheManager.new(ixpService, eventIngest2, layersToCache)
	local self = {
		_ixpService = ixpService or IXPService,
		_eventIngest = eventIngest2 or eventIngest.new(EventIngestService),
		_cache = {},
		_loadingStatusChanged = nil,
		_layersToCache = layersToCache or GetExperimentCacheLayers(),
		_exposureLoggingTable = {},
		_hasLoggedMissingLayerError = nil,
	}
	setmetatable(self, ExperimentCacheManager)
	return self
end

function ExperimentCacheManager:_getCachedVariables()
	if defineFastFlag then
		local cachedJson = AppStorageJsonCacheUtils.default:getCachedJsonForKey(localStorageKey.ExperimentCache, true)
		if cachedJson == nil then
			return {}
		end
		return cachedJson
	end

	local success, result = pcall(function()
		return AppStorageService:GetItem(localStorageKey.ExperimentCache)
	end)

	if success then
		local success2, result2 = pcall(function()
			return HttpService:JSONDecode(result)
		end)

		if success2 then
			return result2
		end
	end

	return {}
end

function ExperimentCacheManager:_flushToCache(userLayerVariablesByLayersTo)
	assert(type(userLayerVariablesByLayersTo) == "table", "expected table type for cache to persist")

	local success, result = pcall(function()
		return HttpService:JSONEncode(userLayerVariablesByLayersTo)
	end)

	if success then
		local success2, result2 = pcall(function()
			AppStorageService:SetItem(localStorageKey.ExperimentCache, result)
			AppStorageService:Flush()
		end)

		if not success2 then
			warn(result2)
		end
	end
end

function ExperimentCacheManager:_onIXPInitialized()
	local userLayerLoadingStatus = self._ixpService:GetUserLayerLoadingStatus()
	if userLayerLoadingStatus ~= Enum.IXPLoadingStatus.Pending and self._loadingStatusChanged then
		self._loadingStatusChanged:disconnect()
		self._loadingStatusChanged = nil
	end

	if userLayerLoadingStatus == Enum.IXPLoadingStatus.Initialized then
		local userLayerVariablesByLayersTo = {}
		for _, layersTo in ipairs(self._layersToCache) do
			local userLayerVariables
			pcall(function()
				userLayerVariables = self._ixpService:GetUserLayerVariables(layersTo)
			end)

			userLayerVariablesByLayersTo[layersTo] = userLayerVariables
		end

		self:_flushToCache(userLayerVariablesByLayersTo)
	end
end

function ExperimentCacheManager:_logCustomExposure(layerName: string)
	assert(type(layerName) == "string", "expected layerName to be a string")
	self._eventIngest:setRBXEventStream("experimentCacheManager", "exposureLog", {
		layerName = layerName,
	})
end

function ExperimentCacheManager:_containsLayer(value: string)
	return memoize(function(p): boolean
		for _, layersTo in ipairs(self._layersToCache) do
			if layersTo == p then
				return true
			end
		end

		return false
	end)(value)
end

function ExperimentCacheManager:initialize()
	self._cache = self:_getCachedVariables()

	local userLayerLoadingStatus = self._ixpService:GetUserLayerLoadingStatus()
	if userLayerLoadingStatus == Enum.IXPLoadingStatus.Initialized then
		self:_onIXPInitialized()
	else
		self._loadingStatusChanged = self._ixpService.OnUserLayerLoadingStatusChanged:Connect(function(ixpLoadingStatus)
			if ixpLoadingStatus == Enum.IXPLoadingStatus.Initialized then
				self:_onIXPInitialized()
			end
		end)
	end
end

function ExperimentCacheManager:getLayerVariables(value: string, _: boolean?)
	assert(type(value) == "string", "expected layerName to be a string")

	if not self:_containsLayer(value) and not self._hasLoggedMissingLayerError then
		self._hasLoggedMissingLayerError = true
		mutedError(
			"Layer " .. value .. " has not been configured to be cached, please add layer to `GetExperimentCacheLayers`"
		)
	end

	return self._cache[value] or nil
end

function ExperimentCacheManager:clearCache()
	self._cache = {}
	self._exposureLoggingTable = {}

	pcall(function()
		AppStorageService:SetItem(localStorageKey.ExperimentCache, "")
		AppStorageService:Flush()
	end)
end

function ExperimentCacheManager:sendCustomExposureLog(layerName)
	if self._exposureLoggingTable[layerName] == nil then
		self:_logCustomExposure(layerName)

		self._exposureLoggingTable[layerName] = true
	end
end

function ExperimentCacheManager:logLayerExposure(p)
	self._ixpService:LogUserLayerExposure(p)
end

ExperimentCacheManager.default = ExperimentCacheManager.new()
return ExperimentCacheManager