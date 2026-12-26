local SessionService = game:GetService("SessionService")
local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Cryo = require(parent.Cryo)
local isRunningInStudio = require(parent.AppCommonLib).isRunningInStudio
local DebugPanel = require(parent.DebugPanel)
local DeviceTier = require(parent.Devices).DeviceTier

local AnalyticsService = require(script.Parent.AnalyticsService)
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventPageStore = require(script.Parent.Store.UnifiedEventPageStore)
local UnifiedEventCounterAggregator = require(script.Parent.Lib.UnifiedEventCounterAggregator)
local JourneySession = require(script.Parent.Lib.JourneySession)
local AXUnifiedEventFilter = require(script.Parent.AXUnifiedEventFilter)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)
local checkUnifiedEventFields = require(script.Parent.checkUnifiedEventFields)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSendUnifiedEventLogWithInstance = AvatarExperienceFlags.FFlagAXSendUnifiedEventLogWithInstance
local FFlagAXDebugPanelImpressed = AvatarExperienceFlags.FFlagAXDebugPanelImpressed
local FFlagAXUnifiedEventPageContext = AvatarExperienceFlags.FFlagAXUnifiedEventPageContext
local FFlagAXUnifiedEventCounters = AvatarExperienceFlags.FFlagAXUnifiedEventCounters
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads
local FFlagAXUnifiedEventJourneySession = AvatarExperienceFlags.FFlagAXUnifiedEventJourneySession

local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface

local defineFastFlag = game:DefineFastFlag("AXSendUnifiedEventsInStudio", false)

local deviceMemoryTier = DeviceTier.GetDeviceMemoryTier()

local function sendUnifiedEventLog(fields, p, p2)
	if FFlagAXUnifiedEventPageContext then
		local level2a = SessionService:GetSessionTag("level2a")
		local pageFields = UnifiedEventPageStore.getPageFields()
		fields = Cryo.Dictionary.join({
			navigationPage = pageFields.navigationPage,
			navigationOpaquePage = pageFields.navigationOpaquePage,
			sessionTag = if level2a ~= nil and level2a ~= "" then level2a else UnifiedEventPageStore.UNKNOWN,
		}, fields)
	end

	fields = Cryo.Dictionary.join({
		deviceTier = deviceMemoryTier or "Unknown",
	}, fields)

	if FFlagAXUnifiedEventJourneySession then
		fields = Cryo.Dictionary.join(fields, { journeySessionId = JourneySession.get() })
	end

	if FFlagAXUnifiedEventStrictPayloads and fields.surface == nil then
		fields = Cryo.Dictionary.join(fields, { surface = unifiedLoggingSurface.UNDEFINED_SURFACE })
	end

	if FFlagAXDebugPanelImpressed then
		DebugPanel.AnalyticsFeed.notify({
			feedId = "ax.marketplaceLogging",
			fields = fields,
			instance = if FFlagAXSendUnifiedEventLogWithInstance then p else nil,
			eventName = UnifiedEventLogConstants.EVENT_NAME,
			ctx = UnifiedEventLogConstants.EVENT_NAME,
		})
	end

	if isRunningInStudio() and not defineFastFlag then
		return
	end

	if FFlagAXUnifiedEventCounters then
		local v
		if p2 ~= nil and p2.filterPassed ~= nil then
			v = p2.filterPassed
		else
			v = AXUnifiedEventFilter.filter(fields, { skipReporting = true })
		end

		local v2
		if FFlagAXUnifiedEventStrictPayloads and (p2 == nil or not p2.skipConformanceCheck) then
			v2 = checkUnifiedEventFields(fields)
		end

		UnifiedEventCounterAggregator.record(fields, v, v2)
	end

	AnalyticsService.EventStream:sendTelemetryEvent(
		UnifiedEventLogConstants.EVENT_NAME,
		UnifiedEventLogConstants.EVENT_NAME,
		fields
	)
end

return sendUnifiedEventLog