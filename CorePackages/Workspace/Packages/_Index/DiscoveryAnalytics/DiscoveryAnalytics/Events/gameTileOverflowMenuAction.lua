local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("GameTileOverflowMenuActionThrottleHundrethsPercent", 0)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEnableNxMRoduxApportioning = SharedFlags.FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppGameTileDirectActionTelemetry = SharedFlags.FFlagLuaAppGameTileDirectActionTelemetry
local FFlagSduiGameTileDirectAction = SharedFlags.FFlagSduiGameTileDirectAction

local strictInterface = t.strictInterface({
	universeId = t.string,
	sortId = t.optional(t.string),
	actionType = t.string,
	menuItem = t.optional(t.string),
	availableMenuItems = t.optional(t.string),
	contentType = if FFlagLuaAppEnableNxMRoduxApportioning then t.optional(t.string) else nil,
	isDirectAction =
		if FFlagLuaAppGameTileDirectActionTelemetry or FFlagSduiGameTileDirectAction then t.optional(t.boolean) else nil,
})

return function(customFields, eventContext: string)
	if not eventContext then
		DiscoveryEventErrorLogger.reportError("GameTileOverflowMenuActionInvalidInterface", "event is missing context")
	end

	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("GameTileOverflowMenuActionInvalidInterface", result)
	end

	local v = {
		eventName = "gameTileOverflowMenuAction",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 9, 23 },
		description = "User has taken an action with the Game Tile Overflow Menu",
	}

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end