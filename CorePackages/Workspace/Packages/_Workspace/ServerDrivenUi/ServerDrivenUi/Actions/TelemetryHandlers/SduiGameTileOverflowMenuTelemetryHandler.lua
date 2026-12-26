local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local OmniRecommendationsContentType = require(parent.DiscoveryTypes).OmniRecommendationsContentType
local FFlagSduiGameTileDirectAction = require(parent.SharedFlags).FFlagSduiGameTileDirectAction

local FFlagLuaAppEnableFlexibleFeatureTileVariants = require(parent.SharedFlags).FFlagLuaAppEnableFlexibleFeatureTileVariants

local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors
local gameTileOverflowMenuAction = DiscoveryAnalytics.Events.gameTileOverflowMenuAction
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local function SduiGameTileOverflowMenuTelemetryHandler(p, p2, p3)
	local actionTelemetryFieldValue = getActionTelemetryFieldValue(p, p2, "menuItemId")
	if typeof(actionTelemetryFieldValue) ~= "string" or actionTelemetryFieldValue == "" then
		return
	end

	local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(p, p2, "universeId")
	local actionTelemetryFieldValue3 = getActionTelemetryFieldValue(p, p2, "collectionId")

	local actionTelemetryFieldValue4
	if FFlagLuaAppEnableFlexibleFeatureTileVariants then
		actionTelemetryFieldValue4 = getActionTelemetryFieldValue(p, p2, "contentType")
	end

	local actionTelemetryFieldValue5 = getActionTelemetryFieldValue(
		p,
		p2,
		"availableMenuItemIds",
		actionTelemetryFieldValue
	)

	local analyticsFieldInAncestors
	if FFlagSduiGameTileDirectAction then
		analyticsFieldInAncestors = findAnalyticsFieldInAncestors("isDirectAction", p2)
	end

	local appPage = p3.appPage or "Unknown"

	gameTileOverflowMenuAction({
		universeId = if FFlagLuaAppEnableFlexibleFeatureTileVariants and actionTelemetryFieldValue4 == OmniRecommendationsContentType.AdLink
			then actionTelemetryFieldValue2 or ""
			else actionTelemetryFieldValue2,

		sortId = actionTelemetryFieldValue3,
		actionType = "GameTileOverflowMenuItemActivated",
		menuItem = actionTelemetryFieldValue,
		availableMenuItems = if typeof(actionTelemetryFieldValue5) == "string" then actionTelemetryFieldValue5 else nil,
		isDirectAction = if typeof(analyticsFieldInAncestors) == "boolean" then analyticsFieldInAncestors else nil,
		contentType = if FFlagLuaAppEnableFlexibleFeatureTileVariants and typeof(actionTelemetryFieldValue4) == "string"
			then actionTelemetryFieldValue4
			else nil,
	}, appPage)
end

return SduiGameTileOverflowMenuTelemetryHandler