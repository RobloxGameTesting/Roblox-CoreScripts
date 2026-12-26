local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Cryo = require(parent.Cryo)
local LoggingProtocol = require(parent.LoggingProtocol)
local tutils = require(parent.tutils)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local FFlagLuaAppAddHasOneByTwoField = require(parent.SharedFlags).FFlagLuaAppAddHasOneByTwoField
local FFlagLuaAppAddHasOneByTwoFieldSdui = require(parent.SharedFlags).FFlagLuaAppAddHasOneByTwoFieldSdui
local FFlagLuaAppSduiHomeFeedStats = require(parent.SharedFlags).FFlagLuaAppSduiHomeFeedStats

local throttlingPercentage = game:DefineFastInt("DiscoverySduiErrorHundredthsPercent", 0)
local throttlingPercentage2 = game:DefineFastInt("DiscoverySduiTimerEventsHundredthsPercent", 0)
local throttlingPercentage3 = game:DefineFastInt("DiscoveryFeedStatsHundredthsPercent", 0)

local v = {
	eventName = "DiscoverySdui_ErrorDetails",
	backends = {
		LoggingProtocol.TelemetryBackends.Points,
		LoggingProtocol.TelemetryBackends.EventIngest,
	},
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 24, 11, 4 },
	description = "Error details related to discovery server-driven ui",
	links = "",
}

local v2 = {
	eventName = "DiscoverySdui_ErrorCounter",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	throttlingPercentage = 0,
	lastUpdated = { 24, 12, 14 },
	description = "Error related to discovery server-driven ui",
}

local v3 = {
	eventName = "DiscoverySdui_Timers",
	backends = {
		LoggingProtocol.TelemetryBackends.Points,
		LoggingProtocol.TelemetryBackends.EventIngest,
	},
	throttlingPercentage = throttlingPercentage2,
	lastUpdated = { 25, 3, 14 },
	description = "Timers related to discovery server-driven ui",
	links = "",
}

local v4 = {
	eventName = "DiscoverySdui_FeedStats",
	backends = {
		LoggingProtocol.TelemetryBackends.Points,
		LoggingProtocol.TelemetryBackends.EventIngest,
	},
	throttlingPercentage = throttlingPercentage3,
	lastUpdated = { 25, 5, 27 },
	description = "Stats for feed response. Number of items per collection",
	links = "",
}

local function makeErrorKey(errorType, data): string -- 1 equivalent call inferred from this helper
	return `{errorType}_{data.name}_{data.componentType}_{data.parserName}_{data.propName}`
end

local errorKeySet = {}
local SduiLogger = {}

function SduiLogger.clearSeenErrors()
	errorKeySet = {}
end

function SduiLogger.reportError(errorType, options, page: string, object)
	object = object or LoggingProtocol.default
	assert(object, "loggingProtocol must exist")
	local errorKey = makeErrorKey(errorType, options) -- inferred equivalent call
	if errorKeySet[errorKey] then
		return
	end
	errorKeySet[errorKey] = true

	object:logRobloxTelemetryCounter(v2, 1, {
		errorType = errorType,
		name = if options then options.name else nil,
		componentType = if options then options.componentType else nil,
		propName = if options then options.propName else nil,
		parserName = if options then options.parserName else nil,
		page = page,
	})

	object:logRobloxTelemetryEvent(
		v,
		{
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		Cryo.Dictionary.union({
			errorType = errorType,
			page = page,
		}, options or {}),
		page
	)

	if not _G.__TESTEZ_RUNNING_TEST__ then
		warn(`Discovery server-driven ui error \n{errorType} \n{tutils.toString(options)}`)
	end
end

function SduiLogger.reportCounter(p: string, data, flag: boolean?, object)
	object = object or LoggingProtocol.default
	assert(object, "loggingProtocol must exist")

	local v = {
		eventName = `DiscoverySdui_Counter_{p}`,
		backends = { LoggingProtocol.TelemetryBackends.Counter },
		throttlingPercentage = 0,
		lastUpdated = { 25, 2, 5 },
		description = "Counters related to discovery server-driven ui",
	}
	local v5

	if data then
		v5 = {
			name = if data then data.name else nil,
			componentType = if data then data.componentType else nil,
			propName = if data then data.propName else nil,
			parserName = if data then data.parserName else nil,
		}
	else
		v5 = nil
	end

	object:logRobloxTelemetryCounter(v, 1, v5)

	if not flag and not _G.__TESTEZ_RUNNING_TEST__ and not _G.__TEST_SUITE_PACKAGE__ then
		warn(`Discovery server-driven ui counter \n{p} \n{tutils.toString(data)}`)
	end
end

function SduiLogger.reportTimers(items, p: string, object)
	object = object or LoggingProtocol.default
	assert(object, "loggingProtocol must exist")
	for flow, item in items do
		object:logRobloxTelemetryEvent(v3, {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		}, {
			flow = flow,
			durationMs = item.durationMs,
			count = item.count,
			failed = item.failed,
		}, p)
	end
end

function SduiLogger.reportOmniFeedStats(items, options, appPage, sduiResponseRequestId, object, hasOneByTwo: boolean?)
	object = object or LoggingProtocol.default
	assert(object, "loggingProtocol must exist")
	if not items then
		return
	end
	options = options or {}
	local valuesByKey = {}
	local dict = {}
	for _, item in items do
		if item.topicId then
			local isSdui = item.treatmentType == "sdui"
			dict[item.topicId] = isSdui

			if isSdui then
				local len = 0
				local feedItems = options.feed and options.feed.props and options.feed.props.feedItems
				if feedItems then
					for _, feedItem in feedItems do
						if feedItem.feedItemKey == item.feedItemKey then
							local items2 = feedItem.props and feedItem.props.items
							if items2 then
								len = #items2
								break
							elseif not feedItem.props or not feedItem.props.item then
								break
							end
							len = 1
							break
						end
					end
				end

				valuesByKey[item.topicId] = (valuesByKey[item.topicId] or 0) + len
			else
				valuesByKey[item.topicId] = (valuesByKey[item.topicId] or 0)
					+ (item.recommendationList and #item.recommendationList or 0)
			end
		end
	end

	local dict2 = ({})
	for k, value in valuesByKey do
		dict2[`{k}_item_count`] = value
		dict2[`{k}_is_sdui`] = if dict[k] then 1 else 0
	end
	dict2.appPage = appPage
	dict2.sduiResponseRequestId = sduiResponseRequestId
	if FFlagLuaAppAddHasOneByTwoField then
		dict2.hasOneByTwo = hasOneByTwo
	end

	object:logRobloxTelemetryEvent(v4, {
		Enum.TelemetryStandardizedField.AddSessionInfo,
		Enum.TelemetryStandardizedField.AddOsInfo,
	}, dict2, appPage)
end

if FFlagLuaAppSduiHomeFeedStats then
	SduiLogger.reportSduiV2FeedStats = function(
		items,
		appPage: string,
		sduiResponseRequestId: string?,
		object,
		hasOneByTwo: boolean?
	)
		object = object or LoggingProtocol.default
		assert(object, "loggingProtocol must exist")
		if next(items) == nil then
			return
		end

		local dict = ({})
		for k, item in items do
			if item.itemCount ~= nil then
				dict[`{k}_item_count`] = item.itemCount
			end
			dict[`{k}_is_sdui`] = 1
			dict[`{k}_position`] = item.position
		end
		dict.appPage = appPage
		dict.sduiResponseRequestId = sduiResponseRequestId
		dict.feedSource = "SduiV2FullPage"
		if FFlagLuaAppAddHasOneByTwoFieldSdui then
			dict.hasOneByTwo = hasOneByTwo
		end

		object:logRobloxTelemetryEvent(v4, {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			LoggingProtocol.StandardizedFields.addOsInfo,
		}, dict, appPage)
	end
else
	SduiLogger.reportSduiV2FeedStats = nil
end

return SduiLogger