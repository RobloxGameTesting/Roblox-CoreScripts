local Players = game:GetService("Players")
local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameDetailsSubpage = DiscoveryAnalytics.Events.gameDetailsSubpage

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local openSearchResultsWithQueryParams = require(ServerDrivenUi.Actions.openSearchResultsWithQueryParams)

local SduiOpenSearchResultsWithQueryTelemetryHandler = require(ServerDrivenUi.Actions.TelemetryHandlers.SduiOpenSearchResultsWithQueryTelemetryHandler)

local function SduiOpenSearchResultsWithQueryEdpTelemetryHandler(p, p2, p3)
	local searchQuery = openSearchResultsWithQueryParams.resolveSearchQuery(p)
	local searchType = openSearchResultsWithQueryParams.resolveSearchType(p)
	if searchQuery == nil or searchType == nil then
		return
	end

	local actionTelemetryFieldValue = getActionTelemetryFieldValue(p, p2, "subpage")
	local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(p, p2, "universeId")
	local actionTelemetryFieldValue3 = getActionTelemetryFieldValue(p, p2, "placeId")
	local actionTelemetryFieldValue4 = getActionTelemetryFieldValue(p, p2, "eventContext")
	local v

	if typeof(actionTelemetryFieldValue4) == "string" and actionTelemetryFieldValue4 ~= "" then
		v = actionTelemetryFieldValue4
	else
		p3.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{
				name = "SduiOpenSearchResultsWithQueryEdpTelemetryHandler",
				message = "Missing or non-string `eventContext` (set on analyticsData for EDP subpage taps)",
				propName = "eventContext",
			},
			p3.appPage
		)
		v = ""
	end

	if typeof(actionTelemetryFieldValue) ~= "string" or actionTelemetryFieldValue == "" then
		p3.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{
				name = "SduiOpenSearchResultsWithQueryEdpTelemetryHandler",
				message = "Missing or non-string `subpage` (set on analyticsData for EDP subpage taps)",
				propName = "subpage",
			},
			p3.appPage
		)
		return
	end

	if
		typeof(actionTelemetryFieldValue3) ~= "string" and typeof(actionTelemetryFieldValue3) ~= "number"
		or actionTelemetryFieldValue3 == ""
	then
		p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "SduiOpenSearchResultsWithQueryEdpTelemetryHandler",
			message = `Invalid placeId (expected string or number, got {typeof(actionTelemetryFieldValue3)})`,
			propName = "placeId",
		}, p3.appPage)
		actionTelemetryFieldValue3 = ""
	end
	if
		typeof(actionTelemetryFieldValue2) ~= "string" and typeof(actionTelemetryFieldValue2) ~= "number"
		or actionTelemetryFieldValue2 == ""
	then
		p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "SduiOpenSearchResultsWithQueryEdpTelemetryHandler",
			message = `Invalid universeId (expected string or number, got {typeof(actionTelemetryFieldValue2)})`,
			propName = "universeId",
		}, p3.appPage)
		actionTelemetryFieldValue2 = ""
	end

	SduiOpenSearchResultsWithQueryTelemetryHandler(p, p2, p3)

	gameDetailsSubpage({
		uid = tostring(if Players.LocalPlayer then Players.LocalPlayer.UserId else ""),
		placeId = tostring(actionTelemetryFieldValue3),
		subpage = actionTelemetryFieldValue,
		universeId = tostring(actionTelemetryFieldValue2),
		action = searchQuery,
		ctx = "OpenSearchResultsWithQuery",
	}, v)
end

return SduiOpenSearchResultsWithQueryEdpTelemetryHandler