local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local VirtualEvents = require(parent.VirtualEvents)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors

local v = {}

local function SduiVirtualEventImpressionsHandler(p, list, dict, analyticsData, _: number?)
	if #list == 0 or #(dict or v) == 0 then
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToLogVirtualEventImpressions, {
			name = "SduiVirtualEventImpressionsHandler",
			message = `No entries to log: impressionIndexes={#list}, itemAnalyticsDatas={#(dict or v)}`,
		}, p.appPage)
		return
	end

	local analyticsFieldInAncestors = tostring(findAnalyticsFieldInAncestors(
		"channel",
		{ analyticsData = analyticsData },
		p.appPage
	))

	local count = 0

	for _, item in list do
		local entry = dict[item]
		if entry == nil then
			continue
		end

		local eventId = entry.eventId
		if eventId == nil or eventId == "" then
			continue
		end

		VirtualEvents.fireVirtualEventImpression({
			virtualEventId = tostring(eventId),
			universeId = tostring(entry.universeId or ""),
			channel = analyticsFieldInAncestors,
		})
		count += 1
	end

	if count == 0 then
		SduiLogger.reportError(
			SduiErrors.SduiErrorType.FailedToLogVirtualEventImpressions,
			{ name = "SduiVirtualEventImpressionsHandler", message = "No valid items found for impression indexes" },
			p.appPage
		)
	end
end

return SduiVirtualEventImpressionsHandler