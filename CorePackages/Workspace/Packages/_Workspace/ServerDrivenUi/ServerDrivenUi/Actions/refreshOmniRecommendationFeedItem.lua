local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local DiscoveryTypes = require(parent.DiscoveryTypes)
local OmniFeedTypes = DiscoveryTypes.OmniFeedTypes
local LuauPolyfill = require(parent.LuauPolyfill)
local MakeOmniRecommendationsRequest = require(parent.GraphQlShared).MakeOmniRecommendationsRequest
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer

local seedHomeOmniSduiV2Payload = require(ServerDrivenUi.Migration.seedHomeOmniSduiV2Payload)

local FStringLuaEnabledSduiTreatmentTypes = require(parent.SharedFlags).FStringLuaEnabledSduiTreatmentTypes

local guidsByRefreshRequestKey = {}

local function getRefreshRequestKey(p: string, p2: string, p3: string): string -- 1 equivalent call inferred from this helper
	return `{p}:{p2}:{p3}`
end

local function isCurrentRequest(refreshRequestKey: string, guid: string): boolean -- 3 equivalent calls inferred from this helper
	return guidsByRefreshRequestKey[refreshRequestKey] == guid
end

local function getSupportedSduiTreatmentTypes()
	local robloxVersion = RunService:GetRobloxVersion()
	local number = tonumber(string.match(robloxVersion, ".(%d+)."))
	local supportedSduiTreatmentTypes = {}
	local parts = string.split(FStringLuaEnabledSduiTreatmentTypes, ",")
	for _, text in ipairs(parts) do
		if text ~= "" then
			local supportedSduiTreatmentType, match = string.match(text, "(.*):(.*)")
			local number2 = tonumber(match)
			if supportedSduiTreatmentType and number2 and number2 <= number then
				table.insert(supportedSduiTreatmentTypes, supportedSduiTreatmentType)
			end
		end
	end

	return supportedSduiTreatmentTypes
end

local function findSortByTopicId(sorts, p: string)
	for _, sort in sorts do
		if typeof(sort) == "table" and sort.topicId and tostring(sort.topicId) == p then
			return sort
		end
	end
	return nil
end

local function hasPageEntryForFeedItemKey(sduiv2, identifier: string): boolean
	local pageEntries = sduiv2.pageEntries
	if typeof(pageEntries) ~= "table" then
		return false
	end

	for _, pageEntry in pageEntries do
		if
			pageEntry
			and typeof(pageEntry) == "table"
			and pageEntry.pageEntry
			and pageEntry.pageEntry.identifier == identifier
		then
			return true
		end
	end

	return false
end

local function reportValidationError(callback, p: string, result) -- 1 equivalent call inferred from this helper
	callback(result.errorType, {
		name = "discovery-api/omni-recommendation/sduiv2",
		message = `{result.message}, topicIds: {p}`,
	})
end

local function reportNetworkError(callback, p: string, p2) -- 1 equivalent call inferred from this helper
	callback(SduiErrors.SduiErrorType.FailedToFetchPage, {
		name = "discovery-api/omni-recommendation/sduiv2",
		message = `Omni recommendation feed item refresh failed: {SduiParseHelpers.stringifyValue(p2)}, topicIds: {p}`,
	})
end

local function validateResponseBody(responseBody, p: string, identifier: string)
	if responseBody == nil or typeof(responseBody) ~= "table" then
		return false, {
			errorType = SduiErrors.SduiErrorType.InvalidFeedInResponse,
			message = "No response data from omni recommendation feed item refresh",
		}
	end

	if responseBody.sorts == nil or typeof(responseBody.sorts) ~= "table" or #responseBody.sorts == 0 then
		return false, {
			errorType = SduiErrors.SduiErrorType.InvalidFeedInResponse,
			message = "No sort data in omni recommendation feed item refresh response",
		}
	end

	local sort = findSortByTopicId(responseBody.sorts, p)
	if sort == nil then
		return false, {
			errorType = SduiErrors.SduiErrorType.InvalidFeedInResponse,
			message = "Requested sort not found in omni recommendation feed item refresh response",
		}
	end

	if sort.treatmentType ~= OmniFeedTypes.ServerDrivenUiV2 then
		return false, {
			errorType = SduiErrors.SduiErrorType.InvalidFeedInResponse,
			message = `Requested sort is not SDUI V2 in omni recommendation feed item refresh response: {sort.treatmentType}`,
		}
	end

	local feedItemKey = if typeof(sort) == "table" then sort.feedItemKey else nil
	if typeof(feedItemKey) ~= "string" or feedItemKey == "" then
		return false, {
			errorType = SduiErrors.SduiErrorType.InvalidFeedInResponse,
			message = "Missing feedItemKey in omni recommendation feed item refresh response",
		}
	end

	if feedItemKey ~= identifier then
		return false, {
			errorType = SduiErrors.SduiErrorType.InvalidFeedInResponse,
			message = `Wrong feedItemKey in omni recommendation feed item refresh response: {feedItemKey}`,
		}
	end

	if responseBody.sduiv2 == nil or typeof(responseBody.sduiv2) ~= "table" then
		return false, {
			errorType = SduiErrors.SduiErrorType.NilSduiTreeInResponse,
			message = "No sduiv2 field in omni recommendation feed item refresh response",
		}
	end

	if not hasPageEntryForFeedItemKey(responseBody.sduiv2, identifier) then
		return false, {
			errorType = SduiErrors.SduiErrorType.InvalidFeedInResponse,
			message = "Requested feed item not found in sduiv2 page entries",
		}
	end

	return true, nil
end

local function refreshOmniRecommendationFeedItem(
	p,
	p2: string,
	p3: string,
	identifier: string,
	p4: string,
	callback,
	p5
)
	local loadTimer = p5.loadTimer or SduiLoadTimer.createLoadTimer(p2)
	loadTimer.start("feed-item-refresh")

	local omniFeedTypes = {}
	for _, omniFeedType in pairs(OmniFeedTypes) do
		table.insert(omniFeedTypes, omniFeedType)
	end

	local v
	local success, result = pcall(getSupportedSduiTreatmentTypes)
	if success then
		v = result
	end
	local refreshRequestKey = getRefreshRequestKey(p2, p3, identifier) -- inferred equivalent call
	local guid = HttpService:GenerateGUID(false):lower()
	guidsByRefreshRequestKey[refreshRequestKey] = guid

	return MakeOmniRecommendationsRequest(
		p,
		p2,
		HttpService:GenerateGUID(false):lower(),
		nil,
		omniFeedTypes,
		p4,
		{ p3 },
		v,
		p5.contextFeatures
	)
		:andThen(function(p)
			if not isCurrentRequest(refreshRequestKey, guid) then -- inferred equivalent call
				return
			end

			local responseBody = if typeof(p) == "table" then p.responseBody else nil

			local success, result = validateResponseBody(responseBody, p3, identifier)
			if not success then
				assert(result, "Validation error should exist when response is invalid")
				reportValidationError(callback, p3, result) -- inferred equivalent call
				return
			end

			local success2, result2 = pcall(function()
				seedHomeOmniSduiV2Payload(responseBody.sduiv2, p2, loadTimer)
			end)

			if not success2 then
				callback(SduiErrors.SduiErrorType.ErrorStoringOmniData, {
					name = "discovery-api/omni-recommendation/sduiv2",
					message = `Error seeding omni recommendation feed item: {result2}, topicIds: {p3}`,
				})
			end
		end)
		:catch(function(err)
			if not isCurrentRequest(refreshRequestKey, guid) then -- inferred equivalent call
				return
			end

			reportNetworkError(callback, p3, err) -- inferred equivalent call
		end)
		:finally(function()
			if isCurrentRequest(refreshRequestKey, guid) then -- inferred equivalent call
				loadTimer.logRefreshComplete()

				guidsByRefreshRequestKey[refreshRequestKey] = nil
			end
		end)
end

return refreshOmniRecommendationFeedItem