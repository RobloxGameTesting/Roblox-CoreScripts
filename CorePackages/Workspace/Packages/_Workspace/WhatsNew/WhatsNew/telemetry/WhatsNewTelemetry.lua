local TelemetryService = game:GetService("TelemetryService")

local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent

local LoggingProtocol = require(parent.LoggingProtocol)
local Types = require(WhatsNew.Types)

local EventIngest = LoggingProtocol.TelemetryBackends.EventIngest

local throttlingPercentage = game:DefineFastInt("WhatsNewTelemetryThrottleHundredthsPercent", 10000)

local events = {
	tourtipInteraction = {
		eventName = "whatsNewTourtipInteraction",
		backends = { EventIngest },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 2026, 7, 6 },
		description = "Fires for tourtip impressions, clicks, dismissals, and skipped steps",
		links = "https://github.rbx.com/Roblox/proto-schemas/blob/master/production/eventstream/coreui/whatsnew/tourtip_interaction.proto",
	},
	tourLifecycle = {
		eventName = "whatsNewTourLifecycle",
		backends = { EventIngest },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 2026, 7, 6 },
		description = "Fires for tour session lifecycle transitions",
		links = "https://github.rbx.com/Roblox/proto-schemas/blob/master/production/eventstream/coreui/whatsnew/tour_lifecycle.proto",
	},
}

local standardizedFields = {
	Enum.TelemetryStandardizedField.AddPlaceId,
	Enum.TelemetryStandardizedField.AddUniverseId,
	Enum.TelemetryStandardizedField.AddPlaySessionId,
}

local WhatsNewTelemetry = {
	Events = events,
	InteractionType = {
		IMPRESSION = 1,
		CLICK = 2,
		DISMISS = 3,
		SKIP = 4,
	},

	Button = {
		NEXT = 1,
		BACK = 2,
		CLOSE = 3,
	},

	SkipReason = { TOUR_ENDED_EARLY = 1 },

	LifecycleType = {
		TOUR_STARTED = 1,
		TOUR_COMPLETED = 2,
		TOUR_STOPPED = 3,
	},

	StopReason = {
		DISMISS = 1,
		ABORT = 2,
	},

	StartContext = {
		ROOT = 1,
		GATEWAY = 2,
		IDLE = 3,
	},
}

function WhatsNewTelemetry.buildTourSessionFields(data)
	local currentScopeTour = data.currentScopeTour
	return {
		screen_scope_id = data.screenScopeId,
		scope_id = if currentScopeTour ~= nil then currentScopeTour.id else nil,
		root_array = data.activeTourType,
		global_step_index = data.globalStepIndex,
		global_total_steps = data.globalTotalSteps,
	}
end

function WhatsNewTelemetry.logTourtipInteraction(
	interaction_type: number,
	entry_id: string,
	button: number?,
	data,
	skip_reason: number?
)
	local tourSessionFields = WhatsNewTelemetry.buildTourSessionFields(data)
	tourSessionFields.entry_id = entry_id
	tourSessionFields.interaction_type = interaction_type
	tourSessionFields.button = button

	local currentEntry = data.currentEntry
	if currentEntry ~= nil and entry_id == currentEntry.id then
		tourSessionFields.is_gateway = currentEntry.gateway ~= nil
	end

	if skip_reason ~= nil then
		tourSessionFields.skip_reason = skip_reason
	end

	TelemetryService:LogEvent(events.tourtipInteraction, {
		standardizedFields = standardizedFields,
		customFields = tourSessionFields,
	})
end

function WhatsNewTelemetry.logTourLifecycle(lifecycle_type: number, data, stop_reason: number?, start_context: number?)
	local tourSessionFields = WhatsNewTelemetry.buildTourSessionFields(data)
	tourSessionFields.lifecycle_type = lifecycle_type
	if stop_reason ~= nil then
		tourSessionFields.stop_reason = stop_reason
	end
	if start_context ~= nil then
		tourSessionFields.start_context = start_context
	end

	TelemetryService:LogEvent(events.tourLifecycle, {
		standardizedFields = standardizedFields,
		customFields = tourSessionFields,
	})
end

return WhatsNewTelemetry