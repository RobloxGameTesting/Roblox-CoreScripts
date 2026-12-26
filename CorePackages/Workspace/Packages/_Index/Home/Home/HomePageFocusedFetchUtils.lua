local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiRequestConcurrencyPolicy = SduiSharedUtilities.SduiRequestConcurrencyPolicy
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore

local HomeConstants = require(Home.HomeConstants)

local FFlagSduiRefreshFeedItemIsOmissionExpected = require(parent.SharedFlags).FFlagSduiRefreshFeedItemIsOmissionExpected

local requestIdsByFeedItemKey = {}
local requestId = 0

local HomePageFocusedFetchUtils = {}

local function getMountedInputData() -- 1 equivalent call inferred from this helper
	return getSduiApiStore().getInputData(HomeConstants.ConfigKey, HomeConstants.ContentIdentifier)
end

local function isTargetMounted(feedItemKey: string): boolean -- 2 equivalent calls inferred from this helper
	local mountedInputData = getMountedInputData() -- inferred equivalent call
	return typeof(mountedInputData) == "table"
		and typeof(mountedInputData.entry_map) == "table"
		and mountedInputData.entry_map[feedItemKey] ~= nil
end

function HomePageFocusedFetchUtils.isCurrent(data)
	local sduiApiStore = getSduiApiStore()
	return requestIdsByFeedItemKey[data.options.feedItemKey] == data.requestId
		and sduiApiStore.getDataUpdatedTimestamp(HomeConstants.ConfigKey, false, HomeConstants.FeedEntryCacheKey) == data.capturedTimestamp
		and isTargetMounted(data.options.feedItemKey) -- inferred equivalent call
end

function HomePageFocusedFetchUtils.register(options)
	local sduiApiStore = getSduiApiStore()
	local dataUpdatedTimestamp = sduiApiStore.getDataUpdatedTimestamp(
		HomeConstants.ConfigKey,
		false,
		HomeConstants.FeedEntryCacheKey
	)
	if dataUpdatedTimestamp == nil or not isTargetMounted(options.feedItemKey) then -- inferred equivalent call
		return nil
	end

	requestId += 1
	requestIdsByFeedItemKey[options.feedItemKey] = requestId
	return {
		options = options,
		requestId = requestId,
		capturedTimestamp = dataUpdatedTimestamp,
		foundTarget = false,
	}
end

function HomePageFocusedFetchUtils.applyToRequestConfig(self, state)
	self.concurrencyKey = `{HomeConstants.ConfigKey}_{state.options.feedItemKey}`
	self.concurrencyPolicy = SduiRequestConcurrencyPolicy.LatestWins
	function self.isResponseCurrent()
		return HomePageFocusedFetchUtils.isCurrent(state)
	end
	self.enableInputDataMerge = true
	self.cacheSingleEntryWithIdentifier = true
	function self.mergeStrategy(list): string?
		if #list == 1 then
			if list[1] == "entry_map" then
				return nil
			end
			return list[1] == "content_pools" and "merge" or "preserve"
		end
		if #list == 2 and list[1] == "entry_map" then
			if list[2] == state.options.feedItemKey then
				state.foundTarget = true
				return "replace"
			end
			return "preserve"
		end
		return nil
	end
end

local function reportError(data, p, stringifyValue: string) -- 2 equivalent calls inferred from this helper
	data.options.reportError(p, {
		name = HomeConstants.ApiName,
		message = `{stringifyValue}, topicIds: {data.options.topicId}`,
	})
end

function HomePageFocusedFetchUtils.resolve(object, data)
	return object:andThen(function(): boolean
		if not HomePageFocusedFetchUtils.isCurrent(data) then
			return false
		end
		if data.foundTarget then
			return true
		elseif not FFlagSduiRefreshFeedItemIsOmissionExpected or not data.options.isOmissionExpected then
			reportError( -- inferred equivalent call
				data,
				SduiCoreSystem.SduiErrors.SduiErrorType.InvalidFeedInResponse,
				"Focused response omitted target"
			)
		end

		return false
	end, function(err): boolean
		if HomePageFocusedFetchUtils.isCurrent(data) then
			reportError( -- inferred equivalent call
				data,
				SduiCoreSystem.SduiErrors.SduiErrorType.FailedToFetchPage,
				SduiCoreSystem.SduiParseHelpers.stringifyValue(err)
			)
		end

		return false
	end)
end

return HomePageFocusedFetchUtils