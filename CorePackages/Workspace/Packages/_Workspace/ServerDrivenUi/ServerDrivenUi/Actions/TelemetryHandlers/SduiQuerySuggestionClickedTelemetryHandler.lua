local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local querySuggestionClicked = DiscoveryAnalytics.Events.querySuggestionClicked

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local openSearchResultsWithQueryParams = require(ServerDrivenUi.Actions.openSearchResultsWithQueryParams)

local function SduiQuerySuggestionClickedTelemetryHandler(p, p2, p3)
	local actionTelemetryFieldValue = getActionTelemetryFieldValue(p, p2, "queryText")
		or openSearchResultsWithQueryParams.resolveSearchQuery(p)
	if typeof(actionTelemetryFieldValue) ~= "string" or actionTelemetryFieldValue == "" then
		return
	end

	local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(p, p2, "itemPosition")
	local actionTelemetryFieldValue3 = getActionTelemetryFieldValue(p, p2, "collectionPosition")
	local actionTelemetryFieldValue4 = getActionTelemetryFieldValue(p, p2, "collectionId")

	querySuggestionClicked(p3.appPage, {
		pos = if typeof(actionTelemetryFieldValue2) == "number" then actionTelemetryFieldValue2 else nil,
		sortPos = tonumber(actionTelemetryFieldValue3),
		sortId = if actionTelemetryFieldValue4 ~= nil then tostring(actionTelemetryFieldValue4) else nil,
		queryText = actionTelemetryFieldValue,
		componentType = "Pill",
	})
end

return SduiQuerySuggestionClickedTelemetryHandler