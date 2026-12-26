local v = game:GetService("TelemetryService")

local throttlingPercentage = game:DefineFastInt("PlayerListContextMenuTelemetryThrottleHundredthsPercent", 10000)

local PlayerListContextMenuTelemetryAction = require(script.Parent.PlayerListContextMenuTelemetryAction)

local lastUpdated = { 2026, 8, 4 }

local v2 = {
	eventName = "coreui_playerlist_context_menu_action",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = lastUpdated,
	description = "Fired when the PlayerList contextual menu is opened, closed, or an action row is activated.",
}

local v3 = {
	eventName = "coreui_playerlist_context_menu_action",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = lastUpdated,
	description = "Counter for PlayerList contextual menu open / close / action activations.",
}

local function logAction(action, p)
	local standardizedFields = {
		Enum.TelemetryStandardizedField.AddPlaceId,
		Enum.TelemetryStandardizedField.AddUniverseId,
		Enum.TelemetryStandardizedField.AddSessionInfo,
		Enum.TelemetryStandardizedField.AddPlaySessionId,
	}
	local customFields = { action = action }
	if p ~= nil then
		if p.isSelf ~= nil then
			customFields.is_self = tostring(p.isSelf)
		end
		if p.friendStatus ~= nil then
			customFields.friend_status = p.friendStatus
		end
	end

	local fields = { standardizedFields = standardizedFields, customFields = customFields }
	v:LogEvent(v2, fields)
	v:LogCounter(v3, fields, 1)
end

return {
	logAction = logAction,
	_setServicesForTesting = function(p)
		v = p
	end,
}