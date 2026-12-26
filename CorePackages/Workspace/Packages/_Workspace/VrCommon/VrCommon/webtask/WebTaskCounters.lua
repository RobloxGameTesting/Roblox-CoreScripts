local TelemetryService = game:GetService("TelemetryService")

local function createWebTaskCounters(callback) -- 1 equivalent call inferred from this helper
	return {
		track = function(p, source, page, reason)
			local customFields = { source = source, page = page }
			if reason then
				customFields.reason = reason
			end

			pcall(callback, {
				eventName = `QuestWebTask_{p}`,
				backends = { "RobloxTelemetryCounter" },
				lastUpdated = { 26, 11, 13 },
				description = "Quest Web Task launches with an auth ticket handoff",
			}, {
				standardizedFields = {
					Enum.TelemetryStandardizedField.AddOsInfo,
					Enum.TelemetryStandardizedField.AddSessionInfo,
				},
				customFields = customFields,
			})
		end,
	}
end

return {
	create = createWebTaskCounters,
	default = createWebTaskCounters(function(a, b) -- inferred equivalent call
		TelemetryService:LogCounter(a, b, 1)
	end),
}